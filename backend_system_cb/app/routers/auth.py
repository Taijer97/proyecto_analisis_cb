from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from jose import jwt
from datetime import datetime, timedelta
import bcrypt

from sqlalchemy.orm import selectinload
from app.database import get_db
from app.models import Usuario, Role, Sede
from app.schemas import LoginRequest, TokenResponse, UsuarioCreate, UsuarioResponse
from app.config import settings

router = APIRouter(prefix="/auth", tags=["Autenticación"])

def verify_password(plain_password: str, hashed_password: str) -> bool:
    try:
        return bcrypt.checkpw(plain_password.encode('utf-8'), hashed_password.encode('utf-8'))
    except Exception:
        return False

def get_password_hash(password: str) -> str:
    return bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')

def create_access_token(data: dict, expires_delta: timedelta = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, settings.JWT_SECRET, algorithm=settings.JWT_ALGORITHM)
    return encoded_jwt

@router.post("/login", response_model=TokenResponse)
async def login(payload: LoginRequest, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .filter(
            (Usuario.username == payload.username) | (Usuario.dni == payload.username)
        )
    )
    user = result.scalars().first()
    
    if not user or not verify_password(payload.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Usuario o PIN/contraseña incorrectos",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    if not user.activo:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Usuario inactivo"
        )
    
    # Device binding & locking security check
    if payload.dispositivo_id:
        if not user.dispositivo_id:
            # Bind user to this unique device hardware ID
            user.dispositivo_id = payload.dispositivo_id
            if payload.dispositivo:
                user.dispositivo = payload.dispositivo
            await db.commit()
        elif user.dispositivo_id != payload.dispositivo_id:
            # Attempting login from a DIFFERENT mobile device
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Acceso denegado: Tu usuario está vinculado a otro teléfono registrado. Solicita a tu administrador la desvinculación de tu equipo anterior."
            )

    # Get user role name
    result_role = await db.execute(select(Role).filter(Role.id == user.role_id))
    role = result_role.scalars().first()
    role_name = role.nombre if role else "asesor"
    
    access_token = create_access_token(
        data={"sub": user.username, "role": role_name, "id": user.id}
    )
    
    sede_name = user.sede.nombre if user.sede else "Pucallpa (Central)"
    return {
        "access_token": access_token,
        "token_type": "bearer",
        "username": user.username,
        "role": role_name,
        "sede": sede_name,
        "sede_id": user.sede_id,
        "user_id": user.id
    }

@router.post("/register", response_model=UsuarioResponse, status_code=status.HTTP_201_CREATED)
async def register(payload: UsuarioCreate, db: AsyncSession = Depends(get_db)):
    # Check if username or DNI already exists
    result_exists = await db.execute(
        select(Usuario).filter((Usuario.username == payload.username) | (Usuario.dni == payload.dni))
    )
    if result_exists.scalars().first():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El nombre de usuario o DNI ya está registrado"
        )
    
    # Determine role_id: default to "asesor" if not specified
    role_id = payload.role_id
    if not role_id:
        result_role = await db.execute(select(Role).filter(Role.nombre == "asesor"))
        default_role = result_role.scalars().first()
        if default_role:
            role_id = default_role.id
        else:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El rol de asesor por defecto no existe en la base de datos"
            )
    else:
        # Check if role exists
        result_role = await db.execute(select(Role).filter(Role.id == role_id))
        if not result_role.scalars().first():
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El rol especificado no existe"
            )
        
    # Determine sede_id: default to first available sede if not provided
    sede_id = payload.sede_id
    if not sede_id:
        result_first_s = await db.execute(select(Sede).limit(1))
        first_s = result_first_s.scalars().first()
        if first_s:
            sede_id = first_s.id

    hashed_pwd = get_password_hash(payload.password)
    new_user = Usuario(
        username=payload.username,
        dni=payload.dni,
        nombre_completo=payload.nombre_completo,
        hashed_password=hashed_pwd,
        role_id=role_id,
        sede_id=sede_id,
        activo=payload.activo,
        dispositivo=payload.dispositivo,
        latitud_registro=payload.latitud_registro,
        longitud_registro=payload.longitud_registro
    )
    db.add(new_user)
    await db.commit()
    
    result_user = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .filter(Usuario.id == new_user.id)
    )
    return result_user.scalars().first()

@router.get("/users", response_model=List[UsuarioResponse])
async def list_users(db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .order_by(Usuario.created_at.desc())
    )
    return result.scalars().all()

@router.delete("/users/{user_id}/device", status_code=status.HTTP_200_OK)
async def unbind_user_device(user_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Usuario).filter(Usuario.id == user_id))
    user = result.scalars().first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )

    user.dispositivo = None
    user.dispositivo_id = None
    await db.commit()
    return {
        "status": "ok",
        "message": f"Dispositivo desvinculado con éxito para el usuario '{user.username}'. Podrá vincular su nuevo teléfono al iniciar sesión."
    }

@router.get("/me", response_model=UsuarioResponse)
async def get_current_user_profile(username: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .filter(Usuario.username == username)
    )
    user = result.scalars().first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    return user
