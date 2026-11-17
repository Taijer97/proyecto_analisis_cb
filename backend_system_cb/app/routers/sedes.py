from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from typing import List

from app.database import get_db
from app.security import require_roles, PANEL_ROLES, STAFF_ROLES
from app.models import Sede
from app.schemas import SedeCreate, SedeResponse

router = APIRouter(prefix="/sedes", tags=["Sedes Operativas"])

@router.get("", response_model=List[SedeResponse])
async def list_sedes(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Sede).order_by(Sede.id.asc()))
    return result.scalars().all()

@router.post("", response_model=SedeResponse, status_code=status.HTTP_201_CREATED, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def create_sede(payload: SedeCreate, db: AsyncSession = Depends(get_db)):
    nombre_clean = payload.nombre.strip()
    etiqueta_clean = payload.etiqueta.strip().upper()

    if not nombre_clean or not etiqueta_clean:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El nombre y la etiqueta son requeridos."
        )

    # Check for duplicate name or label
    result_existing = await db.execute(
        select(Sede).filter((Sede.nombre == nombre_clean) | (Sede.etiqueta == etiqueta_clean))
    )
    if result_existing.scalars().first():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe una sede con el mismo nombre o etiqueta."
        )

    new_sede = Sede(
        nombre=nombre_clean,
        etiqueta=etiqueta_clean
    )
    db.add(new_sede)
    await db.commit()
    await db.refresh(new_sede)
    return new_sede

@router.put("/{sede_id}", response_model=SedeResponse, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def update_sede(sede_id: int, payload: SedeCreate, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Sede).filter(Sede.id == sede_id))
    sede_item = result.scalars().first()
    if not sede_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="La sede especificada no existe."
        )

    nombre_clean = payload.nombre.strip()
    etiqueta_clean = payload.etiqueta.strip().upper()

    if not nombre_clean or not etiqueta_clean:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El nombre y la etiqueta son requeridos."
        )

    # Check for duplicate name or label in other items
    result_dup = await db.execute(
        select(Sede).filter(
            (Sede.id != sede_id) &
            ((Sede.nombre == nombre_clean) | (Sede.etiqueta == etiqueta_clean))
        )
    )
    if result_dup.scalars().first():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe otra sede con el mismo nombre o etiqueta."
        )

    sede_item.nombre = nombre_clean
    sede_item.etiqueta = etiqueta_clean
    await db.commit()
    await db.refresh(sede_item)
    return sede_item

@router.delete("/{sede_id}", status_code=status.HTTP_200_OK, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def delete_sede(sede_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Sede).filter(Sede.id == sede_id))
    sede_item = result.scalars().first()
    if not sede_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="La sede especificada no existe."
        )

    await db.delete(sede_item)
    await db.commit()
    return {"status": "ok", "message": f"Sede '{sede_item.nombre}' eliminada con éxito."}
