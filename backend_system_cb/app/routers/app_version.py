from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File, Form, Request
from sqlalchemy.future import select
from sqlalchemy import delete, desc
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List, Optional
import os
import shutil
import logging
from app.database import get_db
from app.security import require_roles, PANEL_ROLES, STAFF_ROLES
from app.models import AppVersion
from app.schemas import AppVersionResponse

router = APIRouter(prefix="/app/version", tags=["App Versions"])
logger = logging.getLogger("app.app_version_router")

UPLOAD_DIR = "uploads/apks"

@router.post("", response_model=AppVersionResponse, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def create_version(
    request: Request,
    version_code: int = Form(...),
    version_name: str = Form(...),
    description: Optional[str] = Form(None),
    activo: bool = Form(True),
    file: UploadFile = File(...),
    db: AsyncSession = Depends(get_db)
):
    # Verify file is apk
    if not file.filename.endswith('.apk'):
        raise HTTPException(status_code=400, detail="El archivo cargado debe ser un .apk")
        
    # Check if version_code is duplicate
    result_existing = await db.execute(select(AppVersion).filter(AppVersion.version_code == version_code))
    if result_existing.scalars().first():
        raise HTTPException(status_code=400, detail=f"Ya existe un registro para el código de versión: {version_code}")

    os.makedirs(UPLOAD_DIR, exist_ok=True)
    
    # Save the file
    safe_filename = os.path.basename(file.filename).replace(" ", "_")
    filename = f"app-v{version_code}-{safe_filename}"
    filepath = os.path.join(UPLOAD_DIR, filename)
    
    contents = await file.read()
    with open(filepath, "wb") as buffer:
        buffer.write(contents)
        
    # Create DB entry
    new_v = AppVersion(
        version_code=version_code,
        version_name=version_name,
        description=description,
        apk_filename=filename,
        activo=activo
    )
    db.add(new_v)
    await db.commit()
    await db.refresh(new_v)
    
    # If set to active, deactivate all other versions
    if activo:
        await db.execute(
            AppVersion.__table__.update().where(AppVersion.id != new_v.id).values(activo=False)
        )
        await db.commit()
        await db.refresh(new_v)

    # Build response with dynamic url
    base_url = str(request.base_url)
    apk_url = f"{base_url}static/apks/{new_v.apk_filename}"
    
    return AppVersionResponse(
        id=new_v.id,
        version_code=new_v.version_code,
        version_name=new_v.version_name,
        description=new_v.description,
        apk_filename=new_v.apk_filename,
        activo=new_v.activo,
        created_at=new_v.created_at,
        apk_url=apk_url
    )

@router.get("/latest", response_model=Optional[AppVersionResponse])
async def get_latest_active_version(request: Request, db: AsyncSession = Depends(get_db)):
    # Find active version
    result = await db.execute(select(AppVersion).filter(AppVersion.activo == True).limit(1))
    v = result.scalars().first()
    
    # Fallback to the highest version code if none is explicitly marked active
    if not v:
        result_highest = await db.execute(select(AppVersion).order_by(desc(AppVersion.version_code)).limit(1))
        v = result_highest.scalars().first()
        
    if not v:
        return None
        
    base_url = str(request.base_url)
    apk_url = f"{base_url}static/apks/{v.apk_filename}"
    
    return AppVersionResponse(
        id=v.id,
        version_code=v.version_code,
        version_name=v.version_name,
        description=v.description,
        apk_filename=v.apk_filename,
        activo=v.activo,
        created_at=v.created_at,
        apk_url=apk_url
    )

@router.get("", response_model=List[AppVersionResponse], dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def list_versions(request: Request, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(AppVersion).order_by(desc(AppVersion.version_code)))
    versions = result.scalars().all()
    
    base_url = str(request.base_url)
    
    response = []
    for v in versions:
        apk_url = f"{base_url}static/apks/{v.apk_filename}"
        response.append(AppVersionResponse(
            id=v.id,
            version_code=v.version_code,
            version_name=v.version_name,
            description=v.description,
            apk_filename=v.apk_filename,
            activo=v.activo,
            created_at=v.created_at,
            apk_url=apk_url
        ))
    return response

@router.put("/{id}/activar", response_model=AppVersionResponse, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def activate_version(id: int, request: Request, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(AppVersion).filter(AppVersion.id == id))
    v = result.scalars().first()
    if not v:
        raise HTTPException(status_code=404, detail="Versión no encontrada")
        
    v.activo = True
    
    # Deactivate all other versions
    await db.execute(
        AppVersion.__table__.update().where(AppVersion.id != id).values(activo=False)
    )
    await db.commit()
    await db.refresh(v)
    
    base_url = str(request.base_url)
    apk_url = f"{base_url}static/apks/{v.apk_filename}"
    
    return AppVersionResponse(
        id=v.id,
        version_code=v.version_code,
        version_name=v.version_name,
        description=v.description,
        apk_filename=v.apk_filename,
        activo=v.activo,
        created_at=v.created_at,
        apk_url=apk_url
    )

@router.delete("/{id}", dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def delete_version(id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(AppVersion).filter(AppVersion.id == id))
    v = result.scalars().first()
    if not v:
        raise HTTPException(status_code=404, detail="Versión no encontrada")
        
    # Delete file from filesystem
    filepath = os.path.join(UPLOAD_DIR, v.apk_filename)
    if os.path.exists(filepath):
        try:
            os.remove(filepath)
        except Exception as e:
            logger.error(f"Error al eliminar archivo APK: {e}")
            
    await db.execute(delete(AppVersion).where(AppVersion.id == id))
    await db.commit()
    return {"status": "ok", "message": "Versión eliminada con éxito"}
