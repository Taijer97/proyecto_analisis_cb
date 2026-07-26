import asyncio
from sqlalchemy import text, select
from app.database import engine, Base
from app.models import DataUgelFull

async def check_table():
    print("Comprobando si la tabla data_ugel_full existe en MySQL...")
    try:
        async with engine.begin() as conn:
            # Check if table exists
            result = await conn.execute(text("SHOW TABLES LIKE 'data_ugel_full'"))
            table_exists = result.scalar()
            if table_exists:
                print("¡La tabla 'data_ugel_full' SÍ existe en la base de datos!")
            else:
                print("La tabla 'data_ugel_full' NO existe. Creándola...")
                await conn.run_sync(Base.metadata.create_all)
                print("¡Tabla 'data_ugel_full' creada con éxito!")
    except Exception as e:
        print(f"Error comprobando o creando la tabla: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_table())
