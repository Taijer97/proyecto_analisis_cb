/// Representa un concepto individual de ingreso o descuento evaluado
class BoletaEvaluationItem {
  final String concepto;
  final double monto;
  final String motivo;

  const BoletaEvaluationItem({
    required this.concepto,
    required this.monto,
    required this.motivo,
  });
}

/// Contiene el resultado completo de la evaluación de liquidez de una boleta
class BoletaEvaluationResult {
  final bool isPriorityMode;
  final bool restarDescuentosIgnorados;
  final double totalIngresos;
  final double ingresosExcluidosMonto;
  final double ingresosValidos;
  final double descuentosLeyMonto;
  final double ingresoNetoTrasLey;
  final double capacidadBase;

  final double descuentosPreviosNoLeyMonto;
  final double totalDescuentos;
  final double descuentoMultipleCB;
  final String conceptoMultipleCB;
  final double descuentosIgnoradosMonto;

  final double liquidezDisponible;
  final double liquidezSinMultipleCB;

  final List<BoletaEvaluationItem> ingresosExcluidosDetalle;
  final List<BoletaEvaluationItem> descuentosLeyDetalle;
  final List<BoletaEvaluationItem> descuentosPreviosNoLeyDetalle;
  final List<BoletaEvaluationItem> descuentosIgnoradosDetalle;

  const BoletaEvaluationResult({
    required this.isPriorityMode,
    required this.restarDescuentosIgnorados,
    required this.totalIngresos,
    required this.ingresosExcluidosMonto,
    required this.ingresosValidos,
    required this.descuentosLeyMonto,
    required this.ingresoNetoTrasLey,
    required this.capacidadBase,
    required this.descuentosPreviosNoLeyMonto,
    required this.totalDescuentos,
    required this.descuentoMultipleCB,
    this.conceptoMultipleCB = 'MULTIPLESCB',
    required this.descuentosIgnoradosMonto,
    required this.liquidezDisponible,
    required this.liquidezSinMultipleCB,
    required this.ingresosExcluidosDetalle,
    required this.descuentosLeyDetalle,
    required this.descuentosPreviosNoLeyDetalle,
    required this.descuentosIgnoradosDetalle,
  });

  /// Descuentos posteriores a MultipleCB que realmente se restan (según Ajustes).
  double get descuentosPosterioresAplicados =>
      (isPriorityMode && restarDescuentosIgnorados) ? descuentosIgnoradosMonto : 0.0;

  /// Cuota máxima que puede descontar la cooperativa (antes de restar lo que ya paga en CB).
  double get cuotaMaximaCooperativa => liquidezSinMultipleCB;
}

/// Evaluador de liquidez para boletas QR y PDF de planilla (MINEDU / UGEL)
class BoletaPriorityEvaluator {
  /// Palabras clave para ingresos no permanentes / excluibles
  static const List<String> excludedIncomeKeywords = [
    'aguinald',
    'escolari',
    'bonif',
    'reintegr',
    'devoluci',
    'reint',
    'subsidio',
    'luto',
    'sepelio',
  ];

  /// Palabras clave identificadoras de descuentos por ley / obligatorios
  static const List<String> legalDiscountKeywords = [
    'afp',
    'onp',
    'd.l.',
    'dl',
    'ley',
    'renta',
    'judicial',
    'alimento',
    'derrama',
    'subfafa',
    'essalud',
    'impuesto',
    'ipss',
    'fonavi',
    'caja',
    'quinta',
  ];

