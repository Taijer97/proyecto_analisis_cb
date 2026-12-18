import asyncio
import csv
import io
import uuid
import logging
import re
from typing import List, Optional
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File, Form
from sqlalchemy import text, select, func, or_
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db, SessionLocal
from app.security import require_roles, PANEL_ROLES
from app.models import DataUgelFull, Cliente, Credito
from app.services.credit_sync import ESTADO_NO_VIGENTE
from app.schemas import DataUgelResponse, DataUgelUpdate
from app.services.websocket import manager

logger = logging.getLogger("app.routers.data_ugel")
router = APIRouter(
    prefix="/data-ugel",
    tags=["Base de Datos UGEL"],
    dependencies=[Depends(require_roles(*PANEL_ROLES))],
)

SPANISH_MONTHS = {
    'ene': 'jan', 'feb': 'feb', 'mar': 'mar', 'abr': 'apr',
    'may': 'may', 'jun': 'jun', 'jul': 'jul', 'ago': 'aug',
    'set': 'sep', 'sep': 'sep', 'oct': 'oct', 'nov': 'nov', 'dic': 'dec'
}

def parse_float(val: str) -> Optional[float]:
    if not val or val.strip() == '':
        return None
    # Remove commas (thousands separators) and strip whitespace
    val_clean = val.replace(',', '').replace(' ', '').strip()
    try:
        return float(val_clean)
    except ValueError:
        return None

def parse_date(val: str) -> Optional[datetime.date]:
    if not val or not str(val).strip():
        return None
    clean_val = re.sub(r'\s+', ' ', str(val).strip())
    formats = [
        '%d/%m/%Y', '%Y-%m-%d', '%d-%m-%Y', '%Y/%m/%d',
        '%b %d %Y %I:%M%p', '%b %d %Y %I:%M %p', '%b %d %Y %H:%M:%S', '%b %d %Y',
        '%d-%b-%Y', '%d/%b/%Y', '%Y-%m-%dT%H:%M:%S', '%Y-%m-%dT%H:%M:%S.%f',
        '%m/%d/%Y', '%d.%m.%Y'
    ]
    for fmt in formats:
        try:
            return datetime.strptime(clean_val, fmt).date()
        except ValueError:
            pass
            
    parts = clean_val.split(' ')
    if parts:
        first_word = parts[0].lower()[:3]
        if first_word in SPANISH_MONTHS:
            parts[0] = SPANISH_MONTHS[first_word].capitalize()
            translated_val = ' '.join(parts)
            for fmt in formats:
                try:
                    return datetime.strptime(translated_val, fmt).date()
                except ValueError:
                    pass

    try:
        from dateutil import parser
        return parser.parse(clean_val, dayfirst=True).date()
    except Exception:
        pass

    logger.warning(f"No se pudo parsear la fecha: '{val}'")
    return None

async def _detalle_bajas(db: AsyncSession, convenio: str, codmods_in_csv: set) -> List[dict]:
    """
    Plazas del convenio que están en la base pero NO en el archivo: son las que se eliminan
    (docentes que ya no trabajan). Incluye si el DNI tiene un crédito vigente con la cooperativa.
    """
    if not convenio or not codmods_in_csv:
        return []
    result = await db.execute(
        select(DataUgelFull).filter(
            DataUgelFull.convenio == convenio,
            DataUgelFull.codmod.isnot(None),
            DataUgelFull.codmod.notin_(list(codmods_in_csv)),
        ).order_by(DataUgelFull.paterno, DataUgelFull.materno, DataUgelFull.nombres)
    )
    plazas = result.scalars().all()
    if not plazas:
        return []

    # Deuda vigente por DNI (excluye contratos que el origen ya no devuelve)
    dnis = list({p.dni for p in plazas if p.dni})
    deuda_por_dni: dict = {}
    for i in range(0, len(dnis), 1000):
        res_cr = await db.execute(
            select(Cliente.dni, func.count(Credito.id), func.sum(Credito.saldo_pendiente))
            .join(Credito, Credito.cliente_id == Cliente.id)
            .filter(Cliente.dni.in_(dnis[i:i + 1000]), Credito.estado != ESTADO_NO_VIGENTE)
            .group_by(Cliente.dni)
        )
        for dni, n, saldo in res_cr.all():
            deuda_por_dni[dni] = (int(n or 0), float(saldo or 0.0))

    detalle = []
    for p in plazas:
        n_cred, saldo = deuda_por_dni.get(p.dni, (0, 0.0))
        detalle.append({
            "id": p.id,
            "dni": p.dni,
            "paterno": p.paterno,
            "materno": p.materno,
            "nombres": p.nombres,
            "codmod": p.codmod,
            "cargo": p.cargo,
            "ii_ee": p.ii_ee,
            "tipser": p.tipser,
            "liquidez": p.liquidez,
            "fecha_termino": p.fecha_termino.isoformat() if p.fecha_termino else None,
            "creditos_vigentes": n_cred,
            "saldo_pendiente": round(saldo, 2),
        })
    return detalle


