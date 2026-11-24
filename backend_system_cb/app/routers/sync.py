from fastapi import APIRouter, Depends, HTTPException, status, BackgroundTasks
from sqlalchemy import func
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from datetime import datetime
import json
import logging

from app.database import get_db
from app.security import require_roles, PANEL_ROLES, STAFF_ROLES
from app.models import Pago, Visita, Cobranza, GpsLog, Credito, Cliente, SystemLog, SyncQueue, CronogramaPago, Usuario, Sede, DataUgelFull
from app.schemas import SyncUploadRequest
from app.services.websocket import manager
from app.services.credit_sync import fetch_and_sync_credits_by_dni, ESTADO_NO_VIGENTE
from app.services.convenio_sync import run_convenio_sync, run_general_sync, active_sync_tasks

router = APIRouter(prefix="/sync", tags=["Motor de Sincronización"])
logger = logging.getLogger("app.sync")

@router.post("/upload", dependencies=[Depends(require_roles(*STAFF_ROLES))])
async def upload_sync_queue(payload: SyncUploadRequest, db: AsyncSession = Depends(get_db)):
    elementos = payload.elementos
    dispositivo = payload.dispositivo
    
    logger.info(f"Procesando cola de sync desde dispositivo {dispositivo}. Registros: {len(elementos)}")
    
    # Broadcast to NOC React that sync is starting
    await manager.broadcast({
        "event": "log_event",
        "data": {
            "message": f"Iniciando descarga de sync_queue desde {dispositivo} ({len(elementos)} registros)",
            "type": "info"
        }
    })

    sync_success_count = 0
    
    for item in elementos:
        # Save to sync_queue history first for auditing
        db_queue_log = SyncQueue(
            tabla=item.tabla,
            accion=item.accion,
            json_data=item.json_data,
            estado="Pendiente"
        )
        db.add(db_queue_log)
        await db.commit()
        await db.refresh(db_queue_log)
        
        try:
            data = json.loads(item.json_data)
            
            if item.tabla == "pagos":
                if item.accion == "INSERT":
                    # Save local payment
                    credito_id = data.get("credito_id")
                    asesor_id = data.get("asesor_id")
                    monto = float(data.get("monto", 0))
                    
                    new_payment = Pago(
                        credito_id=credito_id,
                        asesor_id=asesor_id,
                        monto=monto,
                        latitud=data.get("latitud"),
                        longitud=data.get("longitud"),
                        comprobante_numero=data.get("comprobante_numero"),
                        firma_path=data.get("firma_path")
                    )
                    db.add(new_payment)
                    
                    # Deduct from loan outstanding balance
                    result_cred = await db.execute(select(Credito).filter(Credito.id == credito_id))
                    credito = result_cred.scalars().first()
                    if credito:
                        credito.saldo_pendiente = max(0.0, credito.saldo_pendiente - monto)
                        credito.cuotas_pagadas += 1
                        
                    await db.commit()
                    
                    # Broadcast payment notification in real-time
                    await manager.broadcast({
                        "event": "log_event",
                        "data": {
                            "message": f"Pago registrado: S/ {monto} para contrato {credito.numero_contrato if credito else 'N/A'}",
                            "type": "success"
                        }
                    })
                    
            elif item.tabla == "visitas":
                if item.accion == "INSERT":
                    cliente_id = data.get("cliente_id")
                    dni = data.get("dni")
                    asesor_id = data.get("asesor_id")
                    comentario = data.get("comentario")
                    
                    # 1. Resolve or create client dynamically if missing
                    if not cliente_id and dni:
                        result_cli = await db.execute(select(Cliente).filter(Cliente.dni == dni))
                        cliente = result_cli.scalars().first()
                        if not cliente:
                            # Dynamic client registration from offline search/evaluation data
                            nombre_completo = data.get("cliente", "Cliente Evaluado")
                            parts = nombre_completo.split(" ", 1)
                            nombres = parts[0]
                            apellidos = parts[1] if len(parts) > 1 else ""
                            
                            new_client = Cliente(
                                dni=dni,
                                nombres=nombres,
                                apellidos=apellidos,
                                email="",
                                version=1
                            )
                            db.add(new_client)
                            await db.commit()
                            await db.refresh(new_client)
                            cliente_id = new_client.id
                            logger.info(f"Sync: Registro de cliente dinámico creado: {nombre_completo} (DNI: {dni})")
                        else:
                            cliente_id = cliente.id
                    
                    # 2. Resolve advisor dynamically if missing
                    if not asesor_id:
                        result_user = await db.execute(select(Usuario).filter(Usuario.dispositivo == dispositivo))
                        user = result_user.scalars().first()
                        if user:
                            asesor_id = user.id
                        else:
                            # Fallback to the first available user in DB
                            result_fallback = await db.execute(select(Usuario).limit(1))
                            fallback_user = result_fallback.scalars().first()
                            if fallback_user:
                                asesor_id = fallback_user.id
                    
                    # 3. Format calculation details into comentario if not present
                    if not comentario and (data.get("total_ingreso") is not None or data.get("liquidez_calculada") is not None):
                        comentario = (
                            f"Evaluación de Liquidez Offline:\n"
                            f"- Cliente: {data.get('cliente')}\n"
                            f"- DNI: {data.get('dni')}\n"
                            f"- Ingreso: S/ {data.get('total_ingreso')}\n"
                            f"- Descuento: S/ {data.get('total_descuento')}\n"
                            f"- Desc. Multiple CB: S/ {data.get('descuento_multiplecb')}\n"
                            f"- Liquidez Calc: S/ {data.get('liquidez_calculada')}\n"
                            f"- Estado: {data.get('estado_evaluacion')}"
                        )
                    
                    if not cliente_id or not asesor_id:
                        raise ValueError(f"No se pudo resolver cliente_id o asesor_id para la visita/evaluación offline.")

                    new_visit = Visita(
                        cliente_id=cliente_id,
                        asesor_id=asesor_id,
                        comentario=comentario,
                        latitud=data.get("latitud"),
                        longitud=data.get("longitud"),
                        audio_path=data.get("audio_path"),
                        firma_path=data.get("firma_path")
                    )
                    db.add(new_visit)
                    await db.commit()
                    
                    # Broadcast visit notification in real-time
                    await manager.broadcast({
                        "event": "log_event",
                        "data": {
                            "message": f"Visita/Evaluación registrada para {data.get('cliente', 'Cliente')} (DNI: {dni})",
                            "type": "info"
                        }
                    })

            elif item.tabla == "gps":
                if item.accion == "INSERT":
                    new_gps = GpsLog(
                        asesor_id=data.get("asesor_id"),
                        latitud=data.get("latitud"),
                        longitud=data.get("longitud"),
                        bateria=data.get("bateria")
                    )
                    db.add(new_gps)
                    await db.commit()
                    
                    # Update advisor details dynamically in the NOC view
                    await manager.broadcast({
                        "event": "sync_status",
                        "data": {
                            "id": str(data.get("asesor_id")),
                            "status": "online",
                            "updates": {
                                "battery": data.get("bateria"),
                                "gpsActive": True,
                                "network": "4G",
                                "lat": data.get("latitud"),
                                "lon": data.get("longitud")
                            }
                        }
                    })

            db_queue_log.estado = "Enviado"
            db_queue_log.fecha_procesado = datetime.now()
            await db.commit()
            sync_success_count += 1

        except Exception as e:
            logger.error(f"Error procesando elemento sync {item.tabla} {item.accion}: {e}")
            await db.rollback()
            db_queue_log.estado = "Error"
            db_queue_log.error_mensaje = str(e)
            db.add(db_queue_log)
            await db.commit()

    # Recalculate metrics for counters
    result_p = await db.execute(select(Pago))
    result_v = await db.execute(select(Visita))
    total_pagos = len(result_p.scalars().all())
    total_visitas = len(result_v.scalars().all())

    await manager.broadcast({
        "event": "metrics_update",
        "data": {
            "metrics": {
                "pagos": total_pagos,
                "visitas": total_visitas
            }
        }
    })

    await manager.broadcast({
        "event": "log_event",
        "data": {
            "message": f"Sincronización finalizada para {dispositivo}. {sync_success_count} procesados ok.",
            "type": "success"
        }
    })

    return {
        "status": "ok",
        "processed_count": len(elementos),
        "success_count": sync_success_count
    }

