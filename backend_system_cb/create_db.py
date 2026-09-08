import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from dotenv import load_dotenv

load_dotenv()

async def create_db():
    print("Conectando a MySQL para verificar/crear la base de datos 'system_cb'...")
    uri = "mysql+aiomysql://admin:edf3fb26e865a21a84797263f503bcdf@100.75.189.26:3306/"
    engine = create_async_engine(uri)
    try:
        async with engine.connect() as conn:
            # We use conn.execute with text or raw sql query string
            # In SQLAlchemy 2.0, execute expects a executable object, but raw text can be run as:
            from sqlalchemy import text
            await conn.execute(text("CREATE DATABASE IF NOT EXISTS system_cb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"))
            # Commit the transaction explicitly since DDL requires it in some connections
            await conn.commit()
            print("¡Base de datos 'system_cb' creada o verificada exitosamente!")
    except Exception as e:
        print(f"Error al crear la base de datos: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(create_db())