def clean_header(h: str) -> str:
    if not h:
        return ""
    return h.replace('\ufeff', '').replace('.', '').replace('_', '').replace(' ', '').strip().upper()

@router.post("/validate")
async def validate_csv_ugel(file: UploadFile = File(...), convenio: str = Form(""), db: AsyncSession = Depends(get_db)):
    """
    Evalúa si un archivo CSV cumple con el formato y columnas requeridas de UGEL.
    Retorna un reporte con columnas mapeadas, cantidad de filas y advertencias de formato.
    """
    logger.info(f"NOC: Validando archivo de plazas UGEL: {file.filename}")
    try:
        contents = await file.read()
        try:
            decoded = contents.decode("utf-8-sig")
        except UnicodeDecodeError:
            decoded = contents.decode("latin-1")

        csv_file = io.StringIO(decoded)
        reader = csv.reader(csv_file, delimiter=';')
        
        try:
            raw_headers = next(reader)
        except StopIteration:
            return {
                "success": False,
                "error": "El archivo CSV está vacío.",
                "filename": file.filename,
                "total_rows": 0,
                "valid_rows": 0,
                "invalid_rows": 0,
                "columns": {},
                "preview": []
            }
            
        headers = [h.strip() for h in raw_headers]
        normalized_headers = [clean_header(h) for h in headers]
        
        header_map = {
            "II.EE": "ii_ee", "CODMOD": "codmod", "CARGO": "cargo", 
            "PATERNO": "paterno", "MATERNO": "materno", "NOMBRES": "nombres", 
            "DNI": "dni", "BRUTO": "bruto", "DSCTO": "dscto", "LIQUIDEZ": "liquidez", 
            "SALDO_DISPONIBLE": "saldo_disponible", "CONVENIO": "convenio", 
            "NIVEL_MAGISTERIAL": "nivel_magisterial", "HORAS": "horas", "TIPSER": "tipser", 
            "FECHA_INICIO": "fecha_inicio", "FECHA_TERMINO": "fecha_termino", 
            "LEYPERMANENTE": "ley_permanente", "NACIMIENTO": "nacimiento"
        }
        
        columns_report = {}
        indices = {}
        for key, field in header_map.items():
            norm_key = clean_header(key)
            try:
                idx = normalized_headers.index(norm_key)
                columns_report[field] = {
                    "expected": key,
                    "found": True,
                    "csv_header": headers[idx],
                    "index": idx
                }
                indices[field] = idx
            except ValueError:
                found = False
                for idx, norm_h in enumerate(normalized_headers):
                    if norm_key in norm_h or norm_h in norm_key:
                        columns_report[field] = {
                            "expected": key,
                            "found": True,
                            "csv_header": headers[idx],
                            "index": idx
                        }
                        indices[field] = idx
                        found = True
                        break
                if not found:
                    columns_report[field] = {
                        "expected": key,
                        "found": False,
                        "csv_header": None,
                        "index": None
                    }
                    indices[field] = None

        dni_info = columns_report.get("dni", {})
        if not dni_info.get("found", False):
            return {
                "success": False,
                "error": "La columna obligatoria 'DNI' no fue encontrada en el archivo.",
                "filename": file.filename,
                "total_rows": 0,
                "valid_rows": 0,
                "invalid_rows": 0,
                "columns": columns_report,
                "preview": []
            }

        total_rows = 0
        valid_rows = 0
        invalid_rows = 0
        preview_data = []
        format_warnings = []

        dni_index = indices["dni"]
        codmod_index = indices.get("codmod")
        codmods_in_csv_set = set()
        
        for idx_row, row in enumerate(reader, start=1):
            if not row or len(row) == 0:
                continue
            total_rows += 1
            
            dni_val = row[dni_index].strip() if dni_index < len(row) else ""
            
            if codmod_index is not None and codmod_index < len(row):
                cm_val = row[codmod_index].strip()
                if cm_val:
                    codmods_in_csv_set.add(cm_val)
                    
            if not dni_val:
                invalid_rows += 1
                if len(format_warnings) < 20:
                    format_warnings.append(f"Fila {idx_row}: DNI vacío, se omitirá esta fila.")
                continue
            
            valid_rows += 1
            
            if len(preview_data) < 5:
                def get_cell(field):
                    i = indices[field]
                    if i is not None and i < len(row):
                        return row[i].strip()
                    return None

                bruto_str = get_cell("bruto")
                bruto_val = parse_float(bruto_str)
                if bruto_str and bruto_val is None and len(format_warnings) < 20:
                    format_warnings.append(f"Fila {idx_row}: No se pudo parsear el sueldo BRUTO '{bruto_str}' (se guardará como vacío).")

                dscto_str = get_cell("dscto")
                dscto_val = parse_float(dscto_str)
                if dscto_str and dscto_val is None and len(format_warnings) < 20:
                    format_warnings.append(f"Fila {idx_row}: No se pudo parsear el DSCTO '{dscto_str}' (se guardará como vacío).")

                liq_str = get_cell("liquidez")
                liq_val = parse_float(liq_str)
                if liq_str and liq_val is None and len(format_warnings) < 20:
                    format_warnings.append(f"Fila {idx_row}: No se pudo parsear la LIQUIDEZ '{liq_str}' (se guardará como vacío).")

                fecha_ini_str = get_cell("fecha_inicio")
                fecha_ini_val = parse_date(fecha_ini_str)
                if fecha_ini_str and fecha_ini_val is None and len(format_warnings) < 20:
                    format_warnings.append(f"Fila {idx_row}: No se pudo parsear la FECHA_INICIO '{fecha_ini_str}' (se guardará como vacío).")

                preview_record = {
                    "ii_ee": get_cell("ii_ee"),
                    "codmod": get_cell("codmod"),
                    "cargo": get_cell("cargo"),
                    "paterno": get_cell("paterno"),
                    "materno": get_cell("materno"),
                    "nombres": get_cell("nombres"),
                    "dni": dni_val,
                    "bruto": bruto_val,
                    "dscto": dscto_val,
                    "liquidez": liq_val,
                    "convenio": get_cell("convenio"),
                    "tipser": get_cell("tipser")
                }
                preview_data.append(preview_record)

        missing_optionals = [col_info["expected"] for col_field, col_info in columns_report.items() if not col_info["found"]]
        
        if convenio:
            stmt_count = select(func.count(DataUgelFull.id)).filter(DataUgelFull.convenio == convenio)
            current_db_count = (await db.execute(stmt_count)).scalar() or 0
            
            stmt_codmods = select(DataUgelFull.codmod).filter(
                DataUgelFull.convenio == convenio,
                DataUgelFull.codmod.isnot(None)
            )
            db_codmods = set(r[0] for r in (await db.execute(stmt_codmods)).fetchall())
            to_delete_estimate = len(db_codmods - codmods_in_csv_set)
            to_delete = await _detalle_bajas(db, convenio, codmods_in_csv_set)
        else:
            current_db_count = 0
            to_delete_estimate = 0
            to_delete = []
        
        return {
            "success": True,
            "filename": file.filename,
            "total_rows": total_rows,
            "valid_rows": valid_rows,
            "invalid_rows": invalid_rows,
            "columns": columns_report,
            "missing_optional": missing_optionals,
            "preview": preview_data,
            "warnings": format_warnings,
            "convenio": convenio,
            "current_db_count": current_db_count,
            "codmods_in_csv": len(codmods_in_csv_set),
            "to_delete_estimate": to_delete_estimate,
            "to_delete": to_delete
        }

    except Exception as e:
        logger.error(f"Error al validar archivo CSV: {e}")
        return {
            "success": False,
            "error": f"Error procesando el archivo CSV: {str(e)}",
            "filename": file.filename,
            "total_rows": 0,
            "valid_rows": 0,
            "invalid_rows": 0,
            "columns": {},
            "preview": []
        }

