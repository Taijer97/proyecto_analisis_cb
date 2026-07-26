import asyncio
from sqlalchemy import select
from app.database import engine
from app.models import Usuario, Role

async def check_users():
    print("Consultando usuarios registrados...")
    try:
        async with engine.connect() as conn:
            from sqlalchemy.orm import Session
            # Run simple query to fetch users
            result = await conn.execute(select(Usuario.username, Usuario.dni))
            users = result.all()
            print(f"Usuarios encontrados ({len(users)}):")
            for u in users:
                print(f"- Usuario: {u[0]}, DNI: {u[1]}")
    except Exception as e:
        print(f"Error al consultar usuarios: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_users())
