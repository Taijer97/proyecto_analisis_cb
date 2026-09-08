class ClientProfile {
  final int id;
  final String dni;
  final String nombres;
  final String apellidos;
  final String? email;
  final String? telefono;
  final String? direccion;

  ClientProfile({
    required this.id,
    required this.dni,
    required this.nombres,
    required this.apellidos,
    this.email,
    this.telefono,
    this.direccion,
  });

  String get nombreCompleto => '$nombres $apellidos';

  factory ClientProfile.fromJson(Map<String, dynamic> json) {
    String? tel;
    if (json['telefonos'] != null && (json['telefonos'] as List).isNotEmpty) {
      tel = json['telefonos'][0]['numero'];
    }
    String? dir;
    if (json['direcciones'] != null && (json['direcciones'] as List).isNotEmpty) {
      final d = json['direcciones'][0];
      dir = '${d['calle']}, ${d['distrito']} - ${d['provincia']}';
    }

    return ClientProfile(
      id: json['id'] ?? 0,
      dni: json['dni'] ?? '',
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      email: json['email'],
      telefono: tel ?? '987 654 321',
      direccion: dir ?? 'Av. Centenario 450, Pucallpa',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'dni': dni,
    'nombres': nombres,
    'apellidos': apellidos,
    'email': email,
    'telefonos': telefono != null ? [{'numero': telefono}] : [],
    'direcciones': direccion != null ? [{'calle': direccion, 'distrito': '', 'provincia': ''}] : [],
  };
}

class PaymentScheduleItem {
  final int id;
  final int numeroCuota;
  final String fechaVencimiento;
  final double montoCuota;
  final double montoPagado;
  final String estado; // Pendiente, Pagado, En Mora

  PaymentScheduleItem({
    required this.id,
    required this.numeroCuota,
    required this.fechaVencimiento,
    required this.montoCuota,
    required this.montoPagado,
    required this.estado,
  });

  bool get esPagado => estado.toUpperCase() == 'COBRADA' || estado.toUpperCase() == 'PAGADO' || (montoPagado >= montoCuota && montoCuota > 0);
  bool get esNoCobrada => estado.toUpperCase() == 'NO_COBRADA' || estado.toUpperCase() == 'NO COBRADO' || estado.toUpperCase() == 'NO COBRADA';
  bool get esFaltante => estado.toUpperCase() == 'FALTANTE' || estado.toUpperCase() == 'PENDIENTE';
  bool get esEnMora => estado.toUpperCase() == 'EN MORA';
  double get saldoCuota => (montoCuota - montoPagado) > 0 ? (montoCuota - montoPagado) : 0.0;

  factory PaymentScheduleItem.fromJson(Map<String, dynamic> json) {
    return PaymentScheduleItem(
      id: json['id'] ?? 0,
      numeroCuota: json['numero_cuota'] ?? 1,
      fechaVencimiento: json['fecha_vencimiento'] ?? '',
      montoCuota: (json['monto_cuota'] as num?)?.toDouble() ?? 0.0,
      montoPagado: (json['monto_pagado'] as num?)?.toDouble() ?? 0.0,
      estado: json['estado'] ?? 'Pendiente',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'numero_cuota': numeroCuota,
    'fecha_vencimiento': fechaVencimiento,
    'monto_cuota': montoCuota,
    'monto_pagado': montoPagado,
    'estado': estado,
  };
}

class CreditAccount {
  final int id;
  final String numeroContrato;
  final double montoPrestado;
  final double saldoPendiente;
  final String estado; // Vigente, Cancelado, En Mora
  final double tasaInteres;
  final int cuotasTotales;
  final int cuotasPagadas;
  final String? convenio;
  final ClientProfile cliente;
  final List<PaymentScheduleItem> cronograma;

  CreditAccount({
    required this.id,
    required this.numeroContrato,
    required this.montoPrestado,
    required this.saldoPendiente,
    required this.estado,
    required this.tasaInteres,
    required this.cuotasTotales,
    required this.cuotasPagadas,
    this.convenio,
    required this.cliente,
    required this.cronograma,
  });

  double get montoPagadoTotal => montoPrestado - saldoPendiente > 0 ? (montoPrestado - saldoPendiente) : (cuotasPagadas * montoCuotaPromedio);
  double get porcentajePagado => montoPrestado > 0 ? ((montoPrestado - saldoPendiente) / montoPrestado).clamp(0.0, 1.0) : 0.0;
  int get cuotasRestantes => (cuotasTotales - cuotasPagadas) > 0 ? (cuotasTotales - cuotasPagadas) : 0;

  double get montoCuotaPromedio {
    if (cronograma.isNotEmpty) {
      return cronograma.first.montoCuota;
    }
    return cuotasTotales > 0 ? (montoPrestado * 1.18 / cuotasTotales) : 0.0;
  }

  PaymentScheduleItem? get proximaCuota {
    try {
      // Retorna la primera cuota estrictamente en estado FALTANTE / PENDIENTE (Verde)
      return cronograma.firstWhere((item) => item.esFaltante || item.estado.toUpperCase() == 'FALTANTE' || item.estado.toUpperCase() == 'PENDIENTE');
    } catch (_) {
      try {
        return cronograma.firstWhere((item) => !item.esPagado && !item.esNoCobrada);
      } catch (_) {
        return null;
      }
    }
  }

  factory CreditAccount.fromJson(Map<String, dynamic> json) {
    final cronoRaw = json['cronograma'] as List? ?? [];
    final cronoList = cronoRaw.map((item) => PaymentScheduleItem.fromJson(item)).toList();

    return CreditAccount(
      id: json['id'] ?? 0,
      numeroContrato: json['numero_contrato'] ?? 'CNT-00000',
      montoPrestado: (json['monto_prestado'] as num?)?.toDouble() ?? 0.0,
      saldoPendiente: (json['saldo_pendiente'] as num?)?.toDouble() ?? 0.0,
      estado: json['estado'] ?? 'Vigente',
      tasaInteres: (json['tasa_interes'] as num?)?.toDouble() ?? 14.5,
      cuotasTotales: json['cuotas_totales'] ?? 12,
      cuotasPagadas: json['cuotas_pagadas'] ?? 0,
      convenio: json['convenio'] ?? 'UGEL Coronel Portillo',
      cliente: ClientProfile.fromJson(json['cliente'] ?? {}),
      cronograma: cronoList,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'numero_contrato': numeroContrato,
    'monto_prestado': montoPrestado,
    'saldo_pendiente': saldoPendiente,
    'estado': estado,
    'tasa_interes': tasaInteres,
    'cuotas_totales': cuotasTotales,
    'cuotas_pagadas': cuotasPagadas,
    'convenio': convenio,
    'cliente': cliente.toJson(),
    'cronograma': cronograma.map((c) => c.toJson()).toList(),
  };

  // Realismo mock para pruebas offline o demostración impecable
  static CreditAccount generateMock({String? dniInput}) {
    final String dni = dniInput ?? '47557002';
    final profile = ClientProfile(
      id: 101,
      dni: dni,
      nombres: 'ALEX ROBERT',
      apellidos: 'VASQUEZ SANCHEZ',
      email: 'alex.vasquez@minedu.gob.pe',
      telefono: '961 824 512',
      direccion: 'Jr. Progreso #412, Pucallpa',
    );

    final cronogramaMock = <PaymentScheduleItem>[
      PaymentScheduleItem(id: 1, numeroCuota: 1, fechaVencimiento: '2026-03-15', montoCuota: 774.40, montoPagado: 774.40, estado: 'Pagado'),
      PaymentScheduleItem(id: 2, numeroCuota: 2, fechaVencimiento: '2026-04-15', montoCuota: 774.40, montoPagado: 774.40, estado: 'Pagado'),
      PaymentScheduleItem(id: 3, numeroCuota: 3, fechaVencimiento: '2026-05-15', montoCuota: 774.40, montoPagado: 774.40, estado: 'Pagado'),
      PaymentScheduleItem(id: 4, numeroCuota: 4, fechaVencimiento: '2026-06-15', montoCuota: 774.40, montoPagado: 774.40, estado: 'Pagado'),
      PaymentScheduleItem(id: 5, numeroCuota: 5, fechaVencimiento: '2026-07-15', montoCuota: 774.40, montoPagado: 774.40, estado: 'Pagado'),
      PaymentScheduleItem(id: 6, numeroCuota: 6, fechaVencimiento: '2026-08-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
      PaymentScheduleItem(id: 7, numeroCuota: 7, fechaVencimiento: '2026-09-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
      PaymentScheduleItem(id: 8, numeroCuota: 8, fechaVencimiento: '2026-10-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
      PaymentScheduleItem(id: 9, numeroCuota: 9, fechaVencimiento: '2026-11-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
      PaymentScheduleItem(id: 10, numeroCuota: 10, fechaVencimiento: '2026-12-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
      PaymentScheduleItem(id: 11, numeroCuota: 11, fechaVencimiento: '2027-01-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
      PaymentScheduleItem(id: 12, numeroCuota: 12, fechaVencimiento: '2027-02-15', montoCuota: 774.40, montoPagado: 0.0, estado: 'Pendiente'),
    ];

    return CreditAccount(
      id: 501,
      numeroContrato: 'MULT-2026-08492',
      montoPrestado: 8000.00,
      saldoPendiente: 5421.60,
      estado: 'Vigente',
      tasaInteres: 14.50,
      cuotasTotales: 12,
      cuotasPagadas: 5,
      convenio: 'UGEL ATALAYA - MINEDU',
      cliente: profile,
      cronograma: cronogramaMock,
    );
  }
}