# Cargas en curso/terminadas (en memoria del proceso). La carga corre en segundo plano
# porque con miles de filas tarda más que el tiempo máximo del proxy (504 Gateway Timeout).
_CARGAS: dict = {}
_TAREAS_CARGA: set = set()
_MAX_CARGAS_GUARDADAS = 20


@router.post("/upload", status_code=status.HTTP_202_ACCEPTED)
async def upload_csv_ugel(file: UploadFile = File(...), convenio: str = Form("")):
    """
    Recibe el CSV (;) de plazas UGEL y lo procesa en segundo plano.
    Responde enseguida con un `job_id`; el resultado se consulta en GET /data-ugel/upload/{job_id}
    y el avance llega por WebSocket (`ugel_upload_progress`).
    """
    contents = await file.read()
    if not contents:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="El archivo CSV está vacío.")

    en_curso = [j for j in _CARGAS.values() if j["status"] == "in_progress" and j["convenio"] == convenio]
    if en_curso:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail=f"Ya hay una carga en curso para {convenio or 'este convenio'}.")

    job_id = uuid.uuid4().hex
    _CARGAS[job_id] = {
        "job_id": job_id,
        "status": "in_progress",
        "convenio": convenio,
        "filename": file.filename,
        "started_at": datetime.now().isoformat(),
        "finished_at": None,
        "result": None,
        "error": None,
    }
    tarea = asyncio.create_task(_ejecutar_carga(job_id, contents, file.filename, convenio))
    _TAREAS_CARGA.add(tarea)
    tarea.add_done_callback(_TAREAS_CARGA.discard)
    return {"success": True, "job_id": job_id, "status": "in_progress"}