@router.get("/query/{dni}", dependencies=[Depends(require_roles(*STAFF_ROLES))])
async def query_and_sync_dni(dni: str, db: AsyncSession = Depends(get_db)):
    """
    Triggers online sync for a specific DNI against Cooperativa CB API
    and returns current credit details.
    """
    # 1. Fetch UGEL data locally from data_ugel_full first
    result_ugel = await db.execute(select(DataUgelFull).filter(DataUgelFull.dni == dni))
    local_ugel = result_ugel.scalars().first()
    
    ugel_data = None
    if local_ugel:
        # Map DB model to dict matching mobile app expectations
        ugel_data = {
            "nombres": local_ugel.nombres,
            "apellido_paterno": local_ugel.paterno,
            "apellido_materno": local_ugel.materno,
            "bruto": local_ugel.bruto,
            "liquido": local_ugel.liquidez,  # The mobile app expects 'liquido' for calculation
            "iiee": local_ugel.ii_ee,
            "codigo_plaza": local_ugel.cargo,
            "fecha_cese": local_ugel.fecha_termino.isoformat() if local_ugel.fecha_termino else None,
            "codigo_unidad": local_ugel.convenio,
            "tipser": local_ugel.tipser
        }
    # 2. Fetch from Cooperativa CB and sync into local MySQL DB
    synced_list = await fetch_and_sync_credits_by_dni(dni, db)
    
    # 3. Query DB to return credit details
    result_client = await db.execute(select(Cliente).filter(Cliente.dni == dni))
    client = result_client.scalars().first()

    if client and (synced_list == [] or synced_list is None):
        # Delete any fake fallback 1000.0 credits created by past parsing errors
        result_fake = await db.execute(
            select(Credito).filter(
                Credito.cliente_id == client.id,
                Credito.numero_contrato.like("CONV-%"),
                Credito.monto_prestado == 1000.0
            )
        )
        fake_credits = result_fake.scalars().all()
        if fake_credits:
            for fc in fake_credits:
                await db.delete(fc)
            await db.commit()

    if client:
        # Check if existing client record has generic name and ugel_data is available with real names
        is_generic_name = (
            not client.nombres 
            or client.nombres == "Cliente" 
            or client.nombres.startswith("Cliente ")
            or client.apellidos == dni 
            or client.apellidos == "Sincronizado"
        )
        if is_generic_name and ugel_data and ugel_data.get("nombres"):
            client.nombres = ugel_data["nombres"]
            apellidos_ugel = f"{ugel_data.get('apellido_paterno') or ''} {ugel_data.get('apellido_materno') or ''}".strip()
            if apellidos_ugel:
                client.apellidos = apellidos_ugel
            await db.commit()
            await db.refresh(client)
    else:
        if ugel_data:
            client = Cliente(
                dni=dni,
                nombres=ugel_data.get("nombres") or "Cliente",
                apellidos=f"{ugel_data.get('apellido_paterno') or ''} {ugel_data.get('apellido_materno') or ''}".strip() or "Sincronizado"
            )
            db.add(client)
            await db.commit()
            await db.refresh(client)
        else:
            return {"success": False, "message": "Cliente no encontrado en Cooperativa CB ni en UGEL"}
        
    result_credits = await db.execute(
        select(Credito).filter(
            Credito.cliente_id == client.id,
            Credito.estado != ESTADO_NO_VIGENTE,  # contratos que el origen ya no devuelve
        )
    )
    credits = result_credits.scalars().all()
    
    credits_data = []
    for cr in credits:
        # Get all cuotas to return full history
        result_cuotas = await db.execute(
            select(CronogramaPago).filter(CronogramaPago.credito_id == cr.id).order_by(CronogramaPago.numero_cuota.asc())
        )
        cuotas = result_cuotas.scalars().all()
        
        historial = []
        monto_pagado_total = 0.0
        for c in cuotas:
            monto_pagado_total += c.monto_pagado
            # Determine color/status for mockup alignment
            color = "AZUL" if c.estado == "Pagado" else ("NEGRO" if c.estado == "NO_COBRADA" else "VERDE")
            historial.append({
                "numero": c.numero_cuota,
                "fecha_vencimiento": c.fecha_vencimiento.isoformat(),
                "mes": c.fecha_vencimiento.month,
                "anio": c.fecha_vencimiento.year,
                "monto": c.monto_cuota,
                "monto_pagado": c.monto_pagado,
                "estado": "COBRADA" if c.estado == "Pagado" else ("NO_COBRADA" if c.estado == "NO_COBRADA" else "FALTANTE"),
                "color": color
            })
            
        total_cuotas = len(cuotas)
        cuotas_pagadas = sum(1 for c in cuotas if c.estado == "Pagado")
        cuotas_no_cobradas = sum(1 for c in cuotas if c.estado == "NO_COBRADA")
        cuotas_faltantes = sum(1 for c in cuotas if c.estado == "FALTANTE")

        # Get first unpaid cuota as next payment placeholder
        next_cuota_amount = 0.0
        next_cuota_date = "N/A"
        for c in cuotas:
            if c.estado != "Pagado":
                next_cuota_amount = c.monto_cuota
                next_cuota_date = c.fecha_vencimiento.isoformat()
                break

        credits_data.append({
            "id": cr.id,
            "numero_contrato": cr.numero_contrato,
            "monto_total": cr.monto_prestado,
            "monto_pagado": monto_pagado_total,
            "deuda_total": cr.saldo_pendiente,
            "estado": cr.estado,
            "convenio": cr.convenio or "CP",
            "numero_cuotas": cr.cuotas_totales,
            "cliente_nombre": f"{client.nombres} {client.apellidos}",
            "proximo_pago_monto": next_cuota_amount,
            "proximo_pago_fecha": next_cuota_date,
            "resumen_cuotas": {
                "total_cuotas": total_cuotas,
                "cuotas_pagadas_azul": cuotas_pagadas,
                "cuotas_no_cobradas_negro": cuotas_no_cobradas,
                "cuotas_faltantes_verde": cuotas_faltantes,
                "total_pagado": monto_pagado_total,
                "total_adeudado": cr.saldo_pendiente
            },
            "historial_cuotas": historial
        })
        
    if not credits_data and ugel_data:
        credits_data.append({
            "id": 0,
            "numero_contrato": "NUEVO",
            "monto_total": 0.0,
            "monto_pagado": 0.0,
            "deuda_total": 0.0,
            "estado": "NUEVO",
            "convenio": ugel_data.get("codigo_unidad") or "CP",
            "numero_cuotas": 12,
            "cliente_nombre": f"{client.nombres} {client.apellidos}",
            "proximo_pago_monto": 0.0,
            "proximo_pago_fecha": "N/A",
            "resumen_cuotas": {
                "total_cuotas": 0,
                "cuotas_pagadas_azul": 0,
                "cuotas_no_cobradas_negro": 0,
                "cuotas_faltantes_verde": 0,
                "total_pagado": 0.0,
                "total_adeudado": 0.0
            },
            "historial_cuotas": []
        })

    return {
        "success": True,
        "cliente": {
            "id": client.id,
            "dni": client.dni,
            "nombres": client.nombres,
            "apellidos": client.apellidos
        },
        "creditos": credits_data,
        "ugel_data": ugel_data
    }

