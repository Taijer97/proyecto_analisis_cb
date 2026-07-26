import asyncio
import os
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.database import engine
from app.models import AppVersion
from sqlalchemy import select

async def check():
    async with engine.connect() as conn:
        res = await conn.execute(select(AppVersion))
        rows = res.all()
        print("Cargados en base de datos:")
        for r in rows:
            print(f"ID: {r.id} | Código: {r.version_code} | Nombre: {r.version_name} | Activo: {r.activo} | APK: {r.apk_filename}")

if __name__ == "__main__":
    asyncio.run(check())
