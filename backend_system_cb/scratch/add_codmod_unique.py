"""
Script de migración: agregar restricción UNIQUE en codmod de data_ugel_full
===========================================================================
Ejecutar DESPUÉS de dedup_codmod.py para garantizar que no vuelvan a crearse duplicados.

IMPORTANTE: Solo ejecutar si ya no quedan duplicados (dedup_codmod.py ya fue ejecutado).

Uso:
    python scratch/add_codmod_unique.py
"""

import asyncio
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import text
from app.database import engine


async def add_unique_constraint():
    async with engine.begin() as conn:
        print("=" * 60)
        print("AGREGAR UNIQUE CONSTRAINT EN data_ugel_full.codmod")
        print("=" * 60)

        # Verificar que no hay duplicados antes de aplicar la restriccion
        dup_result = await conn.execute(text("""
            SELECT codmod, COUNT(*) as cnt
            FROM data_ugel_full
            WHERE codmod IS NOT NULL AND codmod != ''
            GROUP BY codmod
            HAVING cnt > 1
            LIMIT 5
        """))
        dups = dup_result.fetchall()

        if dups:
            print(f"\nERROR: Aun hay {len(dups)}+ codmods duplicados. Ejecuta dedup_codmod.py primero.")
            for d in dups:
                print(f"  codmod={d[0]}: {d[1]} registros")
            return

        print("\nNo hay duplicados. Procediendo a crear la restriccion UNIQUE...")

        # Verificar si ya existe el constraint
        existing = await conn.execute(text("""
            SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
            WHERE TABLE_SCHEMA = DATABASE()
              AND TABLE_NAME = 'data_ugel_full'
              AND CONSTRAINT_NAME = 'uq_data_ugel_full_codmod'
        """))
        if existing.scalar() > 0:
            print("El constraint 'uq_data_ugel_full_codmod' ya existe. Nada que hacer.")
            return

        # Crear el constraint UNIQUE (permite NULL porque no todos tienen codmod)
        await conn.execute(text("""
            ALTER TABLE data_ugel_full
            ADD CONSTRAINT uq_data_ugel_full_codmod UNIQUE (codmod)
        """))

        print("Constraint UNIQUE en codmod agregado exitosamente.")
        print("\nAhora la base de datos rechazara automaticamente insertar")
        print("dos registros con el mismo codmod.")


if __name__ == "__main__":
    asyncio.run(add_unique_constraint())
