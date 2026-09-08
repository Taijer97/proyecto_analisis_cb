class ContractProduct {
  final String n;
  final String descripcion;
  final int cantidad;
  final double precioUnitario;
  final double importe;

  ContractProduct({
    required this.n,
    required this.descripcion,
    required this.cantidad,
    required this.precioUnitario,
    required this.importe,
  });

  factory ContractProduct.fromJson(Map<String, dynamic> json) {
    return ContractProduct(
      n: json['n']?.toString() ?? '1',
      descripcion: json['descripcion']?.toString() ?? '',
      cantidad: _toInt(json['cantidad']),
      precioUnitario: _toDouble(json['precio_unitario']),
      importe: _toDouble(json['importe']),
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  static int _toInt(dynamic val) {
    if (val == null) return 1;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 1;
  }
}

class ContractMovement {
  final String n;
  final String fecha;
  final String movimiento;
  final double monto;

  ContractMovement({
    required this.n,
    required this.fecha,
    required this.movimiento,
    required this.monto,
  });

  factory ContractMovement.fromJson(Map<String, dynamic> json) {
    return ContractMovement(
      n: json['n']?.toString() ?? '=',
      fecha: json['fecha']?.toString() ?? '',
      movimiento: json['movimiento']?.toString() ?? '',
      monto: _toDouble(json['monto']),
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }
}

class ContractSummary {
  final double montoInicial;
  final double cuotaInicial;
  final double pagosAcumulados;
  final double descuentosAcumulados;
  final int pagosRegistrados;
  final int cuotasVencidas;
  final String tiempoIncumplimiento;
  final double porPagar;
  final int cuotasPendientes;

  ContractSummary({
    required this.montoInicial,
    required this.cuotaInicial,
    required this.pagosAcumulados,
    required this.descuentosAcumulados,
    required this.pagosRegistrados,
    required this.cuotasVencidas,
    required this.tiempoIncumplimiento,
    required this.porPagar,
    required this.cuotasPendientes,
  });

  factory ContractSummary.fromJson(Map<String, dynamic> json) {
    return ContractSummary(
      montoInicial: _toDouble(json['monto_inicial']),
      cuotaInicial: _toDouble(json['cuota_inicial']),
      pagosAcumulados: _toDouble(json['pagos_acumulados']),
      descuentosAcumulados: _toDouble(json['descuentos_acumulados']),
      pagosRegistrados: _toInt(json['pagos_registrados']),
      cuotasVencidas: _toInt(json['cuotas_vencidas']),
      tiempoIncumplimiento: json['tiempo_incumplimiento']?.toString() ?? '-',
      porPagar: _toDouble(json['por_pagar']),
      cuotasPendientes: _toInt(json['cuotas_pendientes']),
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }
}

class ContractDetail {
  final String idCredito;
  final String? idCreditoAnterior;
  final String nombreCliente;
  final String centroTrabajo;
  final String dni;
  final String condicionLaboral;
  final String codModular;
  final String codCargo;
  final String domicilio;
  final String telefono;
  final String celular;
  final String email;

  final String fechaContrato;
  final double montoTotal;
  final String convenio;
  final double cuotaInicial;
  final String modoPago;
  final int numCuotas;
  final double cuotaMensual;
  final String frecuenciaPago;

  final List<ContractProduct> productos;
  final double totalProductos;
  final List<ContractMovement> movimientos;
  final ContractSummary? resumen;

  ContractDetail({
    required this.idCredito,
    this.idCreditoAnterior,
    required this.nombreCliente,
    required this.centroTrabajo,
    required this.dni,
    required this.condicionLaboral,
    required this.codModular,
    required this.codCargo,
    required this.domicilio,
    required this.telefono,
    required this.celular,
    required this.email,
    required this.fechaContrato,
    required this.montoTotal,
    required this.convenio,
    required this.cuotaInicial,
    required this.modoPago,
    required this.numCuotas,
    required this.cuotaMensual,
    required this.frecuenciaPago,
    required this.productos,
    required this.totalProductos,
    required this.movimientos,
    this.resumen,
  });

  factory ContractDetail.fromJson(Map<String, dynamic> json) {
    final cli = json['cliente'] as Map<String, dynamic>? ?? {};
    final con = json['contrato'] as Map<String, dynamic>? ?? {};
    final proList = (json['productos'] as List? ?? [])
        .map((p) => ContractProduct.fromJson(p))
        .toList();
    final movList = (json['movimientos'] as List? ?? [])
        .map((m) => ContractMovement.fromJson(m))
        .toList();
    final resMap = json['resumen'] as Map<String, dynamic>?;

    return ContractDetail(
      idCredito: json['id_credito']?.toString() ?? '',
      idCreditoAnterior: json['id_credito_anterior']?.toString(),
      nombreCliente: cli['nombre']?.toString() ?? '',
      centroTrabajo: cli['centro_trabajo']?.toString() ?? '',
      dni: cli['dni']?.toString() ?? '',
      condicionLaboral: cli['condicion_laboral']?.toString() ?? '',
      codModular: cli['cod_modular']?.toString() ?? '',
      codCargo: cli['cod_cargo']?.toString() ?? '',
      domicilio: cli['domicilio']?.toString() ?? '',
      telefono: cli['telefono']?.toString() ?? '',
      celular: cli['celular']?.toString() ?? '',
      email: cli['email']?.toString() ?? '',
      fechaContrato: con['fecha_contrato']?.toString() ?? '',
      montoTotal: _toDouble(con['monto_total']),
      convenio: con['convenio']?.toString() ?? '',
      cuotaInicial: _toDouble(con['cuota_inicial']),
      modoPago: con['modo_pago']?.toString() ?? '',
      numCuotas: _toInt(con['num_cuotas']),
      cuotaMensual: _toDouble(con['cuota_mensual']),
      frecuenciaPago: con['frecuencia_pago']?.toString() ?? '',
      productos: proList,
      totalProductos: _toDouble(json['total_productos']),
      movimientos: movList,
      resumen: resMap != null ? ContractSummary.fromJson(resMap) : null,
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }
}
