from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from jose import jwt
from datetime import datetime, timedelta
import bcrypt

import httpx
from sqlalchemy.orm import selectinload
from app.database import get_db
from app.models import Usuario, Role, Sede, Cliente, Telefono
from app.schemas import (
    LoginRequest, TokenResponse, UsuarioCreate, UsuarioResponse, ClientRegisterRequest, VerifyDniRequest,
    UsuarioUpdate, PasswordChangeRequest, RoleResponse,
)
from app.config import settings
from app.security import (
    get_current_user, require_roles, role_of,
    PANEL_ROLES, ROLE_ADMIN, ROLE_ASESOR, ROLE_CLIENTE,
)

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
    
    # Device binding & locking security check (Strict 1-to-1 binding)
    if payload.dispositivo_id:
        if not user.dispositivo_id:
            # Verify that this device hardware ID is NOT already claimed by another user
            result_device_owner = await db.execute(
                select(Usuario).filter(Usuario.dispositivo_id == payload.dispositivo_id, Usuario.id != user.id)
            )
            device_owner = result_device_owner.scalars().first()
            if device_owner:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Este celular ya se encuentra vinculado a la cuenta de otro cliente. Cada teléfono solo puede estar registrado a una sola cuenta."
                )
            # Bind user to this unique device hardware ID
            user.dispositivo_id = payload.dispositivo_id
            if payload.dispositivo:
                user.dispositivo = payload.dispositivo
            await db.commit()
        elif user.dispositivo_id != payload.dispositivo_id:
            # Attempting login from a DIFFERENT mobile device
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Acceso denegado: Tu DNI está vinculado a otro teléfono registrado. Solicita a tu sede la desvinculación de tu equipo anterior."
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
        "user_id": user.id,
        "nombre_completo": user.nombre_completo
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
    
    # El auto-registro público SIEMPRE crea asesores: se ignora cualquier role_id enviado
    # para que nadie pueda registrarse como admin/supervisor desde fuera.
    result_role = await db.execute(select(Role).filter(Role.nombre == ROLE_ASESOR))
    default_role = result_role.scalars().first()
    if not default_role:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El rol de asesor por defecto no existe en la base de datos"
        )
    role_id = default_role.id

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

@router.get("/me", response_model=UsuarioResponse)
async def read_me(current_user: Usuario = Depends(get_current_user)):
    """Perfil del usuario autenticado (lo usa la app de asesores para refrescar su sede)."""
    return current_user

@router.get("/users", response_model=List[UsuarioResponse], dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def list_users(db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .order_by(Usuario.created_at.desc())
    )
    return result.scalars().all()

MIN_PASSWORD_LEN = 6


async def _load_user(db: AsyncSession, user_id: int) -> Optional[Usuario]:
    result = await db.execute(
        select(Usuario)
        .options(selectinload(Usuario.role), selectinload(Usuario.sede))
        .filter(Usuario.id == user_id)
        .execution_options(populate_existing=True)
    )
    return result.scalars().first()


@router.get("/roles", response_model=List[RoleResponse], dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def list_roles(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Role).order_by(Role.id))
    return result.scalars().all()


@router.put("/users/{user_id}", response_model=UsuarioResponse)
async def update_user(
    user_id: int,
    payload: UsuarioUpdate,
    db: AsyncSession = Depends(get_db),
    current_user: Usuario = Depends(require_roles(*PANEL_ROLES)),
):
    """Edita datos, rol, sede, estado o contraseña de un usuario (admin y supervisor)."""
    user = await _load_user(db, user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Usuario no encontrado")

    editor_es_admin = role_of(current_user) == ROLE_ADMIN
    es_mi_cuenta = user.id == current_user.id

    # Un supervisor no puede tocar cuentas de administrador
    if not editor_es_admin and role_of(user) == ROLE_ADMIN:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Solo un administrador puede editar a otro administrador")

    data = payload.model_dump(exclude_unset=True)

    for campo in ("username", "dni", "nombre_completo"):
        if campo in data:
            valor = (data[campo] or "").strip()
            if not valor:
                raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=f"El campo '{campo}' no puede quedar vacío")
            data[campo] = valor

    # Unicidad de usuario y DNI
    if "username" in data or "dni" in data:
        filtros = []
        if "username" in data:
            filtros.append(Usuario.username == data["username"])
        if "dni" in data:
            filtros.append(Usuario.dni == data["dni"])
        cond = filtros[0] if len(filtros) == 1 else (filtros[0] | filtros[1])
        result_dup = await db.execute(select(Usuario).filter(cond, Usuario.id != user.id))
        if result_dup.scalars().first():
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="El nombre de usuario o DNI ya está registrado")

    if "role_id" in data and data["role_id"] != user.role_id:
        result_role = await db.execute(select(Role).filter(Role.id == data["role_id"]))
        nuevo_rol = result_role.scalars().first()
        if not nuevo_rol:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Rol no válido")
        if nuevo_rol.nombre == ROLE_ADMIN and not editor_es_admin:
            raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Solo un administrador puede asignar el rol de administrador")
        if es_mi_cuenta:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="No puedes cambiar tu propio rol")

    if "sede_id" in data and data["sede_id"] is not None:
        result_sede = await db.execute(select(Sede).filter(Sede.id == data["sede_id"]))
        if not result_sede.scalars().first():
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Sede no válida")

    if data.get("activo") is False and es_mi_cuenta:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="No puedes desactivar tu propia cuenta")

    nueva_password = data.pop("password", None)
    if nueva_password is not None and nueva_password != "":
        if len(nueva_password) < MIN_PASSWORD_LEN:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=f"La contraseña debe tener al menos {MIN_PASSWORD_LEN} caracteres")
        user.hashed_password = get_password_hash(nueva_password)

    for campo, valor in data.items():
        if campo == "activo" and valor is None:
            continue
        setattr(user, campo, valor)

    await db.commit()
    return await _load_user(db, user.id)


