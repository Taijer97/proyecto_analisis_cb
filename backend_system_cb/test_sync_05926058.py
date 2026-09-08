import asyncio
from app.database import SessionLocal
from app.services.credit_sync import fetch_and_sync_credits_by_dni

async def test_sync():
    async with SessionLocal() as db:
        print("Sincronizando DNI 05926058...")
        credits = await fetch_and_sync_credits_by_dni('05926058', db)
        print(f"Créditos sincronizados con éxito: {len(credits) if credits else 0}")
        if credits:
            for c in credits:
                print(f"  - Contrato #{c.numero_contrato} | Prestado: S/ {c.monto_prestado} | Saldo: S/ {c.saldo_pendiente} | Cuotas Pagadas: {c.cuotas_pagadas}/{c.cuotas_totales}")

if __name__ == "__main__":
    asyncio.run(test_sync())