@router.get("/delta", dependencies=[Depends(require_roles(*STAFF_ROLES))])
async def get_incremental_delta(since: str, db: AsyncSession = Depends(get_db)):
    """
    Returns changed records (created or modified) since a timestamp
    for incremental database sync in Drift (SQLite).
    """
    try:
        since_time = datetime.fromisoformat(since)
    except ValueError:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Formato de fecha inválido. Usar ISO format (ej: 2026-07-18T10:35:00)"
        )

    # Query changed clients
    result_c = await db.execute(select(Cliente).filter(Cliente.updated_at > since_time))
    clients = result_c.scalars().all()

    # Query changed credits
    result_cr = await db.execute(select(Credito).filter(Credito.updated_at > since_time))
    credits = result_cr.scalars().all()

    # Query changed payments
    result_p = await db.execute(select(Pago).filter(Pago.fecha_pago > since_time))
    payments = result_p.scalars().all()

    # Query sedes
    result_s = await db.execute(select(Sede))
    sedes = result_s.scalars().all()

    # Serialize results to fit Drift database tables mapping
    return {
        "sedes": [
            {
                "id": s.id,
                "nombre": s.nombre,
                "etiqueta": s.etiqueta,
                "created_at": s.created_at.isoformat() if s.created_at else None
            } for s in sedes
        ],
        "clientes": [
            {
                "id": c.id,
                "dni": c.dni,
                "nombres": c.nombres,
                "apellidos": c.apellidos,
                "email": c.email,
                "version": c.version,
                "updated_at": c.updated_at.isoformat()
            } for c in clients
        ],
        "creditos": [
            {
                "id": cr.id,
                "cliente_id": cr.cliente_id,
                "numero_contrato": cr.numero_contrato,
                "monto_prestado": cr.monto_prestado,
                "saldo_pendiente": cr.saldo_pendiente,
                "estado": cr.estado,
                "version": cr.version,
                "updated_at": cr.updated_at.isoformat()
            } for cr in credits
        ],
        "pagos": [
            {
                "id": p.id,
                "credito_id": p.credito_id,
                "asesor_id": p.asesor_id,
                "monto": p.monto,
                "fecha_pago": p.fecha_pago.isoformat()
            } for p in payments
        ]
    }


