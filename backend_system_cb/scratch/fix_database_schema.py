import asyncio
from sqlalchemy import text
from app.database import engine

async def fix_schema():
    print("Corrigiendo el esquema de la columna created_at en MySQL...")
    try:
        async with engine.begin() as conn:
            # Modify column to be nullable and have a default
            await conn.execute(text("ALTER TABLE data_ugel_full MODIFY created_at DATETIME DEFAULT CURRENT_TIMESTAMP NULL"))
            print("¡Columna created_at modificada con éxito!")
    except Exception as e:
        print(f"Error modificando columna: {e}")
        print("Intentando recrear la tabla...")
        try:
            async with engine.begin() as conn:
                await conn.execute(text("DROP TABLE IF EXISTS data_ugel_full"))
                print("Tabla eliminada. Recreándola...")
                from app.models import Base
                await conn.run_sync(Base.metadata.create_all)
                print("¡Esquema recreado exitosamente!")
        except Exception as re:
            print(f"Error recreando tabla: {re}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    import os
    os.environ["PYTHONPATH"] = "."
    asyncio.run(fix_schema())
