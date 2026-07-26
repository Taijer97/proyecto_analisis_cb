import asyncio
import time
from sqlalchemy import text
from app.database import engine, SessionLocal
from app.models import DataUgelFull

async def test_insert():
    print("Iniciando prueba de inserción en data_ugel_full...")
    start_time = time.time()
    try:
        async with SessionLocal() as db:
            # 1. Clean the table
            print("Limpiando la tabla...")
            t0 = time.time()
            await db.execute(text("DELETE FROM data_ugel_full"))
            await db.commit()
            print(f"Limpieza completada en {time.time() - t0:.2f}s")
            
            # 2. Add a record
            print("Insertando registro...")
            t1 = time.time()
            rec = DataUgelFull(
                dni="00009688",
                nombres="DIANA VIVIANA",
                paterno="ABAD",
                materno="DIAZ",
                bruto=5701.12,
                dscto=2238.68,
                liquidez=3462.44,
                ii_ee="FAUSTINO MALDONADO"
            )
            db.add(rec)
            await db.commit()
            print(f"Inserción completada en {time.time() - t1:.2f}s")
            
    except Exception as e:
        print(f"ERROR durante inserción: {e}")
    finally:
        await engine.dispose()
        print(f"Prueba completada en {time.time() - start_time:.2f}s total")

if __name__ == "__main__":
    import os
    os.environ["PYTHONPATH"] = "."
    asyncio.run(test_insert())
