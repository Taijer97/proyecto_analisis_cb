from sqlalchemy import Column, Integer, String, Float, Boolean, DateTime, Date, Text, ForeignKey, UniqueConstraint
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base

class Role(Base):
    __tablename__ = 'roles'
    
    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(50), unique=True, nullable=False, index=True) # admin, supervisor, asesor
    descripcion = Column(String(255), nullable=True)
    
    usuarios = relationship("Usuario", back_populates="role")


class Sede(Base):
    __tablename__ = 'sedes'
    
    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(100), unique=True, nullable=False) # ej: "Pucallpa", "Atalaya"
    etiqueta = Column(String(50), unique=True, nullable=False) # ej: "UGELAT", "UGELPC"
    created_at = Column(DateTime(timezone=True), server_default=func.now())


class Usuario(Base):
    __tablename__ = 'usuarios'
    
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, nullable=False, index=True)
    dni = Column(String(20), unique=True, nullable=False, index=True)
    nombre_completo = Column(String(100), nullable=False)
    hashed_password = Column(String(255), nullable=False)
    role_id = Column(Integer, ForeignKey('roles.id'), nullable=False)
    sede_id = Column(Integer, ForeignKey('sedes.id'), nullable=True)
    activo = Column(Boolean, default=True)
    dispositivo = Column(String(150), nullable=True)
    dispositivo_id = Column(String(255), nullable=True)
    latitud_registro = Column(Float, nullable=True)
    longitud_registro = Column(Float, nullable=True)
    
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now(), server_default=func.now())
    version = Column(Integer, default=1)

    role = relationship("Role", back_populates="usuarios", lazy="selectin")
    sede = relationship("Sede", lazy="selectin")
    visitas = relationship("Visita", back_populates="asesor")
    pagos = relationship("Pago", back_populates="asesor")
    gps_logs = relationship("GpsLog", back_populates="asesor")


class Cliente(Base):
    __tablename__ = 'clientes'
    
    id = Column(Integer, primary_key=True, index=True)
    dni = Column(String(20), unique=True, nullable=False, index=True)
    nombres = Column(String(100), nullable=False)
    apellidos = Column(String(100), nullable=False)
    email = Column(String(100), nullable=True)
    version = Column(Integer, default=1)
    
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now(), server_default=func.now())

    telefonos = relationship("Telefono", back_populates="cliente", cascade="all, delete-orphan", lazy="selectin")
    direcciones = relationship("Direccion", back_populates="cliente", cascade="all, delete-orphan", lazy="selectin")
    creditos = relationship("Credito", back_populates="cliente")
    visitas = relationship("Visita", back_populates="cliente")


class Telefono(Base):
    __tablename__ = 'telefonos'
    
    id = Column(Integer, primary_key=True, index=True)
    cliente_id = Column(Integer, ForeignKey('clientes.id'), nullable=False)
    numero = Column(String(20), nullable=False)
    tipo = Column(String(20), default="Celular") # Celular, Fijo, Trabajo
    
    cliente = relationship("Cliente", back_populates="telefonos")


class Direccion(Base):
    __tablename__ = 'direcciones'
    
    id = Column(Integer, primary_key=True, index=True)
    cliente_id = Column(Integer, ForeignKey('clientes.id'), nullable=False)
    calle = Column(String(255), nullable=False)
    distrito = Column(String(100), nullable=False)
    provincia = Column(String(100), nullable=False)
    departamento = Column(String(100), nullable=False)
    referencia = Column(String(255), nullable=True)
    latitud = Column(Float, nullable=True)
    longitud = Column(Float, nullable=True)
    
    cliente = relationship("Cliente", back_populates="direcciones")


class Producto(Base):
    __tablename__ = 'productos'
    
    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(100), nullable=False)
    tasa_interes = Column(Float, nullable=False)
    plazo_meses = Column(Integer, nullable=False)
    descripcion = Column(Text, nullable=True)


class Credito(Base):
    __tablename__ = 'creditos'
    
    id = Column(Integer, primary_key=True, index=True)
    cliente_id = Column(Integer, ForeignKey('clientes.id'), nullable=False)
    producto_id = Column(Integer, ForeignKey('productos.id'), nullable=False)
    numero_contrato = Column(String(50), unique=True, nullable=False, index=True)
    monto_prestado = Column(Float, nullable=False)
    saldo_pendiente = Column(Float, nullable=False)
    estado = Column(String(30), default="Vigente") # Vigente, Cancelado, En Mora, Vencido
    tasa_interes = Column(Float, nullable=False)
    cuotas_totales = Column(Integer, nullable=False)
    cuotas_pagadas = Column(Integer, default=0)
    convenio = Column(String(50), nullable=True)
    version = Column(Integer, default=1)
    
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now(), server_default=func.now())

    cliente = relationship("Cliente", back_populates="creditos")
    producto = relationship("Producto")
    cronograma = relationship("CronogramaPago", back_populates="credito", cascade="all, delete-orphan")
    pagos = relationship("Pago", back_populates="credito")
    contrato = relationship("Contrato", back_populates="credito", uselist=False)
    garantes = relationship("Garante", back_populates="credito", cascade="all, delete-orphan")