  /// Evalúa los datos estructurados de una boleta (provenientes del QR `datos` o del PDF)
  static BoletaEvaluationResult evaluate(
    Map<String, dynamic> datosBoleta, {
    required bool isPriorityMode,
    bool restarDescuentosIgnorados = false,
  }) {
    final double rawTotalIngresos = _toDouble(datosBoleta['total_ingresos']);
    final double rawTotalDescuentos = _toDouble(datosBoleta['total_descuentos']);

    final List rawIngresos = (datosBoleta['ingresos'] as List?) ?? [];
    final List rawDescuentos = (datosBoleta['descuentos'] as List?) ?? [];

    final List<BoletaEvaluationItem> ingresosExcluidosDetalle = [];
    double ingresosExcluidosMonto = 0.0;

    // 1. Filtrar Ingresos no permanentes si el modo prioridad está activo
    if (isPriorityMode) {
      for (final item in rawIngresos) {
        if (item is Map) {
          final String concepto = item['concepto']?.toString() ?? '';
          final double monto = _toDouble(item['monto']);
          final String conceptoLower = concepto.toLowerCase();

          for (final kw in excludedIncomeKeywords) {
            if (conceptoLower.contains(kw)) {
              ingresosExcluidosMonto += monto;
              ingresosExcluidosDetalle.add(
                BoletaEvaluationItem(
                  concepto: concepto,
                  monto: monto,
                  motivo: "Excluido por '$kw'",
                ),
              );
              break;
            }
          }
        }
      }
    }

    final double ingresosValidos = (rawTotalIngresos - ingresosExcluidosMonto).clamp(0.0, double.infinity);

    // 2. Analizar descuentos y jerarquía por posición y naturaleza
    final List<BoletaEvaluationItem> descuentosLeyDetalle = [];
    final List<BoletaEvaluationItem> descuentosPreviosNoLeyDetalle = [];
    final List<BoletaEvaluationItem> descuentosIgnoradosDetalle = [];

    double descuentosLeyMonto = 0.0;
    double descuentosPreviosNoLeyMonto = 0.0;
    double descuentoMultipleCB = 0.0;
    double descuentosIgnoradosMonto = 0.0;

    // Buscar la posición de MULTIPLESCB / COOPMULT
    int multiplecbIndex = -1;
    String conceptoMultipleCB = 'MULTIPLESCB';
    for (int i = 0; i < rawDescuentos.length; i++) {
      final item = rawDescuentos[i];
      if (item is Map) {
        final String conceptoUpper = (item['concepto']?.toString() ?? '').toUpperCase();
        if (RegExp(r'\bMULTIPLESCB\b').hasMatch(conceptoUpper) ||
            RegExp(r'\bCOOPMULT\b').hasMatch(conceptoUpper) ||
            conceptoUpper.contains('MULTIPLES CB') ||
            conceptoUpper.contains('MULTIPLESCB')) {
          multiplecbIndex = i;
          descuentoMultipleCB = _toDouble(item['monto']);
          final String c = item['concepto']?.toString().trim() ?? '';
          if (c.isNotEmpty) conceptoMultipleCB = c;
          break;
        }
      }
    }

    if (isPriorityMode) {
      for (int i = 0; i < rawDescuentos.length; i++) {
        final item = rawDescuentos[i];
        if (item is! Map) continue;

        final String concepto = item['concepto']?.toString() ?? '';
        final double monto = _toDouble(item['monto']);
        final String conceptoLower = concepto.toLowerCase();

        // Es el descuento de la cooperativa
        if (i == multiplecbIndex) {
          continue;
        }

        // Los descuentos de Ley / Obligatorios se restan siempre, estén donde estén.
        bool isLegal = false;
        for (final kw in legalDiscountKeywords) {
          if (conceptoLower.contains(kw)) {
            isLegal = true;
            break;
          }
        }
        if (isLegal) {
          descuentosLeyMonto += monto;
          descuentosLeyDetalle.add(
            BoletaEvaluationItem(
              concepto: concepto,
              monto: monto,
              motivo: 'Descuento de Ley / Obligatorio',
            ),
          );
          continue;
        }

        // Si está ubicado ANTES de MULTIPLESCB (o no hay MULTIPLESCB en la lista)
        if (multiplecbIndex == -1 || i < multiplecbIndex) {
          // Descuento No-Ley ubicado ANTES de MultipleCB -> tiene prioridad sobre MultipleCB -> resta a la Capacidad Base (50%)
          descuentosPreviosNoLeyMonto += monto;
          descuentosPreviosNoLeyDetalle.add(
            BoletaEvaluationItem(
              concepto: concepto,
              monto: monto,
              motivo: 'Descuento previo a MultipleCB (Resta a Capacidad Base)',
            ),
          );
        } else {
          // Descuento ubicado DESPUÉS de MULTIPLESCB -> ignorado por menor prioridad (o restado si la opción está activa)
          descuentosIgnoradosMonto += monto;
          descuentosIgnoradosDetalle.add(
            BoletaEvaluationItem(
              concepto: concepto,
              monto: monto,
              motivo: restarDescuentosIgnorados
                  ? 'Descuento de menor prioridad restado por configuración'
                  : 'Ignorado por menor prioridad (ubicado debajo de MultipleCB)',
            ),
          );
        }
      }
    } else {
      // MODO NORMAL (Sin filtro de prioridad)
      descuentosLeyMonto = (rawTotalDescuentos - descuentoMultipleCB).clamp(0.0, double.infinity);
      for (final item in rawDescuentos) {
        if (item is Map) {
          final String concepto = item['concepto']?.toString() ?? '';
          final double monto = _toDouble(item['monto']);
          final String conceptoUpper = concepto.toUpperCase();

          if (!conceptoUpper.contains('MULTIPLESCB') && !conceptoUpper.contains('COOPMULT')) {
            descuentosLeyDetalle.add(
              BoletaEvaluationItem(
                concepto: concepto,
                monto: monto,
                motivo: 'Descuento Afecto Tradicional',
              ),
            );
          }
        }
      }
    }

    // FÓRMULA DE EVALUACIÓN FINAL:
    // 1. Los Descuentos por Ley restan PRIMERO al Total de Ingreso Válido Neto.
    // 2. La Capacidad Base (50%) se calcula sobre el Ingreso Remanente tras Ley.
    // 3. Los Descuentos No-Ley ubicados ANTES de MultipleCB restan directamente a la Capacidad Base.
    // 4. Los Descuentos ubicados DESPUÉS de MultipleCB se ignoran por defecto (o se restan si restarDescuentosIgnorados == true).
    final double ingresoNetoTrasLey = (ingresosValidos - descuentosLeyMonto).clamp(0.0, double.infinity);
    final double capacidadBase = (isPriorityMode ? ingresoNetoTrasLey : ingresosValidos) * 0.50;

    final double liquidezDisponible = isPriorityMode
        ? (restarDescuentosIgnorados
            ? (capacidadBase - descuentosPreviosNoLeyMonto - descuentoMultipleCB - descuentosIgnoradosMonto)
            : (capacidadBase - descuentosPreviosNoLeyMonto - descuentoMultipleCB))
        : (capacidadBase - descuentosLeyMonto - descuentoMultipleCB);
    final double liquidezSinMultipleCB = isPriorityMode
        ? (restarDescuentosIgnorados
            ? (capacidadBase - descuentosPreviosNoLeyMonto - descuentosIgnoradosMonto)
            : (capacidadBase - descuentosPreviosNoLeyMonto))
        : (capacidadBase - descuentosLeyMonto);

    return BoletaEvaluationResult(
      isPriorityMode: isPriorityMode,
      restarDescuentosIgnorados: restarDescuentosIgnorados,
      totalIngresos: rawTotalIngresos,
      ingresosExcluidosMonto: ingresosExcluidosMonto,
      ingresosValidos: ingresosValidos,
      descuentosLeyMonto: descuentosLeyMonto,
      ingresoNetoTrasLey: ingresoNetoTrasLey,
      capacidadBase: capacidadBase,
      descuentosPreviosNoLeyMonto: descuentosPreviosNoLeyMonto,
      totalDescuentos: rawTotalDescuentos,
      descuentoMultipleCB: descuentoMultipleCB,
      conceptoMultipleCB: conceptoMultipleCB,
      descuentosIgnoradosMonto: descuentosIgnoradosMonto,
      liquidezDisponible: liquidezDisponible,
      liquidezSinMultipleCB: liquidezSinMultipleCB,
      ingresosExcluidosDetalle: ingresosExcluidosDetalle,
      descuentosLeyDetalle: descuentosLeyDetalle,
      descuentosPreviosNoLeyDetalle: descuentosPreviosNoLeyDetalle,
      descuentosIgnoradosDetalle: descuentosIgnoradosDetalle,
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString().replaceAll(',', '.')) ?? 0.0;
  }
}