@router.get("/upload/{job_id}")
async def estado_carga_ugel(job_id: str):
    job = _CARGAS.get(job_id)
    if not job:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Carga no encontrada (el servidor pudo reiniciarse).")
    return job


async def _ejecutar_carga(job_id: str, contents: bytes, filename: str, convenio: str):
    job = _CARGAS[job_id]
    try:
        async with SessionLocal() as db:
            job["result"] = await _procesar_carga(contents, filename, convenio, db)
        job["status"] = "completed"
    except HTTPException as e:
        job["status"] = "failed"
        job["error"] = e.detail
    except Exception as e:  # noqa: BLE001
        logger.exception(f"Error en carga UGEL {job_id}")
        job["status"] = "failed"
        job["error"] = f"Error interno procesando el archivo CSV: {e}"
    finally:
        job["finished_at"] = datetime.now().isoformat()
        if job["status"] == "failed":
            await manager.broadcast({
                "event": "ugel_upload_progress",
                "data": {"progress": 0.0, "processed": 0, "total": 0, "status": "failed", "message": job["error"]},
            })
        # Conserva solo las últimas cargas terminadas
        terminadas = sorted((j for j in _CARGAS.values() if j["status"] != "in_progress"), key=lambda j: j["finished_at"] or "")
        for viejo in terminadas[:-_MAX_CARGAS_GUARDADAS]:
            _CARGAS.pop(viejo["job_id"], None)


