import asyncio
import os
import sys

# Ensure backend directory is in path
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.database import engine, Base
from app.models import Comunicado, ComunicadoLectura, AppVersion

async def create_tables():
    print("Iniciando creación de tablas nuevas en MySQL...")
    try:
        async with engine.begin() as conn:
            # Let SQLAlchemy inspect and create any missing tables registered in Base
            await conn.run_sync(Base.metadata.create_all)
            print("¡Tablas creadas/actualizadas con éxito!")
    except Exception as e:
        print(f"Error creando las tablas: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(create_tables())
