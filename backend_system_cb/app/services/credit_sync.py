import logging
import httpx
from datetime import datetime, date
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models import Cliente, Credito, CronogramaPago, Producto

from app.config import settings

logger = logging.getLogger("app.services.credit_sync")

# Estado local de un contrato que el sistema de origen dejó de devolver.
ESTADO_NO_VIGENTE = "NO_VIGENTE"

async def fetch_and_sync_credits_by_dni(dni: str, db: AsyncSession) -> list:
    """
    Consumes Cooperativa CB Credit API, ensures client and credit exist,
    and updates database records (Offline First sync support).
    """
    url = f"https://gnsis-api.jamuywasi.com/api/creditos/{dni}"
    logger.info(f"NOC: Sincronizando créditos de API Cooperativa CB para DNI {dni}...")
    
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
        "Accept": "application/json",
        "x-api-key": settings.GNSIS_API_KEY
    }

    external_data = None
    timeout_config = httpx.Timeout(60.0, connect=15.0)
    async with httpx.AsyncClient(timeout=timeout_config, verify=False) as client:
        try:
            logger.info(f"[BACKEND GET CREDITOS JAMUYWASI] GET {url}")
            response = await client.get(url, headers=headers)
            if response.status_code != 200:
                logger.warning(f"API Externa retornó status {response.status_code} para DNI {dni}")
                return None
            external_data = response.json()
            logger.info(f"[BACKEND JAMUYWASI API OK] Datos recibidos para DNI {dni}")
        except Exception as e:
            logger.error(f"Error al consumir API externa de créditos para DNI {dni}: {e}")
            return None

    if not external_data:
        logger.info(f"No se encontraron créditos en la API externa para el DNI: {dni}")
        return []

    if isinstance(external_data, dict) and external_data.get("success") is False:
        logger.info(f"API externa indicó sin créditos/error para DNI {dni}: {external_data.get('error') or external_data.get('message')}")
        return []

    # Ensure a default product exists in MySQL local DB
    result_prod = await db.execute(select(Producto).limit(1))
    default_product = result_prod.scalars().first()
    if not default_product:
        default_product = Producto(
            nombre="Crédito Convenio Cooperativa CB",
            tasa_interes=18.5,
            plazo_meses=12,
            descripcion="Crédito por convenio integrado mediante API"
        )
        db.add(default_product)
        await db.commit()
        await db.refresh(default_product)

    # Normalize response data
    credits_list = []
    if isinstance(external_data, dict):
        if external_data.get("success") is True and "data" in external_data:
            data_block = external_data["data"]
            if isinstance(data_block, list):
                for item in data_block:
                    if isinstance(item, dict):
                        credito_raw = item.get("credito")
                        if credito_raw:
                            credito_raw["historial_cuotas"] = item.get("historial_cuotas", [])
                            credito_raw["resumen_cuotas"] = item.get("resumen_cuotas", {})
                            credits_list.append(credito_raw)
            elif isinstance(data_block, dict):
                credito_raw = data_block.get("credito")
                if credito_raw:
                    credito_raw["historial_cuotas"] = data_block.get("historial_cuotas", [])
                    credito_raw["resumen_cuotas"] = data_block.get("resumen_cuotas", {})
                    credits_list.append(credito_raw)
        elif external_data.get("credito") is not None:
            credito_raw = external_data.get("credito")
            if isinstance(credito_raw, dict):
                credito_raw["historial_cuotas"] = external_data.get("historial_cuotas", [])
                credito_raw["resumen_cuotas"] = external_data.get("resumen_cuotas", {})
                credits_list.append(credito_raw)
        elif external_data.get("success") is not False and ("monto_total" in external_data or "monto_prestado" in external_data or "id" in external_data):
            credits_list = [external_data]
    elif isinstance(external_data, list):
        credits_list = external_data

    if not credits_list:
        logger.info(f"No se parseó ningún crédito válido para DNI {dni}")
        return []

    # Ensure client exists locally
    result_client = await db.execute(select(Cliente).filter(Cliente.dni == dni))
    local_client = result_client.scalars().first()
    
    cliente_name = credits_list[0].get("cliente") if credits_list else None
    if cliente_name and cliente_name.startswith("Cliente "):
        cliente_name = None

    if local_client:
        if (not local_client.nombres or local_client.nombres == "Cliente" or local_client.nombres.startswith("Cliente ")) and cliente_name:
            parts = [p for p in cliente_name.split(' ') if p.strip()]
            if len(parts) >= 3:
                local_client.nombres = " ".join(parts[2:])
                local_client.apellidos = " ".join(parts[:2])
            else:
                local_client.nombres = parts[0] if parts else "Cliente"
                local_client.apellidos = " ".join(parts[1:]) if len(parts) > 1 else "Sincronizado"
            await db.commit()
            await db.refresh(local_client)
    else:
        name_to_use = cliente_name or f"Cliente {dni}"
        parts = [p for p in name_to_use.split(' ') if p.strip()]
        if len(parts) >= 3:
            nombres = " ".join(parts[2:])
            apellidos = " ".join(parts[:2])
        else:
            nombres = parts[0] if parts else "Cliente"
            apellidos = " ".join(parts[1:]) if len(parts) > 1 else "Sincronizado"

        local_client = Cliente(
            dni=dni,
            nombres=nombres,
            apellidos=apellidos
        )
        db.add(local_client)
        await db.commit()
        await db.refresh(local_client)

    synced_credits = []

    for item in credits_list:
        contrato_num = str(item.get("id") or item.get("codigo_modular") or item.get("numero_contrato") or f"CONV-{dni}-{int(datetime.now().timestamp())}")
        monto_prestado = float(item.get("monto_total") or item.get("monto_prestado") or item.get("monto") or 0.0)
        saldo_pendiente = float(item.get("deuda_total") or item.get("saldo_pendiente") or item.get("saldo") or monto_prestado)
        estado = item.get("estado") or "Vigente"
        tasa = float(item.get("tasa") or default_product.tasa_interes)
        
        cronograma_raw = item.get("historial_cuotas") or item.get("cronograma") or item.get("cuotas") or []
        cuotas_totales = int(item.get("numero_cuotas") or len(cronograma_raw) or 12)
        
        resumen_cuotas = item.get("resumen_cuotas", {})
        cuotas_pagadas = int(resumen_cuotas.get("cuotas_pagadas_azul") or sum(1 for c in cronograma_raw if c.get("pagada") is True or c.get("estado") in ["COBRADA", "Pagado"]))

        # Check if credit already exists locally
        result_credit = await db.execute(select(Credito).filter(Credito.numero_contrato == contrato_num))
        local_credit = result_credit.scalars().first()

        convenio_val = item.get("convenio") or "CP"

        if local_credit:
            # Update existing credit
            local_credit.saldo_pendiente = saldo_pendiente
            local_credit.estado = estado
            local_credit.cuotas_pagadas = cuotas_pagadas
            local_credit.convenio = convenio_val
            local_credit.version += 1
        else:
            # Create new credit
            local_credit = Credito(
                cliente_id=local_client.id,
                producto_id=default_product.id,
                numero_contrato=contrato_num,
                monto_prestado=monto_prestado,
                saldo_pendiente=saldo_pendiente,
                estado=estado,
                tasa_interes=tasa,
                cuotas_totales=cuotas_totales,
                cuotas_pagadas=cuotas_pagadas,
                convenio=convenio_val
            )
            db.add(local_credit)
        
        await db.commit()
        await db.refresh(local_credit)

        # Sync Cronograma de pagos
        if cronograma_raw:
            # Clear old local cronograma to avoid duplicates
            await db.execute(
                CronogramaPago.__table__.delete().where(CronogramaPago.credito_id == local_credit.id)
            )
            
            for idx, cuota in enumerate(cronograma_raw, 1):
                f_venc = cuota.get("fecha_vencimiento") or cuota.get("vencimiento")
                if isinstance(f_venc, str):
                    try:
                        fecha_vencimiento = datetime.strptime(f_venc[:10], "%Y-%m-%d").date()
                    except ValueError:
                        fecha_vencimiento = date.today()
                else:
                    fecha_vencimiento = date.today()

                # Normalize state string
                raw_est = cuota.get("estado") or "Pendiente"
                if raw_est in ["COBRADA", "COBRADO", "Pagado"]:
                    est_cuota = "Pagado"
                elif raw_est in ["NO_COBRADA", "NO_COBRADO"]:
                    est_cuota = "NO_COBRADA"
                else:
                    est_cuota = "FALTANTE"

                monto_c = float(cuota.get("monto") or cuota.get("monto_cuota") or (monto_prestado / cuotas_totales))
                monto_p = float(cuota.get("monto_pagado") or (monto_c if est_cuota == "Pagado" else 0.0))

                local_cuota = CronogramaPago(
                    credito_id=local_credit.id,
                    numero_cuota=cuota.get("numero") or cuota.get("numero_cuota") or idx,
                    fecha_vencimiento=fecha_vencimiento,
                    monto_cuota=monto_c,
                    monto_pagado=monto_p,
                    estado=est_cuota
                )
                db.add(local_cuota)

            await db.commit()
            
        synced_credits.append(local_credit)

    # Contratos que el origen ya no devuelve (cancelados, refinanciados o ampliados):
    # se marcan NO_VIGENTE para que no se sumen como deuda. No se borran para conservar historial.
    # Solo se hace aquí, tras una respuesta válida con al menos un crédito; si la API falla
    # o no devuelve nada, la función retorna antes y no se toca ningún contrato.
    contratos_vigentes = {c.numero_contrato for c in synced_credits}
    result_stale = await db.execute(
        select(Credito).filter(
            Credito.cliente_id == local_client.id,
            Credito.numero_contrato.notin_(contratos_vigentes),
            Credito.estado != ESTADO_NO_VIGENTE,
        )
    )
    stale_credits = result_stale.scalars().all()
    for stale in stale_credits:
        logger.info(
            f"Crédito {stale.numero_contrato} del DNI {dni} ya no figura en la API de origen: se marca {ESTADO_NO_VIGENTE}"
        )
        stale.estado = ESTADO_NO_VIGENTE
        stale.version += 1
    if stale_credits:
        await db.commit()

    return synced_credits