async def _procesar_carga(contents: bytes, filename: str, convenio: str, db: AsyncSession) -> dict:
    """Carga un CSV delimitado por punto y coma (;) de plazas UGEL (upsert + baja de huérfanos)."""
    logger.info(f"NOC: Iniciando carga de archivo de plazas UGEL: {filename}")

    try:
        try:
            decoded = contents.decode("utf-8-sig")
        except UnicodeDecodeError:
            decoded = contents.decode("latin-1")

        csv_file = io.StringIO(decoded)
        reader = csv.reader(csv_file, delimiter=';')
        
        try:
            raw_headers = next(reader)
        except StopIteration:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El archivo CSV está vacío."
            )
            
        headers = [h.strip() for h in raw_headers]
        normalized_headers = [clean_header(h) for h in headers]
        
        header_map = {
            "II.EE": "ii_ee", "CODMOD": "codmod", "CARGO": "cargo", 
            "PATERNO": "paterno", "MATERNO": "materno", "NOMBRES": "nombres", 
            "DNI": "dni", "BRUTO": "bruto", "DSCTO": "dscto", "LIQUIDEZ": "liquidez", 
            "SALDO_DISPONIBLE": "saldo_disponible", "CONVENIO": "convenio", 
            "NIVEL_MAGISTERIAL": "nivel_magisterial", "HORAS": "horas", "TIPSER": "tipser", 
            "FECHA_INICIO": "fecha_inicio", "FECHA_TERMINO": "fecha_termino", 
            "LEYPERMANENTE": "ley_permanente", "NACIMIENTO": "nacimiento"
        }
        
        indices = {}
        for key, field in header_map.items():
            norm_key = clean_header(key)
            try:
                indices[field] = normalized_headers.index(norm_key)
            except ValueError:
                found = False
                for idx, norm_h in enumerate(normalized_headers):
                    if norm_key in norm_h or norm_h in norm_key:
                        indices[field] = idx
                        found = True
                        break
                if not found:
                    indices[field] = None
                    logger.warning(f"Columna '{key}' no encontrada en el CSV. Se guardará como vacío.")

        # Ensure at least DNI column is present
        if indices["dni"] is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="La columna de búsqueda 'DNI' es requerida y no fue encontrada."
            )

        csv_rows = []
        dnis_in_csv = set()
        
        for row in reader:
            if not row or len(row) == 0:
                continue
            dni_val = row[indices["dni"]].strip() if indices["dni"] < len(row) else ""
            if not dni_val:
                continue
            dnis_in_csv.add(dni_val)
            csv_rows.append((dni_val, row))

        # Collect codmods in CSV for full-sync orphan cleanup
        codmods_in_csv = set()
        for _, row in csv_rows:
            codmod_idx = indices.get("codmod")
            if codmod_idx is not None and codmod_idx < len(row):
                codmod_val = row[codmod_idx].strip()
                if codmod_val:
                    codmods_in_csv.add(codmod_val)

        # Build UPSERT rows — one dict per CSV row
        # We use INSERT ... ON DUPLICATE KEY UPDATE so MySQL itself handles
        # the unique constraint on codmod atomically, no Python-side dedup needed.
        upsert_rows = []
        seen_codmods: set = set()   # deduplicate within the same CSV file
        seen_dnis: set = set()      # deduplicate within the same CSV file

        for dni_val, row in csv_rows:
            def get_cell(field, _row=row):
                idx = indices[field]
                if idx is not None and idx < len(_row):
                    v = _row[idx].strip()
                    return v if v != "" else None
                return None

            codmod_val = get_cell("codmod")

            # If this CSV contains duplicate codmod rows, keep only the first
            if codmod_val:
                if codmod_val in seen_codmods:
                    logger.warning(f"CSV contiene codmod duplicado '{codmod_val}' — se ignora la fila duplicada.")
                    continue
                seen_codmods.add(codmod_val)

            # If this CSV contains duplicate dni rows without a codmod, keep first
            if dni_val in seen_dnis and not codmod_val:
                logger.warning(f"CSV contiene dni duplicado '{dni_val}' sin codmod — se ignora la fila duplicada.")
                continue
            seen_dnis.add(dni_val)

            bruto_val = parse_float(get_cell("bruto"))
            dscto_val = parse_float(get_cell("dscto"))
            liquidez_val = parse_float(get_cell("liquidez"))
            saldo_val = parse_float(get_cell("saldo_disponible"))

            horas_str = get_cell("horas")
            horas_val = None
            if horas_str:
                try:
                    horas_val = int(parse_float(horas_str) or 0)
                except (ValueError, TypeError):
                    pass

            conv_val = get_cell("convenio") or convenio or None

            upsert_rows.append({
                "ii_ee": get_cell("ii_ee"),
                "codmod": codmod_val,
                "cargo": get_cell("cargo"),
                "paterno": get_cell("paterno"),
                "materno": get_cell("materno"),
                "nombres": get_cell("nombres"),
                "dni": dni_val,
                "bruto": bruto_val,
                "dscto": dscto_val,
                "liquidez": liquidez_val,
                "saldo_disponible": saldo_val,
                "convenio": conv_val,
                "nivel_magisterial": get_cell("nivel_magisterial"),
                "horas": horas_val,
                "tipser": get_cell("tipser"),
                "fecha_inicio": parse_date(get_cell("fecha_inicio")),
                "fecha_termino": parse_date(get_cell("fecha_termino")),
                "ley_permanente": get_cell("ley_permanente"),
                "nacimiento": parse_date(get_cell("nacimiento")),
            })

        total_to_save = len(upsert_rows)
        nuevos = 0
        actualizados = 0
        chunk_size = 500

        if upsert_rows:
            try:
                for i in range(0, total_to_save, chunk_size):
                    chunk = upsert_rows[i: i + chunk_size]

                    # Build a single INSERT ... ON DUPLICATE KEY UPDATE statement.
                    # The unique key is `codmod`. When codmod is NULL, MySQL treats
                    # each NULL as distinct so no duplicate conflict arises.
                    sql = text("""
                        INSERT INTO data_ugel_full
                            (ii_ee, codmod, cargo, paterno, materno, nombres,
                             dni, bruto, dscto, liquidez, saldo_disponible, convenio,
                             nivel_magisterial, horas, tipser, fecha_inicio, fecha_termino,
                             ley_permanente, nacimiento, created_at)
                        VALUES
                            (:ii_ee, :codmod, :cargo, :paterno, :materno, :nombres,
                             :dni, :bruto, :dscto, :liquidez, :saldo_disponible, :convenio,
                             :nivel_magisterial, :horas, :tipser, :fecha_inicio, :fecha_termino,
                             :ley_permanente, :nacimiento, NOW())
                        ON DUPLICATE KEY UPDATE
                            ii_ee            = COALESCE(VALUES(ii_ee),            ii_ee),
                            cargo            = COALESCE(VALUES(cargo),            cargo),
                            paterno          = COALESCE(VALUES(paterno),          paterno),
                            materno          = COALESCE(VALUES(materno),          materno),
                            nombres          = COALESCE(VALUES(nombres),          nombres),
                            dni              = VALUES(dni),
                            bruto            = COALESCE(VALUES(bruto),            bruto),
                            dscto            = COALESCE(VALUES(dscto),            dscto),
                            liquidez         = COALESCE(VALUES(liquidez),         liquidez),
                            saldo_disponible = COALESCE(VALUES(saldo_disponible), saldo_disponible),
                            convenio         = COALESCE(VALUES(convenio),         convenio),
                            nivel_magisterial= COALESCE(VALUES(nivel_magisterial),nivel_magisterial),
                            horas            = COALESCE(VALUES(horas),            horas),
                            tipser           = COALESCE(VALUES(tipser),           tipser),
                            fecha_inicio     = COALESCE(VALUES(fecha_inicio),     fecha_inicio),
                            fecha_termino    = COALESCE(VALUES(fecha_termino),    fecha_termino),
                            ley_permanente   = COALESCE(VALUES(ley_permanente),   ley_permanente),
                            nacimiento       = COALESCE(VALUES(nacimiento),       nacimiento),
                            created_at       = NOW()
                    """)

                    result = await db.execute(sql, chunk)
                    await db.commit()

                    # MySQL affected_rows: 1 = insert, 2 = update, 0 = no change
                    chunk_nuevos = sum(1 for _ in chunk)
                    nuevos += chunk_nuevos  # rough; will recalc below

                    progress = min(1.0, (i + len(chunk)) / total_to_save)
                    await manager.broadcast({
                        "event": "ugel_upload_progress",
                        "data": {
                            "progress": progress,
                            "processed": i + len(chunk),
                            "total": total_to_save,
                            "status": "in_progress",
                            "message": f"Actualizando base de datos... {i + len(chunk)} de {total_to_save} ({int(progress * 100)}%)"
                        }
                    })

                # We can't easily split insert vs update counts with ON DUPLICATE KEY,
                # so report total processed only.
                nuevos = total_to_save
                actualizados = 0

            except Exception as e:
                logger.error(f"Error durante la actualización en lotes: {e}")
                await db.rollback()
                await manager.broadcast({
                    "event": "ugel_upload_progress",
                    "data": {
                        "progress": 0.0,
                        "processed": 0,
                        "total": total_to_save,
                        "status": "failed",
                        "message": f"Error guardando plazas: {str(e)}"
                    }
                })
                raise HTTPException(
                    status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                    detail=f"Error al guardar los registros en base de datos: {str(e)}"
                )
            
        logger.info(f"NOC: Sincronización de plazas completada. Total procesadas: {total_to_save}")
        
        # === FULL SYNC: Eliminar registros del convenio que ya no están en el CSV ===
        deleted_count = 0
        eliminados_detalle: List[dict] = []
        if convenio:
            if codmods_in_csv:
                # Se guarda el detalle antes de borrar, para el reporte de bajas
                eliminados_detalle = await _detalle_bajas(db, convenio, codmods_in_csv)
                # Un solo DELETE por ids (antes se borraba fila por fila: muy lento con la BD remota)
                ids_bajas = [b["id"] for b in eliminados_detalle]
                for i in range(0, len(ids_bajas), 1000):
                    res_del = await db.execute(
                        DataUgelFull.__table__.delete().where(DataUgelFull.id.in_(ids_bajas[i:i + 1000]))
                    )
                    deleted_count += res_del.rowcount or 0
                if ids_bajas:
                    await db.commit()
                    logger.info(f"Full-sync {convenio}: eliminados {deleted_count} registros huérfanos.")
        
        # Notify React NOC dashboard in real-time
        await manager.broadcast({
            "event": "log_event",
            "data": {
                "message": f"Se actualizó la base de plazas de UGEL. Total procesados: {total_to_save} (Eliminados huérfanos: {deleted_count})",
                "type": "success"
            }
        })
        
        return {
            "success": True,
            "message": f"Se procesaron {total_to_save} registros (Eliminados huérfanos: {deleted_count}).",
            "total_importados": total_to_save,
            "nuevos": nuevos,
            "actualizados": actualizados,
            "eliminados": deleted_count,
            "eliminados_detalle": eliminados_detalle
        }

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error procesando carga de CSV: {e}")
        await db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno procesando el archivo CSV: {str(e)}"
        )

