part of 'dashboard_screen.dart';

/// Utility functions for _DashboardScreenState.
extension DashboardUtils on _DashboardScreenState {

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
        final double monto = _toDouble(c['monto']);
        if (monto > 0) {
          frequencyMap[monto] = (frequencyMap[monto] ?? 0) + 1;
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
    required double montoNuevo,
    required int meses,
    required double cuotaCalculada,
    required double liquidez,
    required String estado,
  }) {
    final date = DateTime.now().toIso8601String().split('T').first;
    final double totalPagar = deudaTotal + montoNuevo;
    final double cuotaEsperada = cuotaCalculada;
    double lastQuota = cuotaCalculada;
    final bool hasLastQuotaSmaller = meses > 1 && (cuotaEsperada * meses) > totalPagar;
    if (hasLastQuotaSmaller) {
      lastQuota = totalPagar - (cuotaEsperada * (meses - 1));
      if (lastQuota < 0) lastQuota = 0.0;
    }

    final buffer = StringBuffer();
    buffer.writeln('📄 SIMULACIÓN DE NUEVO CRÉDITO');
    buffer.writeln('Cooperativa CB - Campo');
    buffer.writeln('------------------------------------');
    buffer.writeln('Fecha: $date');
    buffer.writeln('Asesor: $username');
    buffer.writeln('------------------------------------');
    buffer.writeln('Cliente: $cliente');
    buffer.writeln('DNI: $dni');
    buffer.writeln('Deuda actual: S/. ${deudaTotal.toStringAsFixed(2)}');
    buffer.writeln('Monto solicitado: S/. ${montoNuevo.toStringAsFixed(2)}');
    buffer.writeln('Plazo solicitado: $meses meses');
    buffer.writeln('------------------------------------');
    buffer.writeln('Cuota mensual: S/. ${cuotaCalculada.toStringAsFixed(2)}');
    if (hasLastQuotaSmaller) {
      buffer.writeln('Última cuota: S/. ${lastQuota.toStringAsFixed(2)} (Ajuste menor)');
    }
    buffer.writeln('Liquidez disp.: S/. ${liquidez.toStringAsFixed(2)}');
    buffer.writeln('------------------------------------');
    buffer.writeln('Resultado: $estado');
    buffer.writeln('------------------------------------');
    buffer.writeln('Generado desde App de Campo CB');

    return buffer.toString();
  }
}

