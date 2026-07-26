import asyncio
from sqlalchemy import text
from app.database import engine

async def kill_locks():
    print("Iniciando análisis de procesos en MySQL para liberar bloqueos...")
    try:
        async with engine.connect() as conn:
            # Get process list
            result = await conn.execute(text("SHOW PROCESSLIST"))
            processes = result.fetchall()
            
            print(f"Encontrados {len(processes)} procesos activos:")
            # Get current connection ID
            curr_res = await conn.execute(text("SELECT CONNECTION_ID()"))
            current_id = curr_res.scalar()
            print(f"Current Thread ID: {current_id}")
            
            for p in processes:
                proc_id, user_name, host, db_name, cmd, time_elapsed, state, info = p
                if user_name == "taijer97" and proc_id != current_id:
                    print(f"Matando proceso ID {proc_id} ({cmd}, {state}, DB: {db_name})...")
                    try:
                        await conn.execute(text(f"KILL {proc_id}"))
                        print(f"Proceso {proc_id} eliminado.")
                    except Exception as e:
                        print(f"No se pudo matar {proc_id}: {e}")
                            
    except Exception as e:
        print(f"Error analizando procesos: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    import os
    os.environ["PYTHONPATH"] = "."
    asyncio.run(kill_locks())
