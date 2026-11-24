from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime, date

# Auth Schemas
class LoginRequest(BaseModel):
    username: str
    password: str
    dispositivo: Optional[str] = None
    dispositivo_id: Optional[str] = None

class TokenResponse(BaseModel):
    access_token: str
    token_type: str
    username: str
    role: str
    sede: Optional[str] = None
    sede_id: Optional[int] = None
    user_id: Optional[int] = None
    nombre_completo: Optional[str] = None

class VerifyDniRequest(BaseModel):
    dni: str

class ClientRegisterRequest(BaseModel):
    dni: str
    celular: str
    pin: str
    dispositivo: Optional[str] = None
    dispositivo_id: Optional[str] = None

class UnbindDeviceResponse(BaseModel):
    message: str
    user_id: int
    dni: str


# User/Role Schemas
class RoleBase(BaseModel):
    nombre: str
    descripcion: Optional[str] = None

class RoleResponse(RoleBase):
    id: int
    class Config:
        from_attributes = True

class SedeBase(BaseModel):
    nombre: str
    etiqueta: str

class SedeCreate(SedeBase):
    pass

class SedeResponse(SedeBase):
    id: int
    created_at: Optional[datetime] = None
    class Config:
        from_attributes = True

class UsuarioBase(BaseModel):
    username: str
    dni: str
    nombre_completo: str
    role_id: Optional[int] = None
    sede_id: Optional[int] = None
    activo: bool = True
    dispositivo: Optional[str] = None
    dispositivo_id: Optional[str] = None
    latitud_registro: Optional[float] = None
    longitud_registro: Optional[float] = None

class UsuarioCreate(UsuarioBase):
    password: str

class UsuarioUpdate(BaseModel):
    """Edición de un usuario desde el panel. Solo se aplican los campos enviados."""
    username: Optional[str] = None
    dni: Optional[str] = None
    nombre_completo: Optional[str] = None
    role_id: Optional[int] = None
    sede_id: Optional[int] = None
    activo: Optional[bool] = None
    password: Optional[str] = None  # si viene, restablece la contraseña

class PasswordChangeRequest(BaseModel):
    password_actual: str
    password_nueva: str

class UsuarioResponse(UsuarioBase):
    id: int
    created_at: Optional[datetime] = None
    role: Optional[RoleResponse] = None
    sede: Optional[SedeResponse] = None
    class Config:
        from_attributes = True


# Customer & Phone/Address Schemas
class TelefonoBase(BaseModel):
    numero: str
    tipo: str = "Celular"

class TelefonoResponse(TelefonoBase):
    id: int
    class Config:
        from_attributes = True

class DireccionBase(BaseModel):
    calle: str
    distrito: str
    provincia: str
    departamento: str
    referencia: Optional[str] = None
    latitud: Optional[float] = None
    longitud: Optional[float] = None

class DireccionResponse(DireccionBase):
    id: int
    class Config:
        from_attributes = True

class ClienteBase(BaseModel):
    dni: str
    nombres: str
    apellidos: str
    email: Optional[str] = None

class ClienteResponse(ClienteBase):
    id: int
    telefonos: List[TelefonoResponse] = []
    direcciones: List[DireccionResponse] = []
    class Config:
        from_attributes = True


# Credit Schemas
class CronogramaPagoBase(BaseModel):
    numero_cuota: int
    fecha_vencimiento: date
    monto_cuota: float
    monto_pagado: float = 0.0
    estado: str = "Pendiente"

class CronogramaPagoResponse(CronogramaPagoBase):
    id: int
    class Config:
        from_attributes = True

class CreditoBase(BaseModel):
    numero_contrato: str
    monto_prestado: float
    saldo_pendiente: float
    estado: str = "Vigente"
    tasa_interes: float
    cuotas_totales: int
    cuotas_pagadas: int = 0

class CreditoResponse(CreditoBase):
    id: int
    cliente: ClienteResponse
    cronograma: List[CronogramaPagoResponse] = []
    class Config:
        from_attributes = True


# Sync Engine Schemas
class SyncItemUpload(BaseModel):
    tabla: str
    accion: str
    json_data: str # JSON serializado del registro local
    fecha_registro: datetime

class SyncUploadRequest(BaseModel):
    dispositivo: str
    elementos: List[SyncItemUpload]


# NOC & Log System Schemas
class DevOpsStatusSchema(BaseModel):
    backend: bool
    mysql: bool
    redis: bool
    websocket: bool
    sync: bool

class SystemLogBase(BaseModel):
    nivel: str = "INFO"
    mensaje: str
    origen: str = "API"

class SystemLogResponse(SystemLogBase):
    id: int
    timestamp: datetime
    class Config:
        from_attributes = True


# DataUgel Schemas
class DataUgelBase(BaseModel):
    ii_ee: Optional[str] = None
    codmod: Optional[str] = None
    cargo: Optional[str] = None
    paterno: Optional[str] = None
    materno: Optional[str] = None
    nombres: Optional[str] = None
    dni: str
    bruto: Optional[float] = None
    dscto: Optional[float] = None
    liquidez: Optional[float] = None
    saldo_disponible: Optional[float] = None
    convenio: Optional[str] = None
    nivel_magisterial: Optional[str] = None
    horas: Optional[int] = None
    tipser: Optional[str] = None
    fecha_inicio: Optional[date] = None
    fecha_termino: Optional[date] = None
    ley_permanente: Optional[str] = None
    nacimiento: Optional[date] = None

class DataUgelUpdate(DataUgelBase):
    pass

class DataUgelResponse(DataUgelBase):
    id: int
    created_at: Optional[datetime] = None

    class Config:
        from_attributes = True


# Comunicados Schemas
class ComunicadoBase(BaseModel):
    titulo: str
    mensaje: str
    activo: bool = True

class ComunicadoCreate(ComunicadoBase):
    pass

class ComunicadoResponse(ComunicadoBase):
    id: int
    created_at: datetime
    read_count: Optional[int] = 0

    class Config:
        from_attributes = True


# AppVersion Schemas
class AppVersionBase(BaseModel):
    version_code: int
    version_name: str
    description: Optional[str] = None
    activo: bool = True

class AppVersionResponse(AppVersionBase):
    id: int
    apk_filename: str
    created_at: datetime
    apk_url: Optional[str] = None

    class Config:
        from_attributes = True
