from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy import func
from sqlalchemy.orm import selectinload
from typing import List

from app.database import get_db
from app.models import Usuario
from app.security import get_current_user, role_of, STAFF_ROLES
from app.models import Credito, Cliente
from app.schemas import CreditoResponse
from app.services.credit_sync import fetch_and_sync_credits_by_dni, ESTADO_NO_VIGENTE
from app.services.websocket import manager

import logging

from app.config import settings

logger = logging.getLogger("app.credits")

router = APIRouter(prefix="/credits", tags=["Créditos"])


def ensure_can_access_dni(user: Usuario, dni: str) -> None:
    """El personal puede consultar cualquier DNI; un socio solo el suyo."""
    if role_of(user) in STAFF_ROLES:
        return
    if user.dni and user.dni == dni.strip():
        return
    raise HTTPException(
        status_code=status.HTTP_403_FORBIDDEN,
        detail="Solo puedes consultar tus propios créditos",
    )

@router.get("/{dni}", response_model=List[CreditoResponse])
async def get_credits_by_dni(dni: str, db: AsyncSession = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    ensure_can_access_dni(current_user, dni)
    # 1. Sync credits from Cooperativa CB API and write to local MySQL
    await fetch_and_sync_credits_by_dni(dni, db)
    
    # 2. Fetch the normalized synced credits from local DB (including relationships)
    result = await db.execute(
        select(Credito)
        .join(Cliente)
        .filter(Cliente.dni == dni, Credito.estado != ESTADO_NO_VIGENTE)
        .options(
            selectinload(Credito.cliente).selectinload(Cliente.telefonos),
            selectinload(Credito.cliente).selectinload(Cliente.direcciones),
            selectinload(Credito.cronograma)
        )
    )
    credits = result.scalars().all()
    
    # 3. Notify React NOC dashboard in real-time about the query
    await manager.broadcast({
        "event": "log_event",
        "data": {
            "message": f"Se consultó e integró el DNI {dni} con la API de créditos",
            "type": "info"
        }
    })
    
    # 4. Broadcast database metrics update
    result_count = await db.execute(
        select(func.count(Credito.id)).filter(Credito.estado != ESTADO_NO_VIGENTE)
    )
    total_credits = result_count.scalar() or 0
    await manager.broadcast({
        "event": "metrics_update",
        "data": {
            "metrics": {
                "creditos": total_credits
            }
        }
    })

    # 5. Push credit_update al cliente móvil para invalidar su caché
    if credits:
        sent = await manager.send_to_user(dni, {
            "event": "credit_update",
            "data": {
                "dni": dni,
                "creditos_count": len(credits),
                "action": "sync_complete",
                "message": "Los datos de tus créditos han sido actualizados"
            }
        })
        if sent > 0:
            logger.info(f"Push credit_update enviado a {sent} conexión(es) del socio {dni}")
    
    return credits

@router.get("/{dni}/detalle")
async def get_credit_detail_by_dni(dni: str, current_user: Usuario = Depends(get_current_user)):
    """
    Fetch full contract details, items, movements, and financial summary from Cooperativa CB API
    https://gnsis-api.jamuywasi.com/api/credito/{dni}/detalle
    """
    ensure_can_access_dni(current_user, dni)
    import httpx
    url = f"https://gnsis-api.jamuywasi.com/api/credito/{dni}/detalle"
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
        "accept": "application/json",
        "x-api-key": settings.GNSIS_API_KEY
    }
    try:
        async with httpx.AsyncClient(timeout=httpx.Timeout(60.0, connect=15.0)) as client:
            res = await client.get(url, headers=headers)
            if res.status_code == 200:
                return res.json()
            else:
                raise HTTPException(
                    status_code=res.status_code,
                    detail=f"Error consultando detalle del contrato en la API principal: HTTP {res.status_code}"
                )
    except httpx.RequestError as e:
        raise HTTPException(
            status_code=status.HTTP_504_GATEWAY_TIMEOUT,
            detail=f"Tiempo de espera agotado al consultar la API de detalle: {str(e)}"
        )
