import csv
import io
import logging
from typing import List, Optional
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File
from sqlalchemy import text, select, func, or_
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import DataUgelFull
from app.schemas import DataUgelResponse, DataUgelUpdate
from app.services.websocket import manager

logger = logging.getLogger("app.routers.data_ugel")
router = APIRouter(prefix="/data-ugel", tags=["Base de Datos UGEL"])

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
    if not val or val.strip() == '':
        return None
    for fmt in ('%d/%m/%Y', '%Y-%m-%d', '%d-%m-%Y'):
        try:
            return datetime.strptime(val.strip(), fmt).date()
        except ValueError:
            continue
    logger.warning(f"No se pudo parsear la fecha: '{val}'")
    return None

def clean_header(h: str) -> str:
    if not h:
        return ""
    return h.replace('\ufeff', '').replace('.', '').replace('_', '').replace(' ', '').strip().upper()

@router.post("/validate")
async def validate_csv_ugel(file: UploadFile = File(...)):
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
        
        for idx_row, row in enumerate(reader, start=1):
            if not row or len(row) == 0:
                continue
            total_rows += 1
            
            dni_val = row[dni_index].strip() if dni_index < len(row) else ""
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
        
        return {
            "success": True,
            "filename": file.filename,
            "total_rows": total_rows,
            "valid_rows": valid_rows,
            "invalid_rows": invalid_rows,
            "columns": columns_report,
            "missing_optional": missing_optionals,
            "preview": preview_data,
            "warnings": format_warnings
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

@router.post("/upload")
async def upload_csv_ugel(file: UploadFile = File(...), db: AsyncSession = Depends(get_db)):
    """
    Sube un archivo CSV delimitado por punto y coma (;) para cargar plazas de UGEL.
    Se limpia la base de datos previa y se inserta en lote.
    """
    logger.info(f"NOC: Iniciando carga de archivo de plazas UGEL: {file.filename}")
    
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
            
        # Fetch existing records matching these DNI values
        existing_records_map = {}
        if dnis_in_csv:
            stmt = select(DataUgelFull).filter(DataUgelFull.dni.in_(list(dnis_in_csv)))
            result = await db.execute(stmt)
            for rec in result.scalars().all():
                existing_records_map[rec.dni] = rec
                
        records_to_insert = []
        records_to_update = []
        
        for dni_val, row in csv_rows:
            # Helper to retrieve cell values
            def get_cell(field):
                idx = indices[field]
                if idx is not None and idx < len(row):
                    return row[idx].strip()
                return None

            bruto_val = parse_float(get_cell("bruto"))
            dscto_val = parse_float(get_cell("dscto"))
            liquidez_val = parse_float(get_cell("liquidez"))
            saldo_val = parse_float(get_cell("saldo_disponible"))
            
            horas_str = get_cell("horas")
            horas_val = None
            if horas_str:
                try:
                    horas_val = int(parse_float(horas_str) or 0)
                except ValueError:
                    pass
            
            # Check if DNI already exists in local DB
            if dni_val in existing_records_map:
                rec = existing_records_map[dni_val]
                # Update existing record fields ONLY if column is present in CSV and value is not empty
                if indices["ii_ee"] is not None:
                    val = get_cell("ii_ee")
                    if val is not None and val != "":
                        rec.ii_ee = val
                if indices["codmod"] is not None:
                    val = get_cell("codmod")
                    if val is not None and val != "":
                        rec.codmod = val
                if indices["cargo"] is not None:
                    val = get_cell("cargo")
                    if val is not None and val != "":
                        rec.cargo = val
                if indices["paterno"] is not None:
                    val = get_cell("paterno")
                    if val is not None and val != "":
                        rec.paterno = val
                if indices["materno"] is not None:
                    val = get_cell("materno")
                    if val is not None and val != "":
                        rec.materno = val
                if indices["nombres"] is not None:
                    val = get_cell("nombres")
                    if val is not None and val != "":
                        rec.nombres = val
                if indices["bruto"] is not None and bruto_val is not None:
                    rec.bruto = bruto_val
                if indices["dscto"] is not None and dscto_val is not None:
                    rec.dscto = dscto_val
                if indices["liquidez"] is not None and liquidez_val is not None:
                    rec.liquidez = liquidez_val
                if indices["saldo_disponible"] is not None and saldo_val is not None:
                    rec.saldo_disponible = saldo_val
                if indices["convenio"] is not None:
                    val = get_cell("convenio")
                    if val is not None and val != "":
                        rec.convenio = val
                if indices["nivel_magisterial"] is not None:
                    val = get_cell("nivel_magisterial")
                    if val is not None and val != "":
                        rec.nivel_magisterial = val
                if indices["horas"] is not None and horas_val is not None:
                    rec.horas = horas_val
                if indices["tipser"] is not None:
                    val = get_cell("tipser")
                    if val is not None and val != "":
                        rec.tipser = val
                if indices["fecha_inicio"] is not None:
                    val = parse_date(get_cell("fecha_inicio"))
                    if val is not None:
                        rec.fecha_inicio = val
                if indices["fecha_termino"] is not None:
                    val = parse_date(get_cell("fecha_termino"))
                    if val is not None:
                        rec.fecha_termino = val
                if indices["ley_permanente"] is not None:
                    val = get_cell("ley_permanente")
                    if val is not None and val != "":
                        rec.ley_permanente = val
                if indices["nacimiento"] is not None:
                    val = parse_date(get_cell("nacimiento"))
                    if val is not None:
                        rec.nacimiento = val
                records_to_update.append(rec)
            else:
                new_record = DataUgelFull(
                    ii_ee=get_cell("ii_ee"),
                    codmod=get_cell("codmod"),
                    cargo=get_cell("cargo"),
                    paterno=get_cell("paterno"),
                    materno=get_cell("materno"),
                    nombres=get_cell("nombres"),
                    dni=dni_val,
                    bruto=bruto_val,
                    dscto=dscto_val,
                    liquidez=liquidez_val,
                    saldo_disponible=saldo_val,
                    convenio=get_cell("convenio"),
                    nivel_magisterial=get_cell("nivel_magisterial"),
                    horas=horas_val,
                    tipser=get_cell("tipser"),
                    fecha_inicio=parse_date(get_cell("fecha_inicio")),
                    fecha_termino=parse_date(get_cell("fecha_termino")),
                    ley_permanente=get_cell("ley_permanente"),
                    nacimiento=parse_date(get_cell("nacimiento"))
                )
                records_to_insert.append(new_record)
                
        all_operations = records_to_insert + records_to_update
        total_to_save = len(all_operations)
        chunk_size = 500
        
        if all_operations:
            try:
                for i in range(0, total_to_save, chunk_size):
                    chunk = all_operations[i : i + chunk_size]
                    db.add_all(chunk)
                    await db.commit()
                    
                    # Broadcast progress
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
            
        logger.info(f"NOC: Sincronización de plazas completada. Total procesadas: {total_to_save} (Nuevas: {len(records_to_insert)}, Actualizadas: {len(records_to_update)})")
        
        # Notify React NOC dashboard in real-time
        await manager.broadcast({
            "event": "log_event",
            "data": {
                "message": f"Se actualizó la base de plazas de UGEL. Total procesados: {total_to_save} (Nuevas: {len(records_to_insert)}, Actualizadas: {len(records_to_update)})",
                "type": "success"
            }
        })
        
        return {
            "success": True,
            "message": f"Se procesaron {total_to_save} registros (Nuevos: {len(records_to_insert)}, Actualizados: {len(records_to_update)}).",
            "total_importados": total_to_save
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
        
    stmt = stmt.order_by(DataUgelFull.paterno.asc())
    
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