@router.get("", response_model=List[DataUgelResponse])
async def list_data_ugel(
    q: Optional[str] = None,
    tipser: Optional[str] = None,
    convenio: Optional[str] = None,
    limit: int = 100,
    offset: int = 0,
    db: AsyncSession = Depends(get_db)
):
    """
    Retorna la lista de registros de UGEL local con paginación y búsqueda.
    """
    stmt = select(DataUgelFull)
    
    # Filter by query (DNI or Nombres/Apellidos)
    if q:
        query_cleaned = f"%{q.strip()}%"
        stmt = stmt.filter(
            or_(
                DataUgelFull.dni.like(query_cleaned),
                DataUgelFull.nombres.like(query_cleaned),
                DataUgelFull.paterno.like(query_cleaned),
                DataUgelFull.materno.like(query_cleaned),
                DataUgelFull.ii_ee.like(query_cleaned)
            )
        )
        
    if tipser:
        stmt = stmt.filter(DataUgelFull.tipser == tipser)

    if convenio:
        stmt = stmt.filter(DataUgelFull.convenio == convenio)
        
    # Orden total (id al final) para que las páginas no repitan ni salten filas con apellidos iguales
    stmt = stmt.order_by(DataUgelFull.paterno.asc(), DataUgelFull.materno.asc(), DataUgelFull.nombres.asc(), DataUgelFull.id.asc())
    
    if limit > 0:
        stmt = stmt.limit(limit).offset(offset)
        
    result = await db.execute(stmt)
    return result.scalars().all()