@router.put("/me/password", status_code=status.HTTP_200_OK)
async def change_my_password(
    payload: PasswordChangeRequest,
    db: AsyncSession = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    """Cambio de contraseña del propio usuario: exige la contraseña actual."""
    if not verify_password(payload.password_actual, current_user.hashed_password):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="La contraseña actual es incorrecta")
    if len(payload.password_nueva) < MIN_PASSWORD_LEN:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=f"La contraseña debe tener al menos {MIN_PASSWORD_LEN} caracteres")
    if payload.password_nueva == payload.password_actual:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="La nueva contraseña debe ser distinta de la actual")

    user = await _load_user(db, current_user.id)
    user.hashed_password = get_password_hash(payload.password_nueva)
    await db.commit()
    return {"status": "ok", "message": "Contraseña actualizada"}


@router.delete("/users/{user_id}/device", status_code=status.HTTP_200_OK, dependencies=[Depends(require_roles(*PANEL_ROLES))])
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

@router.post("/client-register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
async def client_register(payload: ClientRegisterRequest, db: AsyncSession = Depends(get_db)):
    # El registro de socios exige el identificador del equipo: es lo que liga la cuenta a un celular.
    if not payload.dispositivo_id or not payload.dispositivo_id.strip():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No se pudo identificar el equipo celular. Actualiza la aplicación e intenta nuevamente."
        )

    # Check if this physical device ID is ALREADY claimed by another DNI
    if payload.dispositivo_id:
        result_device_claim = await db.execute(
            select(Usuario).filter(Usuario.dispositivo_id == payload.dispositivo_id, Usuario.dni != payload.dni)
        )
        existing_device_owner = result_device_claim.scalars().first()
        if existing_device_owner:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Este celular ya se encuentra vinculado a la cuenta de otro cliente. Cada socio debe registrarse desde su propio teléfono."
            )

    # 1. Check if user with this DNI already exists
    result_existing = await db.execute(select(Usuario).filter(Usuario.dni == payload.dni))
    existing_user = result_existing.scalars().first()

    if existing_user:
        # Este endpoint solo gestiona cuentas de socios: nunca debe permitir
        # cambiar la contraseña de un asesor/supervisor/admin a partir de su DNI.
        result_existing_role = await db.execute(select(Role).filter(Role.id == existing_user.role_id))
        existing_role = result_existing_role.scalars().first()
        if not existing_role or existing_role.nombre != ROLE_CLIENTE:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Este DNI pertenece a una cuenta del personal. Ingresa desde la aplicación de asesores."
            )
        if not existing_user.activo:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Tu cuenta está inactiva. Acércate a una sede."
            )
        # Check single mobile device binding
        if existing_user.dispositivo_id and existing_user.dispositivo_id != payload.dispositivo_id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Este DNI ya está registrado en otro celular. Si cambiaste o perdiste tu equipo, acércate a una sede para habilitar tu nuevo teléfono."
            )
        # Update PIN / Device for existing user
        existing_user.hashed_password = get_password_hash(payload.pin)
        if payload.dispositivo_id:
            existing_user.dispositivo_id = payload.dispositivo_id
        if payload.dispositivo:
            existing_user.dispositivo = payload.dispositivo
        await db.commit()
        user_to_login = existing_user
    else:
        # Get or create role 'cliente'
        result_role = await db.execute(select(Role).filter(Role.nombre == "cliente"))
        role_cliente = result_role.scalars().first()
        if not role_cliente:
            role_cliente = Role(nombre="cliente", descripcion="Socio / Cliente de la entidad")
            db.add(role_cliente)
            await db.flush()

        # Create new Usuario record
        new_user = Usuario(
            username=payload.dni,
            dni=payload.dni,
            nombre_completo=f"CLIENTE {payload.dni}",
            hashed_password=get_password_hash(payload.pin),
            role_id=role_cliente.id,
            activo=True,
            dispositivo=payload.dispositivo,
            dispositivo_id=payload.dispositivo_id
        )
        db.add(new_user)
        await db.commit()
        user_to_login = new_user

    # Also update/create Cliente and Telefono record
    result_cli = await db.execute(select(Cliente).filter(Cliente.dni == payload.dni))
    cliente = result_cli.scalars().first()
    if cliente:
        if payload.celular:
            # Update phone
            result_tel = await db.execute(select(Telefono).filter(Telefono.cliente_id == cliente.id))
            tel = result_tel.scalars().first()
            if tel:
                tel.numero = payload.celular
            else:
                db.add(Telefono(cliente_id=cliente.id, numero=payload.celular, tipo="Celular"))
            await db.commit()
    
    access_token = create_access_token(
        data={"sub": user_to_login.username, "role": "cliente", "id": user_to_login.id}
    )

    return {
        "access_token": access_token,
        "token_type": "bearer",
        "username": user_to_login.username,
        "role": "cliente",
        "sede": "Pucallpa (Central)",
        "sede_id": 1,
        "user_id": user_to_login.id
    }

