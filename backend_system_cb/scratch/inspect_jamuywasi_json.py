"""
Diagnóstico: estructura del primer credito en el JSON de Jamuywasi
"""
import asyncio
import aiohttp
import json
import sys
import os

BASE = 'https://gnsis-api.jamuywasi.com/api/creditos/masivos'
API_KEY = '8598a641a090cf8cb71b2e5a918e9adf'
HEADERS = {
    'Content-Type': 'application/json',
    'accept': 'application/json',
    'x-api-key': API_KEY,
    'User-Agent': 'SystemCreditApp/1.0',
}
CONVENIO = 'UGELAT'

def p(s):
    """Print safe for Windows console"""
    print(s.encode('ascii', 'replace').decode('ascii'))

async def main():
    async with aiohttp.ClientSession() as session:
        async with session.post(BASE, headers=HEADERS,
            json={'dnis': [''], 'convenio': CONVENIO, 'nivel': ''}) as resp:
            start_data = await resp.json()
            job_id = start_data.get('job_id')
            p(f"Job ID: {job_id}")

        for attempt in range(30):
            await asyncio.sleep(4)
            async with session.get(f'{BASE}/{job_id}',
                headers={'accept': 'application/json', 'x-api-key': API_KEY, 'User-Agent': 'Mozilla/5.0'}) as resp:
                poll_data = await resp.json(content_type=None)
                job_info = poll_data.get('job', {})
                estado = poll_data.get('estado') or job_info.get('status', '')
                total = poll_data.get('total', 0) or job_info.get('total', 0)
                procesados = poll_data.get('procesados', 0) or job_info.get('procesados', 0)
                p(f"  [{attempt+1}] estado={estado} {procesados}/{total}")
                
                completado = (estado == 'COMPLETADO' or job_info.get('completado') == True or
                              (total > 0 and procesados >= total))
                if completado:
                    data_block = poll_data.get('data')
                    creditos_list = []
                    if isinstance(data_block, dict) and isinstance(data_block.get('data'), list):
                        creditos_list = data_block['data']
                    elif isinstance(data_block, list):
                        creditos_list = data_block
                    elif isinstance(poll_data.get('creditos'), list):
                        creditos_list = poll_data['creditos']
                    
                    p(f"\nTotal creditos en lista: {len(creditos_list)}")
                    
                    if creditos_list:
                        first = creditos_list[0]
                        p(f"\n=== PRIMER ITEM - top claves: {list(first.keys() if isinstance(first, dict) else [])} ===")
                        
                        if 'credito' in first:
                            cred = first['credito']
                            p(f"\nfirst['credito'] claves: {list(cred.keys()) if isinstance(cred, dict) else type(cred)}")
                            p(f"  dni={cred.get('dni', 'N/A')}")
                            p(f"  id={cred.get('id', 'N/A')}")
                            p(f"  estado={cred.get('estado', 'N/A')}")
                            p(f"  monto_total={cred.get('monto_total', 'N/A')}")
                            p(f"  deuda_total={cred.get('deuda_total', 'N/A')}")
                            p(f"  convenio={cred.get('convenio', 'N/A')}")
                            p(f"  numero_cuotas={cred.get('numero_cuotas', 'N/A')}")
                            p(f"  historial_cuotas exists: {'historial_cuotas' in cred}")
                            if 'historial_cuotas' in cred:
                                p(f"  historial_cuotas len: {len(cred['historial_cuotas'])}")
                                if cred['historial_cuotas']:
                                    hc = cred['historial_cuotas'][0]
                                    p(f"  primera cuota claves: {list(hc.keys()) if isinstance(hc, dict) else type(hc)}")
                        
                        # Top-level keys on item itself
                        p(f"\nItem top-level claves: {list(first.keys())}")
                        p(f"  item['success']={first.get('success', 'N/A')}")
                        p(f"  item['dni']={first.get('dni', 'N/A')}")
                        p(f"  item['cliente']={first.get('cliente', 'N/A')}")
                        p(f"  item['id']={first.get('id', 'N/A')}")
                        
                        # Write first item to file for full inspection
                        with open('scratch/first_item.json', 'w', encoding='utf-8') as f:
                            json.dump(first, f, indent=2, ensure_ascii=False, default=str)
                        p("\nPrimer item guardado en scratch/first_item.json")
                    break

asyncio.run(main())
