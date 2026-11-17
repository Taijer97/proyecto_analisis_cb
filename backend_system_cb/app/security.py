"""
Autenticación y autorización (JWT + roles) para la API.

Uso en routers:
    @router.get("/x", dependencies=[Depends(require_roles(*PANEL_ROLES))])
    async def x(...): ...

    async def y(current_user: Usuario = Depends(get_current_user)): ...
"""
from typing import Optional

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError, jwt
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy.orm import selectinload

from app.config import settings
from app.database import get_db
from app.models import Usuario

# Roles del sistema
ROLE_ADMIN = "admin"
ROLE_SUPERVISOR = "supervisor"
ROLE_ASESOR = "asesor"
ROLE_CLIENTE = "cliente"

# Panel web administrativo
PANEL_ROLES = (ROLE_ADMIN, ROLE_SUPERVISOR)
# Personal de la cooperativa (app de asesores + panel)
STAFF_ROLES = (ROLE_ADMIN, ROLE_SUPERVISOR, ROLE_ASESOR)

_bearer = HTTPBearer(auto_error=False)

_CREDENTIALS_ERROR = HTTPException(
    status_code=status.HTTP_401_UNAUTHORIZED,
    detail="No autenticado o sesión expirada",
    headers={"WWW-Authenticate": "Bearer"},
)


def decode_access_token(token: str) -> Optional[dict]:
    """Devuelve el payload del JWT si es válido y no expiró; None en otro caso."""
    try:
        return jwt.decode(token, settings.JWT_SECRET, algorithms=[settings.JWT_ALGORITHM])
    except JWTError:
        return None


async def get_user_from_token(token: Optional[str], db: AsyncSession) -> Optional[Usuario]:
    """Resuelve el usuario activo de un token. Devuelve None si el token o el usuario no son válidos."""
    if not token:
        return None
    payload = decode_access_token(token)
    if not payload or payload.get("id") is None:
        return None
    try:
        user_id = int(payload["id"])
    except (TypeError, ValueError):
        return None

    result = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .filter(Usuario.id == user_id)
    )
    user = result.scalars().first()
    if not user or not user.activo:
        return None
    return user


def role_of(user: Usuario) -> str:
    return user.role.nombre if user.role else ""


async def get_current_user(
    creds: Optional[HTTPAuthorizationCredentials] = Depends(_bearer),
    db: AsyncSession = Depends(get_db),
) -> Usuario:
    if creds is None or creds.scheme.lower() != "bearer":
        raise _CREDENTIALS_ERROR
    user = await get_user_from_token(creds.credentials, db)
    if user is None:
        raise _CREDENTIALS_ERROR
    return user


def require_roles(*roles: str):
    """Dependencia que exige un usuario autenticado con alguno de los roles indicados."""
    allowed = set(roles)

    async def _checker(current_user: Usuario = Depends(get_current_user)) -> Usuario:
        if role_of(current_user) not in allowed:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="No tienes permisos para realizar esta acción",
            )
        return current_user

    return _checker
