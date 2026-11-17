from fastapi import WebSocket
from typing import Dict
import json
import logging

logger = logging.getLogger("app.websocket")

DASHBOARD_TYPES = ("react", "dashboard")
MOBILE_TYPES = ("flutter", "flutter_client")

class ConnectionManager:
  def __init__(self):
    # active_connections maps socket objects to metadata dicts (e.g. {"client_type": "react" | "flutter" | "flutter_client", "user_id": "..."})
    self.active_connections: Dict[WebSocket, Dict] = {}

  async def connect(self, websocket: WebSocket, client_type: str = "unknown", user_id: str = "unknown", role: str = ""):
    await websocket.accept()
    self.active_connections[websocket] = {
        "client_type": client_type,
        "user_id": user_id,
        "role": role,
    }
    logger.info(f"NOC Backend: WebSocket conectado. Tipo: {client_type}, Usuario: {user_id}. Total: {len(self.active_connections)}")

  def disconnect(self, websocket: WebSocket):
    if websocket in self.active_connections:
      info = self.active_connections.pop(websocket)
      logger.info(f"NOC Backend: WebSocket desconectado ({info['client_type']}). Restantes: {len(self.active_connections)}")

  async def send_personal_message(self, message: dict, websocket: WebSocket):
    await websocket.send_text(json.dumps(message))

  async def broadcast(self, message: dict):
    """
    Envía un evento a los paneles web (NOC). Estos eventos incluyen DNIs, logs y métricas,
    por eso NO se envían a las apps móviles: para ellas usar broadcast_to_type / send_to_user.
    """
    payload = json.dumps(message)
    disconnected_sockets = []
    for connection, info in list(self.active_connections.items()):
      if info.get("client_type") not in DASHBOARD_TYPES:
        continue
      try:
        await connection.send_text(payload)
      except Exception as e:
        logger.error(f"Error al enviar mensaje broadcast WebSocket: {e}")
        disconnected_sockets.append(connection)

    for socket in disconnected_sockets:
      self.disconnect(socket)

  async def broadcast_to_type(self, message: dict, client_type: str):
    payload = json.dumps(message)
    disconnected_sockets = []
    for connection, info in list(self.active_connections.items()):
      if info.get("client_type") == client_type:
        try:
          await connection.send_text(payload)
        except Exception as e:
          logger.error(f"Error al enviar mensaje a {client_type}: {e}")
          disconnected_sockets.append(connection)

    for socket in disconnected_sockets:
      self.disconnect(socket)

  async def send_to_user(self, user_id: str, message: dict):
    """
    Send a message to all WebSocket connections belonging to a specific user_id (DNI).
    Used for targeted push notifications (e.g. credit_update after a payment is processed).
    """
    payload = json.dumps(message)
    disconnected_sockets = []
    sent_count = 0
    for connection, info in list(self.active_connections.items()):
      if info.get("user_id") == str(user_id):
        try:
          await connection.send_text(payload)
          sent_count += 1
        except Exception as e:
          logger.error(f"Error al enviar mensaje dirigido a {user_id}: {e}")
          disconnected_sockets.append(connection)

    for socket in disconnected_sockets:
      self.disconnect(socket)

    if sent_count > 0:
      logger.info(f"WebSocket: Mensaje enviado a {sent_count} conexión(es) del usuario {user_id}")
    return sent_count

  def is_user_connected(self, user_id: str) -> bool:
    return any(info.get("user_id") == str(user_id) for info in self.active_connections.values())

  def get_connected_users(self) -> list:
    """Return list of unique connected user_ids."""
    return list(set(
      info.get("user_id", "unknown")
      for info in self.active_connections.values()
      if info.get("user_id") != "unknown"
    ))

manager = ConnectionManager()
