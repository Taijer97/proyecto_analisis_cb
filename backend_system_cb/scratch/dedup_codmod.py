"""
Script de migración: deduplicar codmod en data_ugel_full
=========================================================
Ejecutar UNA VEZ para limpiar los duplicados existentes en la base de datos.

Por cada codmod que aparezca en más de un registro:
  - Conserva el registro con el id MÁS ALTO (el más reciente / el ingreso más reciente).
  - Elimina todos los registros anteriores con ese mismo codmod.

También deduplica por DNI (para los registros sin codmod).

Uso:
    python scratch/dedup_codmod.py
"""

import asyncio
import sys
import os

# Add project root to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import text
from app.database import engine


async def dedup_codmod():
    async with engine.begin() as conn:
        print("=" * 60)
        print("DEDUPLICACION DE CODMOD EN data_ugel_full")
        print("=" * 60)

        # --- Paso 1: Detectar total de registros ---
        total_result = await conn.execute(text("SELECT COUNT(*) FROM data_ugel_full"))
        total_before = total_result.scalar()
        print(f"\n Total de registros antes: {total_before}")

        # --- Paso 2: Dedup por codmod no vacio ---
        dup_result = await conn.execute(text("""
            SELECT codmod, COUNT(*) as cnt
            FROM data_ugel_full
            WHERE codmod IS NOT NULL AND codmod != ''
            GROUP BY codmod
            HAVING cnt > 1
            ORDER BY cnt DESC
        """))
        dup_codmods = dup_result.fetchall()

        print(f"\nCodmods duplicados encontrados: {len(dup_codmods)}")
        deleted_codmod = 0

        for row in dup_codmods:
            codmod_val, cnt = row[0], row[1]
            # Obtener todos los ids, el mas alto primero
            ids_result = await conn.execute(
                text("SELECT id, dni FROM data_ugel_full WHERE codmod = :codmod ORDER BY id DESC"),
                {"codmod": codmod_val}
            )
            ids_rows = ids_result.fetchall()
            keep_id = ids_rows[0][0]
            keep_dni = ids_rows[0][1]
            to_delete = [r[0] for r in ids_rows[1:]]

            print(f"  codmod={codmod_val}: conservando id={keep_id} (DNI={keep_dni}), "
                  f"eliminando {len(to_delete)} duplicados: {to_delete}")

            if to_delete:
                placeholders = ", ".join(str(i) for i in to_delete)
                await conn.execute(
                    text(f"DELETE FROM data_ugel_full WHERE id IN ({placeholders})")
                )
                deleted_codmod += len(to_delete)

        print(f"\nEliminados por codmod duplicado: {deleted_codmod}")

        # --- Paso 3: Dedup por DNI (sin codmod) ---
        dup_dni_result = await conn.execute(text("""
            SELECT dni, COUNT(*) as cnt
            FROM data_ugel_full
            WHERE codmod IS NULL OR codmod = ''
            GROUP BY dni
            HAVING cnt > 1
        """))
        dup_dnis = dup_dni_result.fetchall()

        print(f"\nDNIs duplicados sin codmod: {len(dup_dnis)}")
        deleted_dni = 0

        for row in dup_dnis:
            dni_val, cnt = row[0], row[1]
            ids_result = await conn.execute(
                text("""
                    SELECT id FROM data_ugel_full
                    WHERE dni = :dni AND (codmod IS NULL OR codmod = '')
                    ORDER BY id DESC
                """),
                {"dni": dni_val}
            )
            ids = [r[0] for r in ids_result.fetchall()]
            to_delete = ids[1:]
            if to_delete:
                placeholders = ", ".join(str(i) for i in to_delete)
                await conn.execute(
                    text(f"DELETE FROM data_ugel_full WHERE id IN ({placeholders})")
                )
                deleted_dni += len(to_delete)
                print(f"  DNI={dni_val}: eliminados {len(to_delete)} duplicados sin codmod")

        print(f"\nEliminados por DNI duplicado (sin codmod): {deleted_dni}")

        # --- Resumen ---
        total_after_result = await conn.execute(text("SELECT COUNT(*) FROM data_ugel_full"))
        total_after = total_after_result.scalar()
        total_deleted = deleted_codmod + deleted_dni

        print("\n" + "=" * 60)
        print("RESUMEN")
        print("=" * 60)
        print(f"  Registros antes:              {total_before}")
        print(f"  Registros eliminados (total): {total_deleted}")
        print(f"    - Por codmod duplicado:     {deleted_codmod}")
        print(f"    - Por DNI sin codmod:       {deleted_dni}")
        print(f"  Registros despues:            {total_after}")
        print("=" * 60)

        if total_deleted == 0:
            print("\nNo se encontraron duplicados. La tabla ya esta limpia.")
        else:
            print(f"\nDeduplicacion completada exitosamente.")


if __name__ == "__main__":
    asyncio.run(dedup_codmod())
