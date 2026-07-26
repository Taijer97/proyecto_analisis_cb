import asyncio
from sqlalchemy import text
from app.database import engine

async def check_columns():
    print("Inspectores de columnas de la tabla creditos...")
    try:
        async with engine.connect() as conn:
            result = await conn.execute(text("DESCRIBE creditos"))
            columns = result.all()
            for col in columns:
                print(f"Columna: {col[0]}, Tipo: {col[1]}")
    except Exception as e:
        print(f"Error al describir tabla: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_columns())