class CronogramaPago(Base):
    __tablename__ = 'cronograma_pagos'
    
    id = Column(Integer, primary_key=True, index=True)
    credito_id = Column(Integer, ForeignKey('creditos.id'), nullable=False)
    numero_cuota = Column(Integer, nullable=False)
    fecha_vencimiento = Column(Date, nullable=False)
    monto_cuota = Column(Float, nullable=False)
    monto_pagado = Column(Float, default=0.0)
    estado = Column(String(30), default="Pendiente") # Pendiente, Pagado, Parcial
    
    credito = relationship("Credito", back_populates="cronograma")


class Pago(Base):
    __tablename__ = 'pagos'
    
    id = Column(Integer, primary_key=True, index=True)
    credito_id = Column(Integer, ForeignKey('creditos.id'), nullable=False)
    asesor_id = Column(Integer, ForeignKey('usuarios.id'), nullable=False)
    monto = Column(Float, nullable=False)
    fecha_pago = Column(DateTime(timezone=True), server_default=func.now())
    latitud = Column(Float, nullable=True)
    longitud = Column(Float, nullable=True)
    comprobante_numero = Column(String(50), nullable=True)
    firma_path = Column(String(255), nullable=True)
    version = Column(Integer, default=1)
    
    credito = relationship("Credito", back_populates="pagos")
    asesor = relationship("Usuario", back_populates="pagos")
    imagenes = relationship("Imagen", back_populates="pago")


class Contrato(Base):
    __tablename__ = 'contratos'
    
    id = Column(Integer, primary_key=True, index=True)
    credito_id = Column(Integer, ForeignKey('creditos.id'), nullable=False)
    fecha_firma = Column(Date, nullable=False)
    pdf_path = Column(String(255), nullable=True)
    
    credito = relationship("Credito", back_populates="contrato")


class Garante(Base):
    __tablename__ = 'garantes'
    
    id = Column(Integer, primary_key=True, index=True)
    credito_id = Column(Integer, ForeignKey('creditos.id'), nullable=False)
    nombre = Column(String(150), nullable=False)
    dni = Column(String(20), nullable=False)
    telefono = Column(String(20), nullable=True)
    relacion = Column(String(50), nullable=True) # Conyuge, Familiar, Socio
    
    credito = relationship("Credito", back_populates="garantes")


class Documento(Base):
    __tablename__ = 'documentos'
    
    id = Column(Integer, primary_key=True, index=True)
    cliente_id = Column(Integer, ForeignKey('clientes.id'), nullable=True)
    credito_id = Column(Integer, ForeignKey('creditos.id'), nullable=True)
    nombre = Column(String(100), nullable=False) # DNI escaneado, Recibo luz
    tipo = Column(String(50), nullable=False) # PDF, PNG
    file_path = Column(String(255), nullable=False)


class Imagen(Base):
    __tablename__ = 'imagenes'
    
    id = Column(Integer, primary_key=True, index=True)
    pago_id = Column(Integer, ForeignKey('pagos.id'), nullable=True)
    visita_id = Column(Integer, ForeignKey('visitas.id'), nullable=True)
    file_path = Column(String(255), nullable=False)
    
    pago = relationship("Pago", back_populates="imagenes")
    visita = relationship("Visita", back_populates="imagenes")


class Visita(Base):
    __tablename__ = 'visitas'
    
    id = Column(Integer, primary_key=True, index=True)
    cliente_id = Column(Integer, ForeignKey('clientes.id'), nullable=False)
    asesor_id = Column(Integer, ForeignKey('usuarios.id'), nullable=False)
    fecha_visita = Column(DateTime(timezone=True), server_default=func.now())
    comentario = Column(Text, nullable=True)
    latitud = Column(Float, nullable=True)
    longitud = Column(Float, nullable=True)
    audio_path = Column(String(255), nullable=True)
    firma_path = Column(String(255), nullable=True)
    
    cliente = relationship("Cliente", back_populates="visitas")
    asesor = relationship("Usuario", back_populates="visitas")
    cobranzas = relationship("Cobranza", back_populates="visita", cascade="all, delete-orphan")
    imagenes = relationship("Imagen", back_populates="visita")


