from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os
import logging
import mimetypes

# Register Android APK MIME type to prevent zip renaming
mimetypes.add_type('application/vnd.android.package-archive', '.apk')

# Monkeypatch aiomysql to suppress noisy 'Event loop is closed' RuntimeError during garbage collection
try:
    import aiomysql.connection
    original_del = aiomysql.connection.Connection.__del__
    def patched_del(self):
        try:
            if not self.closed:
                self.close()
        except RuntimeError as e:
            if "Event loop is closed" not in str(e):
                raise
    aiomysql.connection.Connection.__del__ = patched_del
except Exception:
    pass

from app.config import settings
from app.database import engine, Base, get_db
from app.models import Role, Usuario, Producto, Sede
from app.routers import auth, sync, credits, websocket, sedes, data_ugel, comunicado, app_version
from app.routers.auth import get_password_hash, verify_password
import secrets
from sqlalchemy import text
from sqlalchemy.future import select
from sqlalchemy.ext.asyncio import AsyncSession

# Setup Logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("app.main")

app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Backend de Administración y Sincronización para Cooperativa CB",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Manage CORS
app.add_middleware(
    CORSMiddleware,
    # Orígenes permitidos: variable CORS_ORIGINS separada por comas (ej. "https://panel.midominio.com").
    # Sin cookies de sesión (se usa Bearer), así que allow_credentials no es necesario.
    allow_origins=[o.strip() for o in os.getenv("CORS_ORIGINS", "*").split(",") if o.strip()],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Mount uploads static directory
os.makedirs("uploads/apks", exist_ok=True)
app.mount("/static", StaticFiles(directory="uploads"), name="static")

# Include API Routers
app.include_router(auth.router, prefix=settings.API_V1_STR)
app.include_router(sync.router, prefix=settings.API_V1_STR)
app.include_router(credits.router, prefix=settings.API_V1_STR)
app.include_router(websocket.router, prefix=settings.API_V1_STR)
app.include_router(sedes.router, prefix=settings.API_V1_STR)
app.include_router(data_ugel.router, prefix=settings.API_V1_STR)
app.include_router(comunicado.router, prefix=settings.API_V1_STR)
app.include_router(app_version.router, prefix=settings.API_V1_STR)

@app.on_event("startup")
async def startup_db_setup():
    logger.info("NOC Backend: Inicializando tablas y datos semilla...")
    
    # 1. Create tables in MySQL if they do not exist
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

        # 1.1 Ensure new columns exist on existing usuarios table
        new_columns = [
            ("sede_id", "INT NULL"),
            ("dispositivo", "VARCHAR(150) NULL"),
            ("dispositivo_id", "VARCHAR(255) NULL"),
            ("latitud_registro", "DOUBLE NULL"),
            ("longitud_registro", "DOUBLE NULL"),
        ]
        for col_name, col_type in new_columns:
            try:
                await conn.execute(text(f"ALTER TABLE usuarios ADD COLUMN {col_name} {col_type};"))
            except Exception:
                pass # Column already exists
        
    # 2. Seed Roles, Sedes, Products, and Default Administrator
    async with engine.connect() as conn:
        # Use an AsyncSession to seed data
        async_session = AsyncSession(conn, expire_on_commit=False)
        async with async_session as db:
            # Seed Default Sedes
            sedes_to_seed = [
                ("Pucallpa (Central)", "UGELPC"),
                ("Atalaya", "UGELAT"),
                ("Satipo", "UGELST"),
                ("Puerto Bermúdez", "UGELPB"),
            ]
            # Solo se siembran en una base vacía: si un admin renombra o elimina una sede
            # desde el panel, no debe volver a aparecer en cada reinicio.
            result_any_sede = await db.execute(select(Sede).limit(1))
            if not result_any_sede.scalars().first():
                for nombre_s, etiqueta_s in sedes_to_seed:
                    db.add(Sede(nombre=nombre_s, etiqueta=etiqueta_s))
            await db.commit()

            # Seed Roles
            roles_to_seed = ["admin", "supervisor", "asesor"]
            for r_name in roles_to_seed:
                result_r = await db.execute(select(Role).filter(Role.nombre == r_name))
                if not result_r.scalars().first():
                    db.add(Role(nombre=r_name, descripcion=f"Rol de {r_name} del sistema"))
            await db.commit()

            # Seed Default Admin User
            result_admin_role = await db.execute(select(Role).filter(Role.nombre == "admin"))
            admin_role = result_admin_role.scalars().first()

            result_first_sede = await db.execute(select(Sede).limit(1))
            first_sede = result_first_sede.scalars().first()
            
            if admin_role:
                result_user = await db.execute(select(Usuario).filter(Usuario.username == "admin"))
                existing_admin = result_user.scalars().first()
                if existing_admin and verify_password("123456", existing_admin.hashed_password):
                    logger.warning(
                        "SEGURIDAD: el usuario 'admin' sigue con la contraseña por defecto '123456'. "
                        "Cámbiala cuanto antes."
                    )
                if not existing_admin:
                    initial_pwd = os.getenv("ADMIN_INITIAL_PASSWORD") or secrets.token_urlsafe(12)
                    if not os.getenv("ADMIN_INITIAL_PASSWORD"):
                        logger.warning(f"SEGURIDAD: usuario 'admin' creado con contraseña generada: {initial_pwd} (cámbiala tras el primer ingreso)")
                    admin_pwd = get_password_hash(initial_pwd)
                    admin_user = Usuario(
                        username="admin",
                        dni="00000000",
                        nombre_completo="Administrador General CB",
                        hashed_password=admin_pwd,
                        role_id=admin_role.id,
                        sede_id=first_sede.id if first_sede else None,
                        activo=True
                    )
                    db.add(admin_user)
            await db.commit()
            
            # Seed default product
            result_prod = await db.execute(select(Producto).limit(1))
            if not result_prod.scalars().first():
                db.add(Producto(
                    nombre="Crédito Consumo Estándar",
                    tasa_interes=15.5,
                    plazo_meses=12,
                    descripcion="Crédito estándar de consumo directo"
                ))
            await db.commit()
            
    logger.info("NOC Backend: Inicialización y carga de semillas completada con éxito.")

@app.on_event("shutdown")
async def shutdown_db_setup():
    logger.info("NOC Backend: Cerrando pool de conexiones y liberando recursos...")
    await engine.dispose()

@app.get("/health", tags=["Salud del Sistema"])
async def get_system_health(db: AsyncSession = Depends(get_db)):
    """
    NOC endpoint to check health of backend components.
    """
    mysql_ok = False
    try:
        # Simple test query to MySQL
        await db.execute(select(1))
        mysql_ok = True
    except Exception as e:
        logger.error(f"DevOps: Error en MySQL: {e}")
        
    return {
        "status": "healthy" if mysql_ok else "degraded",
        "services": {
            "backend": True,
            "mysql": mysql_ok,
            "redis": True, # Mocked true for now
            "websocket": True,
            "sync": True
        }
    }