@router.put("/users/{user_id}/unbind-device", status_code=status.HTTP_200_OK, dependencies=[Depends(require_roles(*PANEL_ROLES))])
async def unbind_device_put(user_id: int, db: AsyncSession = Depends(get_db)):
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
        "message": f"Dispositivo desvinculado con éxito para DNI {user.dni}. El cliente podrá vincular su nuevo celular."
    }

@router.post("/verify-dni", status_code=status.HTTP_200_OK)
async def verify_dni_jamuywasi(payload: VerifyDniRequest):
    dni = payload.dni.strip()
    print(f"\n🔍 [BACKEND VERIFICACIÓN DNI] Solicitando evaluación para DNI: {dni}...")
    if not dni or len(dni) != 8 or not dni.isdigit():
        print(f"❌ [BACKEND VERIFICACIÓN DNI FAIL] DNI no tiene 8 dígitos numéricos: '{dni}'")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ingresa un DNI de 8 dígitos numéricos válido."
        )
    
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
        "Accept": "application/json"
    }
    
    try:
        t0 = datetime.now()
        timeout_config = httpx.Timeout(60.0, connect=15.0)
        async with httpx.AsyncClient(timeout=timeout_config, verify=False) as client:
            print(f"🌐 [BACKEND GET Jamuywasi] GET https://gnsis-api.jamuywasi.com/api/historial/{dni} (Timeout max: 60s)")
            res_historial = await client.get(f"https://gnsis-api.jamuywasi.com/api/historial/{dni}", headers=headers)
            
            elapsed = (datetime.now() - t0).total_seconds()
            print(f"⏱️ [BACKEND Jamuywasi] Respuesta recibida en {elapsed:.2f}s para DNI {dni} (Status: {res_historial.status_code})")

            if res_historial.status_code != 200:
                print(f"⚠️ [BACKEND Jamuywasi ERROR] HTTP Status: {res_historial.status_code}")
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=f"No se pudo consultar el historial del DNI {dni} en la entidad."
                )
            
            data_historial = res_historial.json()
            success = data_historial and (data_historial.get("success") is True or data_historial.get("success") == "true")

            if not success:
                print(f"⛔ [BACKEND VERIFICACIÓN DNI RECHAZADO] DNI {dni} - success=False (Sin historial previo en Jamuywasi)")
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=f"No registras historial previo como cliente de la entidad (DNI {dni}). Por favor acércate a una de nuestras sedes para solicitar tu evaluación crediticia."
                )
            
            # Extract client full name from historial response
            nombre_completo = "SOCIO EVALUADO"
            celular = ""
            
            if data_historial.get("creditos_actuales") and len(data_historial["creditos_actuales"]) > 0:
                cred = data_historial["creditos_actuales"][0]
                nombre_completo = cred.get("cliente", nombre_completo)
                celular = str(cred.get("telefono", "")) if cred.get("telefono") else ""
            elif data_historial.get("creditos_historial") and len(data_historial["creditos_historial"]) > 0:
                cred = data_historial["creditos_historial"][0]
                nombre_completo = cred.get("cliente", nombre_completo)
                celular = str(cred.get("telefono", "")) if cred.get("telefono") else ""

            print(f"✅ [BACKEND VERIFICACIÓN DNI EXITOSA] DNI: {dni} | Titular: {nombre_completo} | Teléfono: {celular}")

            return {
                "success": True,
                "dni": dni,
                "nombre_completo": nombre_completo,
                "celular": celular,
                "message": "DNI verificado con éxito en la entidad."
            }
    except HTTPException:
        raise
    except Exception as e:
        print(f"💥 [BACKEND VERIFICACIÓN DNI EXCEPTION] Error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Error de conexión con el servidor de evaluación: {str(e)}"
        )
