import asyncio
from sqlalchemy import select
from app.database import engine

async def test_connection():
    print("Iniciando prueba de conexión asíncrona a MySQL...")
    try:
        async with engine.connect() as conn:
            result = await conn.execute(select(1))
            val = result.scalar()
            print(f"¡CONEXIÓN EXITOSA! MySQL respondió: {val}")
    except Exception as e:
        print(f"ERROR DE CONEXIÓN: {e}")
    finally:
        await engine.dispose()
        print("Conexión liberada.")

if __name__ == "__main__":
    asyncio.run(test_connection())
