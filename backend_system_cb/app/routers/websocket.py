from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from app.services.websocket import manager
from app.database import SessionLocal
from app.routers.sync import get_system_metrics
from app.models import Usuario
from sqlalchemy.future import select
import json
import logging
import asyncio

router = APIRouter(prefix="/ws", tags=["WebSocket Gateway"])
logger = logging.getLogger("app.websocket_router")

@router.websocket("")
async def websocket_endpoint(websocket: WebSocket, client_type: str = "unknown", user_id: str = "unknown"):
    # Accept and register connection
    await manager.connect(websocket, client_type, user_id)
    
    async def handle_disconnect():
        manager.disconnect(websocket)
        logger.info(f"WebSocket desconectado: {client_type}/{user_id}")
        
        if client_type == "flutter" and user_id != "unknown":
            try:
                # Notify dashboard immediately of offline WS status
                await manager.broadcast({
                    "event": "sync_status",
                    "data": {
                        "id": str(user_id),
                        "status": "offline",
                        "updates": {}
                    }
                })
            except Exception as e:
                logger.error(f"Error notifying WS disconnect: {e}")

    # Notify dashboard on connect
    if client_type == "flutter" and user_id != "unknown":
        try:
            await manager.broadcast({
                "event": "sync_status",
                "data": {
                    "id": str(user_id),
                    "status": "online",
                    "updates": {}
                }
            })
        except Exception as e:
            logger.error(f"Error notifying WS connect: {e}")
    
    try:
        # Send quick welcome connection event to the client
        await manager.send_personal_message({
            "event": "pong",
            "data": "connected"
        }, websocket)

        # Push initial real-time metrics over WebSocket
        try:
            async with SessionLocal() as db:
                initial_metrics = await get_system_metrics(db)
                await manager.send_personal_message({
                    "event": "metrics_update",
                    "data": initial_metrics
                }, websocket)
        except Exception as e:
            logger.warning(f"No se pudieron enviar métricas iniciales WS: {e}")
            err_msg = str(e)
            if "close message" in err_msg or "not connected" in err_msg or "send" in err_msg:
                raise WebSocketDisconnect()

        while True:
            # Keep connection open and process incoming messages with a 45s timeout.
            # If the client cuts connection or goes offline, the lack of heartbeats
            # will trigger a TimeoutError, marking the user offline in the NOC.
            try:
                data = await asyncio.wait_for(websocket.receive_text(), timeout=45.0)
            except asyncio.TimeoutError:
                logger.info(f"NOC: Inactividad por pérdida de conexión (Timeout 45s) para {client_type}/{user_id}")
                raise WebSocketDisconnect()
                
            try:
                payload = json.loads(data)
                event = payload.get("event")
                event_data = payload.get("data")
                
                if event == "ping":
                    await manager.send_personal_message({
                        "event": "pong",
                        "data": "alive"
                    }, websocket)

                elif event == "request_metrics":
                    async with SessionLocal() as db:
                        latest_metrics = await get_system_metrics(db)
                        await manager.send_personal_message({
                            "event": "metrics_update",
                            "data": latest_metrics
                        }, websocket)
                
                # Admin or supervisor sending notifications to advisors from React
                elif event == "send_notification":
                    title = event_data.get("titulo", "Notificación")
                    message = event_data.get("mensaje", "")
                    region = event_data.get("region") # specific region or None
                    
                    logger.info(f"Retransmitiendo notificación: {title} (Región: {region})")
                    
                    # Broadcast notification to all mobile connections (Flutter)
                    await manager.broadcast_to_type({
                        "event": "push_notification",
                        "data": {
                            "titulo": title,
                            "mensaje": message,
                            "region": region
                        }
                    }, client_type="flutter")
                    
                    # Notify NOC dashboard about the broadcasted message
                    await manager.broadcast({
                        "event": "log_event",
                        "data": {
                            "message": f"Broadcast push enviado: '{title}'",
                            "type": "success"
                        }
                    })

            except json.JSONDecodeError:
                logger.warning(f"Mensaje WebSocket recibido no es JSON válido: {data}")
                
    except WebSocketDisconnect:
        await handle_disconnect()
    except ConnectionError as e:
        logger.info(f"WebSocket desconectado por error de red: {client_type}/{user_id} ({e})")
        await handle_disconnect()
    except RuntimeError as e:
        err_msg = str(e)
        if "close message" in err_msg or "not connected" in err_msg or "accept" in err_msg or "send" in err_msg:
            logger.info(f"WebSocket desconectado por error de estado: {client_type}/{user_id} ({e})")
            await handle_disconnect()
        else:
            raise e