@router.get("/count")
async def count_data_ugel(
    q: Optional[str] = None,
    tipser: Optional[str] = None,
    db: AsyncSession = Depends(get_db)
):
    """
    Retorna el total de registros que coinciden con los filtros (para paginación).
    """
    stmt = select(func.count(DataUgelFull.id))
    
    if q:
        query_cleaned = f"%{q.strip()}%"
        stmt = stmt.filter(
            or_(
                DataUgelFull.dni.like(query_cleaned),
                DataUgelFull.nombres.like(query_cleaned),
                DataUgelFull.paterno.like(query_cleaned),
                DataUgelFull.materno.like(query_cleaned),
                DataUgelFull.ii_ee.like(query_cleaned)
            )
        )
        
    if tipser:
        stmt = stmt.filter(DataUgelFull.tipser == tipser)
        
    result = await db.execute(stmt)
    total = result.scalar() or 0
    return {"total": total}

@router.get("/stats")
async def get_data_ugel_stats(db: AsyncSession = Depends(get_db)):
    """
    Retorna estadísticas consolidadas para las tarjetas KPI de la UGEL.
    """
    # Total
    total_result = await db.execute(select(func.count(DataUgelFull.id)))
    total = total_result.scalar() or 0
    
    # Nombrados count
    nom_result = await db.execute(
        select(func.count(DataUgelFull.id)).filter(DataUgelFull.tipser.like("%NOMBRADO%"))
    )
    nombrados = nom_result.scalar() or 0
    
    # Contratados count
    cont_result = await db.execute(
        select(func.count(DataUgelFull.id)).filter(DataUgelFull.tipser.like("%CONTRATADO%"))
    )
    contratados = cont_result.scalar() or 0
    
    # Average Liquidez
    liq_result = await db.execute(select(func.avg(DataUgelFull.liquidez)))
    avg_liquidez = float(liq_result.scalar() or 0.0)
    
    # Convenios count
    conv_result = await db.execute(select(func.count(func.distinct(DataUgelFull.convenio))))
    convenios_count = conv_result.scalar() or 0
    
    return {
        "total": total,
        "nombrados": nombrados,
        "contratados": contratados,
        "avg_liquidez": round(avg_liquidez, 2),
        "convenios_count": convenios_count
    }

@router.get("/{record_id}", response_model=DataUgelResponse)
async def get_data_ugel_record(record_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(DataUgelFull).filter(DataUgelFull.id == record_id))
    record = result.scalars().first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Registro de plaza no encontrado."
        )
    return record

@router.put("/{record_id}", response_model=DataUgelResponse)
async def update_data_ugel_record(
    record_id: int, payload: DataUgelUpdate, db: AsyncSession = Depends(get_db)
):
    result = await db.execute(select(DataUgelFull).filter(DataUgelFull.id == record_id))
    record = result.scalars().first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Registro de plaza no encontrado."
        )

    for field, value in payload.dict(exclude_unset=True).items():
        setattr(record, field, value)
        
    await db.commit()
    await db.refresh(record)
    return record

