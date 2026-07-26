import asyncio
from sqlalchemy import text
from app.database import engine

async def add_column():
    print("Modificando tabla creditos en MySQL para agregar columna convenio...")
    try:
        async with engine.connect() as conn:
            # Check if column exists first
            result = await conn.execute(text("DESCRIBE creditos"))
            cols = [col[0] for col in result.all()]
            
            if "convenio" not in cols:
                await conn.execute(text("ALTER TABLE creditos ADD COLUMN convenio VARCHAR(50) NULL"))
                print("¡Columna convenio agregada exitosamente!")
            else:
                print("La columna convenio ya existe.")
    except Exception as e:
        print(f"Error al agregar columna: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(add_column())
