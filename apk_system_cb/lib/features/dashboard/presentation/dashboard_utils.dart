part of 'dashboard_screen.dart';

/// Utility functions for _DashboardScreenState.
extension DashboardUtils on _DashboardScreenState {

  Map<String, dynamic>? _getBoletaMap({
    double totalIngresos = 0.0,
    double totalDescuentos = 0.0,
    double descuentoMultiplecb = 0.0,
  }) {
    final pdfBoleta = ref.read(boletaScaneadaProvider);
    if (pdfBoleta != null) {
      return {
        'total_ingresos': pdfBoleta.totales.totalIngresos,
        'total_descuentos': pdfBoleta.totales.totalDescuentos,
        'ingresos': pdfBoleta.ingresos.map((i) => {'concepto': i.concepto, 'monto': i.monto}).toList(),
        'descuentos': pdfBoleta.descuentos.map((d) => {'concepto': d.concepto, 'monto': d.monto}).toList(),
      };
    }
    final qrBoleta = ref.read(boletaQrProvider);
    if (qrBoleta != null) {
      return {
        'total_ingresos': qrBoleta.totalIngresos,
        'total_descuentos': qrBoleta.totalDescuentos,
        'ingresos': qrBoleta.ingresos.map((i) => {'concepto': i.concepto, 'monto': i.monto}).toList(),
        'descuentos': qrBoleta.descuentos.map((d) => {'concepto': d.concepto, 'monto': d.monto}).toList(),
      };
    }
    if (totalIngresos > 0) {
      return {
        'total_ingresos': totalIngresos,
        'total_descuentos': totalDescuentos,
        'ingresos': [],
        'descuentos': descuentoMultiplecb > 0
            ? [{'concepto': 'MULTIPLESCB', 'monto': descuentoMultiplecb}]
            : [],
      };
    }
    return null;
  }

  /// Capacidad de pago del cliente.
  /// - cuotaMaxima: lo máximo que puede descontar la cooperativa (su posibilidad de pago).
  /// - disponible: lo que queda libre tras la cuota CB que ya paga.
  ({double cuotaMaxima, double disponible}) _calcularCapacidadPago({
    required double totalIngreso,
    required double totalDescuento,
    required double descuentoMultiplecb,
    required double montoNoAfecto,
  }) {
    final bMap = _getBoletaMap(
      totalIngresos: totalIngreso,
      totalDescuentos: totalDescuento,
      descuentoMultiplecb: descuentoMultiplecb,
    );
    if (_evaluacionBoletaPrioridad && bMap != null) {
      final res = BoletaPriorityEvaluator.evaluate(
        bMap,
        isPriorityMode: true,
        restarDescuentosIgnorados: _restarDescuentosIgnorados,
      );
      return (cuotaMaxima: res.cuotaMaximaCooperativa, disponible: res.liquidezDisponible);
    }
    final ingresoAjustado = (totalIngreso - montoNoAfecto).clamp(0.0, double.infinity);
    final cuotaMaxima = (ingresoAjustado / 2) - (totalDescuento - descuentoMultiplecb);
    return (cuotaMaxima: cuotaMaxima, disponible: cuotaMaxima - descuentoMultiplecb);
  }

  /// Fija estado, mensaje y color de la evaluación según la cuota máxima.
  /// Llamar dentro de setState.
  void _aplicarEstadoEvaluacion(double cuotaMaxima, double disponible, double descuentoMultiplecb) {
    String s(double v) => 'S/. ${v.toStringAsFixed(2)}';
    if (cuotaMaxima <= 0) {
      _evaluationStatus = 'NO TIENE LIQUIDEZ';
      _evaluationMessage = 'No tiene capacidad de pago: los descuentos de la boleta ya ocupan todo su margen.';
      _evaluationColor = Colors.redAccent;
    } else if (descuentoMultiplecb > 0 && cuotaMaxima < descuentoMultiplecb) {
      _evaluationStatus = 'POSIBLE CRÉDITO (REDUCCIÓN DE CUOTA)';
      _evaluationMessage = 'Hoy paga ${s(descuentoMultiplecb)} a MultipleCB, pero su cuota máxima es ${s(cuotaMaxima)}. '
          'Puede refinanciar con una cuota de hasta ${s(cuotaMaxima)}.';
      _evaluationColor = const Color(0xFFF59E0B);
    } else if (descuentoMultiplecb > 0) {
      _evaluationStatus = 'CRÉDITO O AMPLIACIÓN APROBADO';
      _evaluationMessage = 'Puede pagar una cuota de hasta ${s(cuotaMaxima)} '
          '(hoy paga ${s(descuentoMultiplecb)}; margen adicional ${s(disponible)}).';
      _evaluationColor = const Color(0xFF10B981);
    } else {
      _evaluationStatus = 'APROBADO CON LIQUIDEZ';
      _evaluationMessage = 'Puede pagar una cuota de hasta ${s(cuotaMaxima)}.';
      _evaluationColor = const Color(0xFF10B981);
    }
  }