@router.get("/metrics", dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def get_system_metrics(db: AsyncSession = Depends(get_db)):
    result_c = await db.execute(select(func.count(Cliente.id)))
    clientes_count = result_c.scalar() or 0

    result_cr = await db.execute(select(func.count(Credito.id)).filter(Credito.estado != ESTADO_NO_VIGENTE))
    creditos_count = result_cr.scalar() or 0

    result_p = await db.execute(select(func.count(Pago.id)))
    pagos_count = result_p.scalar() or 0

    result_v = await db.execute(select(func.count(Visita.id)))
    visitas_count = result_v.scalar() or 0

    result_u = await db.execute(select(Usuario).order_by(Usuario.updated_at.desc()))
    users = result_u.scalars().all()

    advisors_list = []
    for u in users:
        result_gps = await db.execute(
            select(GpsLog).filter(GpsLog.asesor_id == u.id).order_by(GpsLog.timestamp.desc())
        )
        latest_gps = result_gps.scalars().first()

        lat = latest_gps.latitud if latest_gps else u.latitud_registro
        lon = latest_gps.longitud if latest_gps else u.longitud_registro

        advisors_list.append({
            "id": str(u.id),
            "name": u.nombre_completo,
            "username": u.username,
            "status": "online" if manager.is_user_connected(str(u.id)) else "offline",
            "lastSeen": u.updated_at.strftime("%H:%M") if u.updated_at else "—",
            "deviceModel": u.dispositivo or "Móvil no registrado",
            "battery": latest_gps.bateria if (latest_gps and latest_gps.bateria) else 85,
            "network": "4G",
            "gpsActive": bool(lat and lon),
            "appVersion": "v1.0.4",
            "sede": u.sede.nombre if u.sede else "Pucallpa (Central)",
            "sede_id": u.sede_id,
            "region": u.sede.nombre if u.sede else "Pucallpa (Central)",
            "lat": lat,
            "lon": lon
        })

    result_q = await db.execute(select(SyncQueue).order_by(SyncQueue.fecha_registro.desc()).limit(50))
    sync_items = result_q.scalars().all()
    pending_count = sum(1 for item in sync_items if item.estado == "Pendiente")
    sent_count = sum(1 for item in sync_items if item.estado != "Pendiente")

    return {
        "metrics": {
            "clientes": clientes_count,
            "creditos": creditos_count,
            "pagos": pagos_count,
            "visitas": visitas_count,
            "fotografias": visitas_count
        },
        "advisors": advisors_list,
        "queues": [
            {
                "device": "Cola General NOC",
                "pending": pending_count,
                "sent": sent_count,
                "waiting": pending_count,
                "lastSync": datetime.now().strftime("%H:%M")
            }
        ]
    }


@router.post("/jamuywasi/general", dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def trigger_jamuywasi_general_sync(background_tasks: BackgroundTasks, db: AsyncSession = Depends(get_db)):
    """
    Inicia la sincronización en segundo plano de todos los convenios/sedes.
    """
    result = await db.execute(select(Sede))
    sedes = result.scalars().all()
    convenios = [s.etiqueta.strip() for s in sedes if s.etiqueta]
    
    if not convenios:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No hay convenios/sedes configuradas en la base de datos."
        )
        
    background_tasks.add_task(run_general_sync, convenios)
    return {"status": "ok", "message": f"Sincronización general iniciada para {len(convenios)} convenios en segundo plano."}


@router.post("/jamuywasi/convenio/{convenio}", dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def trigger_jamuywasi_convenio_sync(convenio: str, background_tasks: BackgroundTasks):
    """
    Inicia la sincronización en segundo plano de un convenio específico.
    """
    background_tasks.add_task(run_convenio_sync, convenio.strip())
    return {"status": "ok", "message": f"Sincronización para convenio '{convenio}' iniciada en segundo plano."}


@router.get("/jamuywasi/status", dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def get_jamuywasi_sync_status():
    """
    Retorna el estado de progreso de los trabajos activos de sincronización de Jamuywasi.
    """
    return active_sync_tasks
