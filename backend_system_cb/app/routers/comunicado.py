from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.future import select
from sqlalchemy import delete, func
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List, Optional
from app.database import get_db
from app.security import require_roles, get_current_user, PANEL_ROLES, STAFF_ROLES
from app.models import Comunicado, ComunicadoLectura, Usuario
from app.schemas import ComunicadoCreate, ComunicadoResponse
import logging

router = APIRouter(prefix="/comunicados", tags=["Comunicados"])
logger = logging.getLogger("app.comunicado_router")

# 1. Admin endpoints
@router.get("", response_model=List[ComunicadoResponse], dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def get_all_comunicados(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Comunicado).order_by(Comunicado.created_at.desc()))
    comunicados = result.scalars().all()
    
    response = []
    for c in comunicados:
        count_result = await db.execute(
            select(func.count(ComunicadoLectura.id)).filter(ComunicadoLectura.comunicado_id == c.id)
        )
        read_count = count_result.scalar() or 0
        response.append(ComunicadoResponse(
            id=c.id,
            titulo=c.titulo,
            mensaje=c.mensaje,
            activo=c.activo,
            created_at=c.created_at,
            read_count=read_count
        ))
    return response

@router.post("", response_model=ComunicadoResponse, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def create_comunicado(comunicado: ComunicadoCreate, db: AsyncSession = Depends(get_db)):
    new_c = Comunicado(
        titulo=comunicado.titulo,
        mensaje=comunicado.mensaje,
        activo=comunicado.activo
    )
    db.add(new_c)
    await db.commit()
    await db.refresh(new_c)
    return ComunicadoResponse(
        id=new_c.id,
        titulo=new_c.titulo,
        mensaje=new_c.mensaje,
        activo=new_c.activo,
        created_at=new_c.created_at,
        read_count=0
    )

@router.put("/{id}/activar", response_model=ComunicadoResponse, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def activar_comunicado(id: int, activo: bool, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Comunicado).filter(Comunicado.id == id))
    c = result.scalars().first()
    if not c:
        raise HTTPException(status_code=404, detail="Comunicado no encontrado")
    
    c.activo = activo
    
    # If activating this one, we deactivate all other active announcements to prevent multiple prompts
    if activo:
        await db.execute(
            Comunicado.__table__.update().where(Comunicado.id != id).values(activo=False)
        )
        
    await db.commit()
    await db.refresh(c)
    
    count_result = await db.execute(
        select(func.count(ComunicadoLectura.id)).filter(ComunicadoLectura.comunicado_id == c.id)
    )
    read_count = count_result.scalar() or 0
    return ComunicadoResponse(
        id=c.id,
        titulo=c.titulo,
        mensaje=c.mensaje,
        activo=c.activo,
        created_at=c.created_at,
        read_count=read_count
    )

@router.delete("/{id}", dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def delete_comunicado(id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Comunicado).filter(Comunicado.id == id))
    c = result.scalars().first()
    if not c:
        raise HTTPException(status_code=404, detail="Comunicado no encontrado")
    
    await db.execute(delete(Comunicado).where(Comunicado.id == id))
    await db.commit()
    return {"status": "ok", "message": "Comunicado eliminado"}


# 2. Advisor (mobile app) endpoints
@router.get("/activo", response_model=Optional[ComunicadoResponse])
async def get_active_comunicado(
    usuario_id: Optional[int] = None,
    db: AsyncSession = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    # Se usa siempre el usuario del token; el parámetro usuario_id se mantiene solo por compatibilidad.
    usuario_id = current_user.id
    result = await db.execute(select(Comunicado).filter(Comunicado.activo == True).limit(1))
    active_c = result.scalars().first()
    if not active_c:
        return None
        
    # Check if the user has already read it
    read_result = await db.execute(
        select(ComunicadoLectura).filter(
            ComunicadoLectura.comunicado_id == active_c.id,
            ComunicadoLectura.usuario_id == usuario_id
        )
    )
    has_read = read_result.scalars().first()
    if has_read:
        return None
        
    return ComunicadoResponse(
        id=active_c.id,
        titulo=active_c.titulo,
        mensaje=active_c.mensaje,
        activo=active_c.activo,
        created_at=active_c.created_at,
        read_count=0
    )

@router.post("/{id}/leer")
async def leer_comunicado(
    id: int,
    usuario_id: Optional[int] = None,
    db: AsyncSession = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    # Un usuario solo puede marcar como leídos sus propios comunicados.
    usuario_id = current_user.id
    result = await db.execute(select(Comunicado).filter(Comunicado.id == id))
    c = result.scalars().first()
    if not c:
        raise HTTPException(status_code=404, detail="Comunicado no encontrado")
        
    user_result = await db.execute(select(Usuario).filter(Usuario.id == usuario_id))
    user = user_result.scalars().first()
    if not user:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
        
    read_result = await db.execute(
        select(ComunicadoLectura).filter(
            ComunicadoLectura.comunicado_id == id,
            ComunicadoLectura.usuario_id == usuario_id
        )
    )
    existing = read_result.scalars().first()
    if not existing:
        new_read = ComunicadoLectura(
            comunicado_id=id,
            usuario_id=usuario_id
        )
        db.add(new_read)
        await db.commit()
        
    return {"status": "ok", "message": "Comunicado marcado como leido"}
