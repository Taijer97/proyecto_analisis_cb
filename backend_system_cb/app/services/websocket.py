from fastapi import WebSocket
from typing import List, Dict
import json
import logging

logger = logging.getLogger("app.websocket")

class ConnectionManager:
  def __init__(self):
    # active_connections maps socket objects to metadata dicts (e.g. {"client_type": "react" | "flutter", "user_id": "..."})
    self.active_connections: Dict[WebSocket, Dict] = {}

  async def connect(self, websocket: WebSocket, client_type: str = "unknown", user_id: str = "unknown"):
    await websocket.accept()
    self.active_connections[websocket] = {
        "client_type": client_type,
        "user_id": user_id
    }
    logger.info(f"NOC Backend: WebSocket conectado. Tipo: {client_type}, Usuario: {user_id}. Total: {len(self.active_connections)}")

  def disconnect(self, websocket: WebSocket):
    if websocket in self.active_connections:
      info = self.active_connections.pop(websocket)
      logger.info(f"NOC Backend: WebSocket desconectado ({info['client_type']}). Restantes: {len(self.active_connections)}")

  async def send_personal_message(self, message: dict, websocket: WebSocket):
    await websocket.send_text(json.dumps(message))

  async def broadcast(self, message: dict):
    payload = json.dumps(message)
    disconnected_sockets = []
    # Use list() to take a snapshot of the keys to avoid "dictionary changed size during iteration"
    for connection in list(self.active_connections.keys()):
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
    # Use list() to take a snapshot of items to avoid "dictionary changed size during iteration"
    for connection, info in list(self.active_connections.items()):
      if info.get("client_type") == client_type:
        try:
          await connection.send_text(payload)
        except Exception as e:
          logger.error(f"Error al enviar mensaje a {client_type}: {e}")
          disconnected_sockets.append(connection)

    for socket in disconnected_sockets:
      self.disconnect(socket)

  def is_user_connected(self, user_id: str) -> bool:
    return any(info.get("user_id") == str(user_id) for info in self.active_connections.values())

manager = ConnectionManager()
