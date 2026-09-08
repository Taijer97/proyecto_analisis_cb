"""
Diagnóstico: valores únicos de 'convenio' en data_ugel_full
"""
import asyncio
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from sqlalchemy import text
from app.database import engine

async def check():
    async with engine.begin() as conn:
        r = await conn.execute(text("""
            SELECT convenio, COUNT(*) as cnt
            FROM data_ugel_full
            GROUP BY convenio
            ORDER BY cnt DESC
        """))
        rows = r.fetchall()
        print(f"\nValores de 'convenio' en data_ugel_full ({len(rows)} distintos):\n")
        for row in rows:
            print(f"  convenio='{row[0]}'  -> {row[1]} registros")

asyncio.run(check())