class Cobranza(Base):
    __tablename__ = 'cobranzas'
    
    id = Column(Integer, primary_key=True, index=True)
    visita_id = Column(Integer, ForeignKey('visitas.id'), nullable=False)
    tipo_cobranza = Column(String(50), nullable=False) # Promesa de pago, Reprogramacion, No encontrado
    promesa_fecha = Column(Date, nullable=True)
    promesa_monto = Column(Float, nullable=True)
    observacion = Column(Text, nullable=True)
    
    visita = relationship("Visita", back_populates="cobranzas")


class GpsLog(Base):
    __tablename__ = 'gps'
    
    id = Column(Integer, primary_key=True, index=True)
    asesor_id = Column(Integer, ForeignKey('usuarios.id'), nullable=False)
    latitud = Column(Float, nullable=False)
    longitud = Column(Float, nullable=False)
    bateria = Column(Integer, nullable=True)
    timestamp = Column(DateTime(timezone=True), server_default=func.now())
    
    asesor = relationship("Usuario", back_populates="gps_logs")


class SyncQueue(Base):
    __tablename__ = 'sync_queue'
    
    id = Column(Integer, primary_key=True, index=True)
    tabla = Column(String(50), nullable=False) # pagos, visitas, cobranzas, etc.
    accion = Column(String(20), nullable=False) # INSERT, UPDATE, DELETE
    json_data = Column(Text, nullable=False) # JSON serializado del registro
    estado = Column(String(20), default="Pendiente") # Pendiente, Enviado, Error
    intentos = Column(Integer, default=0)
    error_mensaje = Column(Text, nullable=True)
    fecha_registro = Column(DateTime(timezone=True), server_default=func.now())
    fecha_procesado = Column(DateTime(timezone=True), nullable=True)


class SystemLog(Base):
    __tablename__ = 'logs'
    
    id = Column(Integer, primary_key=True, index=True)
    timestamp = Column(DateTime(timezone=True), server_default=func.now())
    nivel = Column(String(20), default="INFO") # INFO, WARNING, ERROR, SUCCESS
    mensaje = Column(Text, nullable=False)
    origen = Column(String(50), nullable=True) # API, Sync, Socket


class Notificacion(Base):
    __tablename__ = 'notificaciones'
    
    id = Column(Integer, primary_key=True, index=True)
    titulo = Column(String(100), nullable=False)
    mensaje = Column(Text, nullable=False)
    region = Column(String(100), nullable=True) # Atalaya, Satipo, or NULL for all
    fecha_envio = Column(DateTime(timezone=True), server_default=func.now())
    leido = Column(Boolean, default=False)


class DataUgelFull(Base):
    __tablename__ = 'data_ugel_full'
    
    id = Column(Integer, primary_key=True, index=True)
    ii_ee = Column(String(255), nullable=True)
    codmod = Column(String(50), nullable=True)
    cargo = Column(String(50), nullable=True)
    paterno = Column(String(100), nullable=True)
    materno = Column(String(100), nullable=True)
    nombres = Column(String(150), nullable=True)
    dni = Column(String(20), index=True, nullable=False)
    bruto = Column(Float, nullable=True)
    dscto = Column(Float, nullable=True)
    liquidez = Column(Float, nullable=True)
    saldo_disponible = Column(Float, nullable=True)
    convenio = Column(String(100), nullable=True)
    nivel_magisterial = Column(String(100), nullable=True)
    horas = Column(Integer, nullable=True)
    tipser = Column(String(100), nullable=True)
    fecha_inicio = Column(Date, nullable=True)
    fecha_termino = Column(Date, nullable=True)
    ley_permanente = Column(Text, nullable=True)
    nacimiento = Column(Date, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), default=func.now(), nullable=True)

    __table_args__ = (
        UniqueConstraint('codmod', name='uq_data_ugel_full_codmod'),
    )


class Comunicado(Base):
    __tablename__ = 'comunicados'
    
    id = Column(Integer, primary_key=True, index=True)
    titulo = Column(String(100), nullable=False)
    mensaje = Column(Text, nullable=False)
    activo = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())


class ComunicadoLectura(Base):
    __tablename__ = 'comunicado_lecturas'
    
    id = Column(Integer, primary_key=True, index=True)
    comunicado_id = Column(Integer, ForeignKey('comunicados.id', ondelete='CASCADE'), nullable=False)
    usuario_id = Column(Integer, ForeignKey('usuarios.id', ondelete='CASCADE'), nullable=False)
    fecha_lectura = Column(DateTime(timezone=True), server_default=func.now())


class AppVersion(Base):
    __tablename__ = 'app_versions'
    
    id = Column(Integer, primary_key=True, index=True)
    version_code = Column(Integer, unique=True, nullable=False)
    version_name = Column(String(50), nullable=False)
    description = Column(Text, nullable=True)
    apk_filename = Column(String(255), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    activo = Column(Boolean, default=True)