  /// Situación laboral indicada en la boleta cargada (QR o PDF), si existe.
  String? _getBoletaSituacion() {
    final pdfBoleta = ref.read(boletaScaneadaProvider);
    if (pdfBoleta != null && pdfBoleta.laboral.situacion.trim().isNotEmpty) {
      return pdfBoleta.laboral.situacion;
    }
    final qrBoleta = ref.read(boletaQrProvider);
    if (qrBoleta != null && qrBoleta.situacion.trim().isNotEmpty) {
      return qrBoleta.situacion;
    }
    return null;
  }

  double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  int _toInt(dynamic val, [int defaultValue = 0]) {
    if (val == null) return defaultValue;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? defaultValue;
    return defaultValue;
  }

  double _getMostFrequentMonthlyQuota(dynamic creditObj) {
    if (creditObj == null) return 0.0;

    final Map<String, dynamic> map = creditObj is Map<String, dynamic>
        ? creditObj
        : Map<String, dynamic>.from(creditObj as Map);

    final List cuotas = map['historial_cuotas'] ??
        map['credito']?['historial_cuotas'] ??
        map['data']?['historial_cuotas'] ??
        map['data']?['credito']?['historial_cuotas'] ??
        [];

    if (cuotas.isEmpty) {
      return _toDouble(
        map['cuota_mensual'] ??
        map['credito']?['cuota_mensual'] ??
        map['data']?['credito']?['cuota_mensual']
      );
    }

    final Map<double, int> frequencyMap = {};
    for (var c in cuotas) {
      if (c is Map) {
        final double montoBase = _toDouble(c['monto'] ?? c['monto_cuota'] ?? c['cuota']);
        final double montoPagado = _toDouble(c['monto_pagado'] ?? c['monto_cobrado']);
        final double val = (montoPagado == 0) ? montoBase : montoPagado;
        if (val > 0) {
          frequencyMap[val] = (frequencyMap[val] ?? 0) + 1;
        }
      }
    }

    if (frequencyMap.isEmpty) {
      return _toDouble(
        map['cuota_mensual'] ??
        map['credito']?['cuota_mensual'] ??
        map['data']?['credito']?['cuota_mensual']
      );
    }

    double mostFrequentMonto = 0.0;
    int maxCount = -1;

    frequencyMap.forEach((monto, count) {
      if (count > maxCount) {
        maxCount = count;
        mostFrequentMonto = monto;
      }
    });

    return mostFrequentMonto;
  }

  String _getMonthAbbr(int monthNum) {
    const months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    if (monthNum >= 1 && monthNum <= 12) {
      return months[monthNum - 1];
    }
    return '';
  }

  String _generateReportText({
    required String username,
    required String dni,
    required String cliente,
    required double deudaTotal,
    double cuotaRestada = 0.0,
    required double montoNuevo,
    required int meses,
    required double cuotaCalculada,
    required double liquidez,
    required String estado,
  }) {
    final date = DateTime.now().toIso8601String().split('T').first;
    final double deudaEfectiva = (cuotaRestada > 0) ? (deudaTotal - cuotaRestada).clamp(0.0, double.infinity) : deudaTotal;
    final double totalPagar = deudaEfectiva + montoNuevo;
    final double cuotaEsperada = cuotaCalculada;
    double lastQuota = cuotaCalculada;
    final bool hasLastQuotaSmaller = meses > 1 && (cuotaEsperada * meses) > totalPagar;
    if (hasLastQuotaSmaller) {
      lastQuota = totalPagar - (cuotaEsperada * (meses - 1));
      if (lastQuota < 0) lastQuota = 0.0;
    }

    final buffer = StringBuffer();
    buffer.writeln('📄 SIMULACIÓN DE NUEVO CRÉDITO');
    buffer.writeln('Cooperativa CB - Creditos');
    buffer.writeln('------------------------------------');
    buffer.writeln('Fecha: $date');
    buffer.writeln('Asesor: $username');
    buffer.writeln('------------------------------------');
    buffer.writeln('Cliente: $cliente');
    buffer.writeln('DNI: $dni');
    buffer.writeln('Deuda actual: S/. ${deudaTotal.toStringAsFixed(2)}');
    buffer.writeln('Monto solicitado: S/. ${montoNuevo.toStringAsFixed(2)}');
    buffer.writeln('Monto total a pagar: S/. ${totalPagar.toStringAsFixed(2)}');
    buffer.writeln('Plazo solicitado: $meses meses');
    buffer.writeln('------------------------------------');
    if (cuotaEsperada.toStringAsFixed(2) == cuotaCalculada.toStringAsFixed(2)) {
      buffer.writeln('Cuota mensual: S/. ${cuotaCalculada.toStringAsFixed(2)}');
    } else {
      buffer.writeln('Cuota mensual anterior: ~S/. ${cuotaEsperada.toStringAsFixed(2)}~');
      buffer.writeln('*Cuota mensual nueva:* S/. ${cuotaCalculada.toStringAsFixed(2)}');
    }
    if (hasLastQuotaSmaller) {
      buffer.writeln('Última cuota: S/. ${lastQuota.toStringAsFixed(2)} (Ajuste menor)');
    }
    buffer.writeln('------------------------------------');
    buffer.writeln('Resultado: $estado');
    buffer.writeln('------------------------------------');
    buffer.writeln('Generado desde App de Creditos CB');

    return buffer.toString();
  }
}