@router.delete("", status_code=status.HTTP_200_OK)
async def clear_data_ugel(db: AsyncSession = Depends(get_db)):
    """
    Vacía la tabla de UGEL por completo.
    """
    await db.execute(text("DELETE FROM data_ugel_full"))
    await db.commit()
    
    # Notify React NOC
    await manager.broadcast({
        "event": "log_event",
        "data": {
            "message": "Se vació la base de plazas de UGEL por completo.",
            "type": "warning"
        }
    })
    
    return {"status": "ok", "message": "Base de datos UGEL vaciada correctamente."}


@router.post("/dedup-codmod", status_code=status.HTTP_200_OK)
async def dedup_codmod(db: AsyncSession = Depends(get_db)):
    """
    Elimina registros duplicados en data_ugel_full por codmod.
    Por cada codmod que aparezca más de una vez, conserva únicamente
    el registro con el id más alto (el más reciente) y borra los demás.
    También elimina duplicados donde codmod es NULL o vacío por DNI.
    """
    logger.info("NOC: Iniciando deduplicación de codmod en data_ugel_full...")

    # --- 1. Dedup por codmod no vacío ---
    # Obtener todos los codmod duplicados (que aparecen en más de un registro)
    dup_codmod_result = await db.execute(
        text("""
            SELECT codmod, COUNT(*) as cnt
            FROM data_ugel_full
            WHERE codmod IS NOT NULL AND codmod != ''
            GROUP BY codmod
            HAVING cnt > 1
        """)
    )
    dup_codmods = dup_codmod_result.fetchall()

    deleted_codmod = 0
    for row in dup_codmods:
        codmod_val = row[0]
        # Obtener todos los ids con este codmod, ordenados del más reciente al más antiguo
        ids_result = await db.execute(
            text("SELECT id FROM data_ugel_full WHERE codmod = :codmod ORDER BY id DESC"),
            {"codmod": codmod_val}
        )
        ids = [r[0] for r in ids_result.fetchall()]
        ids_to_delete = ids[1:]  # Eliminar todos menos el más reciente (ids[0])
        if ids_to_delete:
            await db.execute(
                text("DELETE FROM data_ugel_full WHERE id IN :ids"),
                {"ids": tuple(ids_to_delete)}
            )
            deleted_codmod += len(ids_to_delete)
            logger.info(f"codmod={codmod_val}: eliminados {len(ids_to_delete)} duplicados (conservado id={ids[0]})")

    # --- 2. Dedup por DNI (para registros sin codmod) ---
    dup_dni_result = await db.execute(
        text("""
            SELECT dni, COUNT(*) as cnt
            FROM data_ugel_full
            WHERE codmod IS NULL OR codmod = ''
            GROUP BY dni
            HAVING cnt > 1
        """)
    )
    dup_dnis = dup_dni_result.fetchall()

    deleted_dni = 0
    for row in dup_dnis:
        dni_val = row[0]
        ids_result = await db.execute(
            text("""
                SELECT id FROM data_ugel_full
                WHERE dni = :dni AND (codmod IS NULL OR codmod = '')
                ORDER BY id DESC
            """),
            {"dni": dni_val}
        )
        ids = [r[0] for r in ids_result.fetchall()]
        ids_to_delete = ids[1:]
        if ids_to_delete:
            await db.execute(
                text("DELETE FROM data_ugel_full WHERE id IN :ids"),
                {"ids": tuple(ids_to_delete)}
            )
            deleted_dni += len(ids_to_delete)
            logger.info(f"DNI={dni_val} (sin codmod): eliminados {len(ids_to_delete)} duplicados")

    await db.commit()

    total_deleted = deleted_codmod + deleted_dni
    msg = (
        f"Deduplicación completada. "
        f"Eliminados {deleted_codmod} duplicados por codmod y {deleted_dni} por DNI (sin codmod). "
        f"Total removidos: {total_deleted}."
    )
    logger.info(f"NOC: {msg}")

    await manager.broadcast({
        "event": "log_event",
        "data": {
            "message": msg,
            "type": "success" if total_deleted > 0 else "info"
        }
    })

    return {
        "success": True,
        "deleted_by_codmod": deleted_codmod,
        "deleted_by_dni": deleted_dni,
        "total_deleted": total_deleted,
        "message": msg
    }
