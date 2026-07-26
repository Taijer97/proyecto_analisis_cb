from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy.orm import selectinload
from typing import List

from app.database import get_db
from app.models import Credito, Cliente
from app.schemas import CreditoResponse
from app.services.credit_sync import fetch_and_sync_credits_by_dni
from app.services.websocket import manager

router = APIRouter(prefix="/credits", tags=["Créditos"])

@router.get("/{dni}", response_model=List[CreditoResponse])
async def get_credits_by_dni(dni: str, db: AsyncSession = Depends(get_db)):
    # 1. Sync credits from Cooperativa CB API and write to local MySQL
    await fetch_and_sync_credits_by_dni(dni, db)
    
    # 2. Fetch the normalized synced credits from local DB (including relationships)
    result = await db.execute(
        select(Credito)
        .join(Cliente)
        .filter(Cliente.dni == dni)
        .options(
            selectinload(Credito.cliente),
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
    
    # Broadcast database metrics update
    result_count = await db.execute(select(Credito))
    total_credits = len(result_count.scalars().all())
    await manager.broadcast({
        "event": "metrics_update",
        "data": {
            "metrics": {
                "creditos": total_credits
            }
        }
    })
    
    return credits
