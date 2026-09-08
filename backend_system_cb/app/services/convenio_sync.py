import httpx
import asyncio
import logging
from typing import List, Dict, Any
from datetime import datetime, date
from sqlalchemy.future import select

from app.config import settings
from app.database import SessionLocal
from app.models import Cliente, Credito, CronogramaPago, Producto
from app.services.websocket import manager

logger = logging.getLogger("app.services.convenio_sync")

# Global dict to track background tasks status in real-time
active_sync_tasks: Dict[str, Dict[str, Any]] = {}

async def run_convenio_sync(convenio: str):
    active_sync_tasks[convenio] = {
        "convenio": convenio,
        "status": "in_progress",
        "progress": 0.05,
        "message": "Enviando solicitud de convenio a Cooperativa CB...",
        "processed": 0,
        "total": 0,
        "error": None
    }
    
    # Broadcast start
    await manager.broadcast({
        "event": "sync_progress",
        "data": active_sync_tasks[convenio]
    })
    await manager.broadcast({
        "event": "log_event",
        "data": {
            "message": f"Iniciando sincronización asíncrona de créditos para convenio: {convenio}",
            "type": "info"
        }
    })

    try:
        # 1. Post to initiate the convenio job at Cooperativa CB
        url = "https://gnsis-api.jamuywasi.com/api/creditos/masivos"
        headers = {
            "Content-Type": "application/json",
            "accept": "application/json",
            "x-api-key": settings.GNSIS_API_KEY
        }
        body = {
            "dnis": [""],
            "convenio": convenio,
            "nivel": ""
        }
        async with httpx.AsyncClient(timeout=30.0) as client:
            response = await client.post(url, json=body, headers=headers)
            if response.status_code not in (200, 202):
                raise Exception(f"Error de API Cooperativa CB (HTTP {response.status_code}): {response.text}")
            
            data = response.json()
            if not data.get("success") or not data.get("job_id"):
                raise Exception(data.get("mensaje") or data.get("error") or "No se pudo iniciar el Job ID en Jamuywasi.")
                
            job_id = data["job_id"]
            logger.info(f"Sincronizador: Convenio {convenio} inició Job {job_id}")
            
            # 2. Poll for job completion
            is_completed = False
            consecutive_errors = 0
            poll_url = f"https://gnsis-api.jamuywasi.com/api/creditos/masivos/{job_id}"
            
            while not is_completed:
                await asyncio.sleep(4.0)
                
                try:
                    poll_response = await client.get(poll_url, headers=headers)
                    if poll_response.status_code != 200:
                        consecutive_errors += 1
                        if consecutive_errors > 10:
                            raise Exception(f"Error al consultar el progreso del Job (HTTP {poll_response.status_code})")
                        continue
                        
                    consecutive_errors = 0
                    poll_data = poll_response.json()
                    
                    job_info = poll_data.get("job", {})
                    status_str = poll_data.get("estado") or job_info.get("status") or "PROCESANDO"
                    
                    total = int(poll_data.get("total") or job_info.get("total") or 0)
                    processed = int(poll_data.get("procesados") or job_info.get("procesados") or 0)
                    
                    if total > 0:
                        progress = float(processed) / float(total)
                    else:
                        progress = float(job_info.get("progreso") or 0.0) / 100.0
                    
                    # Update status
                    active_sync_tasks[convenio]["progress"] = max(0.1, min(0.95, progress))
                    active_sync_tasks[convenio]["processed"] = processed
                    active_sync_tasks[convenio]["total"] = total
                    active_sync_tasks[convenio]["message"] = f"Procesando en Cooperativa CB: {processed}/{total} ({int(progress * 100)}%)"
                    
                    await manager.broadcast({
                        "event": "sync_progress",
                        "data": active_sync_tasks[convenio]
                    })
                    
                    if status_str == "COMPLETADO" or poll_data.get("data") is not None or poll_data.get("creditos") is not None:
                        is_completed = True
                        final_data = poll_data
                except Exception as poll_err:
                    logger.error(f"Error consultando job status: {poll_err}")
                    consecutive_errors += 1
                    if consecutive_errors > 10:
                        raise poll_err
            
            # 3. Process and sync data to local MySQL
            logger.info(f"Sincronizador: Descargado convenio {convenio} completado. Guardando en base de datos...")
            active_sync_tasks[convenio]["message"] = "Guardando registros en base de datos local..."
            active_sync_tasks[convenio]["progress"] = 0.96
            await manager.broadcast({
                "event": "sync_progress",
                "data": active_sync_tasks[convenio]
            })

            data_block = final_data.get("data")
            if isinstance(data_block, dict):
                creditos_list = data_block.get("data") or []
            elif isinstance(data_block, list):
                creditos_list = data_block
            else:
                creditos_list = final_data.get("creditos") or []
            logger.info(f"Sincronizador: Procesando {len(creditos_list)} créditos recibidos para {convenio}")

            # Open a database session to execute the sync
            async with SessionLocal() as db:
                # Get or create default product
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

                for item in creditos_list:
                    if not isinstance(item, dict):
                        continue
                    
                    credito_raw = item.get("credito")
                    if not credito_raw:
                        continue
                        
                    client_dni = str(credito_raw.get("dni") or "").strip()
                    if not client_dni:
                        continue
                        
                    # Ensure client exists
                    result_client = await db.execute(select(Cliente).filter(Cliente.dni == client_dni))
                    local_client = result_client.scalars().first()
                    
                    if not local_client:
                        cliente_name = credito_raw.get("cliente") or f"Cliente {client_dni}"
                        parts = [p for p in cliente_name.split(' ') if p.strip()]
                        if len(parts) >= 3:
                            nombres = " ".join(parts[2:])
                            apellidos = " ".join(parts[:2])
                        else:
                            nombres = parts[0] if parts else "Cliente"
                            apellidos = " ".join(parts[1:]) if len(parts) > 1 else "Sincronizado"

                        local_client = Cliente(
                            dni=client_dni,
                            nombres=nombres,
                            apellidos=apellidos
                        )
                        db.add(local_client)
                        await db.commit()
                        await db.refresh(local_client)
                    
                    # Sync Credit record
                    contrato_num = str(credito_raw.get("id") or credito_raw.get("numero_contrato") or f"CONV-{client_dni}-{int(datetime.now().timestamp())}")
                    monto_prestado = float(credito_raw.get("monto_total") or credito_raw.get("monto_prestado") or 1000.0)
                    saldo_pendiente = float(credito_raw.get("deuda_total") or credito_raw.get("saldo_pendiente") or monto_prestado)
                    estado = credito_raw.get("estado") or "Vigente"
                    tasa = float(credito_raw.get("tasa") or default_product.tasa_interes)
                    
                    cronograma_raw = item.get("historial_cuotas") or []
                    cuotas_totales = int(credito_raw.get("numero_cuotas") or len(cronograma_raw) or 12)
                    
                    resumen_cuotas = item.get("resumen_cuotas", {})
                    cuotas_pagadas = int(resumen_cuotas.get("cuotas_pagadas_azul") or sum(1 for c in cronograma_raw if c.get("pagada") is True or c.get("estado") in ["COBRADA", "Pagado"]))

                    result_credit = await db.execute(select(Credito).filter(Credito.numero_contrato == contrato_num))
                    local_credit = result_credit.scalars().first()

                    convenio_clean = credito_raw.get("convenio") or convenio or "CP"

                    if local_credit:
                        local_credit.saldo_pendiente = saldo_pendiente
                        local_credit.estado = estado
                        local_credit.cuotas_pagadas = cuotas_pagadas
                        local_credit.convenio = convenio_clean
                        local_credit.version += 1
                    else:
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
                            convenio=convenio_clean
                        )
                        db.add(local_credit)
                    
                    await db.commit()
                    await db.refresh(local_credit)

                    # Sync Cronograma de pagos
                    if cronograma_raw:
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

                            raw_est = cuota.get("estado") or "Pendiente"
                            if raw_est in ["COBRADA", "COBRADO", "Pagado"]:
                                est_cuota = "Pagado"
                            elif raw_est in ["NO_COBRADA", "NO_COBRADO"]:
                                est_cuota = "NO_COBRADA"
                            else:
                                est_cuota = "FALTANTE"

                            monto_c = float(cuota.get("monto") or (monto_prestado / cuotas_totales))
                            monto_p = float(cuota.get("monto_pagado") or (monto_c if est_cuota == "Pagado" else 0.0))

                            local_cuota = CronogramaPago(
                                credito_id=local_credit.id,
                                numero_cuota=cuota.get("numero") or idx,
                                fecha_vencimiento=fecha_vencimiento,
                                monto_cuota=monto_c,
                                monto_pagado=monto_p,
                                estado=est_cuota
                            )
                            db.add(local_cuota)

                        await db.commit()

            # Mark task as completed
            active_sync_tasks[convenio]["status"] = "completed"
            active_sync_tasks[convenio]["progress"] = 1.0
            active_sync_tasks[convenio]["message"] = "Sincronización completada con éxito."
            
            await manager.broadcast({
                "event": "sync_progress",
                "data": active_sync_tasks[convenio]
            })
            await manager.broadcast({
                "event": "log_event",
                "data": {
                    "message": f"Sincronización de créditos completada para convenio {convenio} ({len(creditos_list)} créditos)",
                    "type": "success"
                }
            })

    except Exception as e:
        logger.error(f"Error sincronizando convenio {convenio}: {e}")
        active_sync_tasks[convenio]["status"] = "failed"
        active_sync_tasks[convenio]["error"] = str(e)
        active_sync_tasks[convenio]["message"] = f"Error: {str(e)}"
        
        await manager.broadcast({
            "event": "sync_progress",
            "data": active_sync_tasks[convenio]
        })
        await manager.broadcast({
            "event": "log_event",
            "data": {
                "message": f"Error al sincronizar créditos de convenio {convenio}: {str(e)}",
                "type": "error"
            }
        })

async def run_general_sync(convenios: List[str]):
    """
    Sincroniza todos los convenios secuencialmente.
    """
    logger.info(f"NOC: Iniciando sincronización general de {len(convenios)} convenios...")
    for conv in convenios:
        try:
            await run_convenio_sync(conv)
            # Short gap between calls
            await asyncio.sleep(2.0)
        except Exception as e:
            logger.error(f"Sincronización general falló para convenio {conv}: {e}")
