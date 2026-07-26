import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../domain/boleta_model.dart';
import 'boleta_zone_mapper.dart';

/// Acumula campos detectados de múltiples frames del stream de cámara.
///
/// Usa [BoletaZoneMapper] para extraer campos por posición en la cuadrícula
/// fija de la boleta MINEDU. Cada frame puede detectar solo una parte de la
/// boleta — el acumulador fusiona los datos progresivamente manteniendo el
/// mejor valor de cada campo.
class BoletaFieldAccumulator {
  // ═══════════════════════════════════════════════════════════════════════════
  // Campos acumulados
  // ═══════════════════════════════════════════════════════════════════════════

  // Encabezado
  String? region;
  String? ugel;
  String? rucUgel;
  String? codigoModularSecuencial;
  String? periodo;
  String? tipoPlanilla;

  // Datos personales
  String? apellidos;
  String? nombres;
  String? dni;

  // Datos laborales
  String? centroTrabajo;
  String? cargo;
  String? tipoServidor;
  String? regimenLaboral;
  String? vinculoLaboral;
  String? entidadBancaria;
  String? leyendaPermanente;
  String? docReferencia;
  String? regimenPensionario;
  String? tipoRegimenPension;
  String? jornadaLaboral;
  String? diasMensual;
  String? nivelMagisterial;
  String? situacion;
  String? nivelEducativo;
  String? codigoPlazaNexus;
  String? diasInasistencia;
  String? tardanza;
  String? diasLicencia;
  String? codigoModularIe;

  // Montos
  double? totalIngresos;
  double? totalDescuentos;
  double? totalLiquido;
  double? afectoCargas;

  // Conceptos
  final List<ConceptoMonto> ingresos = [];
  final List<ConceptoMonto> descuentos = [];

  // ═══════════════════════════════════════════════════════════════════════════
  // Campos clave solicitados (6 campos)
  // ═══════════════════════════════════════════════════════════════════════════

  static const int _totalKeyFields = 6;

  /// Suma de ingresos no afectos / extraordinarios (Bonif.Escolar, Aguinaldo)
  double get ingresosNoAfectos {
    return ingresos
        .where((i) {
          final upper = '${i.codigo} ${i.concepto}'.toUpperCase();
          return upper.contains('BONIF') ||
                 upper.contains('ESCOLAR') ||
                 upper.contains('AGUINALDO') ||
                 upper.contains('GRAT');
        })
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  /// Descuento por Cooperativa CB (Palabra exacta: MULTIPLESCB o COOPMULT únicamente)
  double get descuentosCooperativas {
    for (final d in descuentos) {
      final text = '${d.codigo} ${d.concepto}'.toUpperCase();
      if (RegExp(r'\bMULTIPLESCB\b').hasMatch(text) ||
          RegExp(r'\bCOOPMULT\b').hasMatch(text)) {
        return d.monto;
      }
    }
    return 0.0;
  }

  bool _hasScannedIngresosTable = false;
  bool _hasScannedDescuentosTable = false;

  bool get _hasFechaBoleta => periodo != null && periodo!.isNotEmpty;
  bool get _hasDni => dni != null && RegExp(r'^\d{8}$').hasMatch(dni!);
  bool get _hasIngresosNoAfectos => _hasScannedIngresosTable || ingresosNoAfectos > 0;
  bool get _hasDescuentosCooperativas => _hasScannedDescuentosTable || descuentosCooperativas > 0;
  bool get _hasTotalIngresos => totalIngresos != null && totalIngresos! > 0;
  bool get _hasTotalDescuentos => totalDescuentos != null && totalDescuentos! >= 0;

  int get detectedCount {
    int count = 0;
    if (_hasFechaBoleta) count++;
    if (_hasDni) count++;
    if (_hasIngresosNoAfectos) count++;
    if (_hasDescuentosCooperativas) count++;
    if (_hasTotalIngresos) count++;
    if (_hasTotalDescuentos) count++;
    return count;
  }

  /// Porcentaje de completitud de 0 a 100
  int get progressPercent => ((detectedCount / _totalKeyFields) * 100).round();

  bool get isComplete => detectedCount >= _totalKeyFields;

  /// Estado de los 6 campos clave para la UI
  Map<String, bool> get fieldStatus => {
        'Fecha Boleta': _hasFechaBoleta,
        'DNI (8 dígitos)': _hasDni,
        'Ingresos No Afectos': _hasIngresosNoAfectos,
        'Descuentos Coop (MULTIPLESCB)': _hasDescuentosCooperativas,
        'Total Ingresos': _hasTotalIngresos,
        'Total Descuentos': _hasTotalDescuentos,
      };

  // ═══════════════════════════════════════════════════════════════════════════
  // MERGE — Fusionar un nuevo frame OCR usando el Zone Mapper
  // ═══════════════════════════════════════════════════════════════════════════

  void merge(RecognizedText recognizedText) {
    // Extraer campos por zona
    final fields = BoletaZoneMapper.extractFields(recognizedText);
    if (fields.isEmpty) return;

    // ── Encabezado ──
    _mergeString(() => region, (v) => region = v, fields['region']);
    _mergeString(() => ugel, (v) => ugel = v, fields['ugel']);
    _mergeString(() => rucUgel, (v) => rucUgel = v, fields['ruc_ugel']);
    _mergeString(() => codigoModularSecuencial, (v) => codigoModularSecuencial = v,
        fields['codigo_modular_secuencial']);
    _mergeString(() => periodo, (v) => periodo = v, fields['periodo']);
    _mergeString(() => tipoPlanilla, (v) => tipoPlanilla = v, fields['tipo_planilla']);

    // ── Datos personales ──
    _mergeString(() => apellidos, (v) => apellidos = v, fields['apellidos'],
        validator: (v) => v.length > 3);
    _mergeString(() => nombres, (v) => nombres = v, fields['nombres'],
        validator: (v) => v.length > 2);
    _mergeDni(fields['dni']);

    // ── Datos laborales ──
    _mergeString(() => centroTrabajo, (v) => centroTrabajo = v, fields['centro_trabajo'],
        validator: (v) => v.length > 3);
    _mergeString(() => cargo, (v) => cargo = v, fields['cargo']);
    _mergeString(() => tipoServidor, (v) => tipoServidor = v, fields['tipo_servidor']);
    _mergeString(() => regimenLaboral, (v) => regimenLaboral = v, fields['regimen_laboral']);
    _mergeString(() => entidadBancaria, (v) => entidadBancaria = v, fields['entidad_bancaria']);
    _mergeString(() => leyendaPermanente, (v) => leyendaPermanente = v, fields['leyenda_permanente']);
    _mergeString(() => docReferencia, (v) => docReferencia = v, fields['doc_referencia']);
    _mergeString(() => jornadaLaboral, (v) => jornadaLaboral = v, fields['jornada_laboral']);
    _mergeString(() => diasMensual, (v) => diasMensual = v, fields['dias_mensual']);
    _mergeString(() => nivelMagisterial, (v) => nivelMagisterial = v, fields['nivel_magisterial']);
    _mergeString(() => situacion, (v) => situacion = v, fields['situacion']);
    _mergeString(() => nivelEducativo, (v) => nivelEducativo = v, fields['nivel_educativo']);
    _mergeString(() => codigoPlazaNexus, (v) => codigoPlazaNexus = v, fields['codigo_plaza_nexus']);
    _mergeString(() => diasInasistencia, (v) => diasInasistencia = v, fields['dias_inasistencia']);
    _mergeString(() => tardanza, (v) => tardanza = v, fields['tardanza']);
    _mergeString(() => diasLicencia, (v) => diasLicencia = v, fields['dias_licencia']);
    _mergeString(() => codigoModularIe, (v) => codigoModularIe = v, fields['codigo_modular_ie']);

    // Régimen pensionario (con detección AFP/SNP)
    if (fields['regimen_pensionario'] != null && regimenPensionario == null) {
      regimenPensionario = fields['regimen_pensionario'];
      final upper = regimenPensionario!.toUpperCase();
      tipoRegimenPension = upper.contains('AFP') ? 'AFP' : 'SNP';
    }

    // Vínculo laboral (contiene fechas de ingreso y término)
    if (fields['vinculo_laboral'] != null) {
      vinculoLaboral = fields['vinculo_laboral'];
    }

    // ── Totales ──
    _mergeDouble(() => totalIngresos, (v) => totalIngresos = v, fields['total_ingresos'],
        validator: (v) => v > 100);
    _mergeDouble(() => totalDescuentos, (v) => totalDescuentos = v, fields['total_descuentos'],
        validator: (v) => v >= 0);
    _mergeDouble(() => totalLiquido, (v) => totalLiquido = v, fields['total_liquido'],
        validator: (v) => v > 0);
    _mergeDouble(() => afectoCargas, (v) => afectoCargas = v, fields['afecto_cargas'],
        validator: (v) => v > 0);

    // ── Conceptos (ingresos y descuentos) ──
    if (fields['ingresos_json'] != null) {
      _hasScannedIngresosTable = true;
    }
    if (fields['descuentos_json'] != null) {
      _hasScannedDescuentosTable = true;
    }
    _mergeConceptos(fields['ingresos_json'], ingresos);
    _mergeConceptos(fields['descuentos_json'], descuentos);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MERGE RAW PDF LINES — Procesamiento secuencial directo de PDF vectorial
  // ═══════════════════════════════════════════════════════════════════════════

  void mergeRawPdfLines(List<String> rawLines) {
    if (rawLines.isEmpty) return;

    final lines = rawLines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // 1. DNI (8 dígitos)
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();
      if (line.contains('D.N.I') || line.contains('DNI')) {
        for (int j = i; j <= i + 3 && j < lines.length; j++) {
          final match = RegExp(r'\b\d{8}\b').firstMatch(lines[j]);
          if (match != null) {
            dni = match.group(0);
            break;
          }
        }
      }
      if (dni != null) break;
    }
    if (dni == null) {
      for (final line in lines) {
        final match = RegExp(r'\b\d{8}\b').firstMatch(line);
        if (match != null && !line.startsWith('20') && !line.startsWith('10')) {
          dni = match.group(0);
          break;
        }
      }
    }

    // 2. PERIODO / FECHA BOLETA (ej. JULIO - 2026, JUNIO-2026)
    final periodoRegex = RegExp(
      r'\b(ENERO|FEBRERO|MARZO|ABRIL|MAYO|JUNIO|JULIO|AGOSTO|SETIEMBRE|OCTUBRE|NOVIEMBRE|DICIEMBRE)\s*[-/]\s*\d{4}\b',
      caseSensitive: false,
    );
    for (final line in lines) {
      final match = periodoRegex.firstMatch(line);
      if (match != null) {
        periodo = match.group(0);
        break;
      }
    }

    // 3. APELLIDOS Y NOMBRES
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();
      if (line == 'APELLIDOS' && i + 1 < lines.length) {
        apellidos = lines[i + 1];
      }
      if (line == 'NOMBRES' && i + 1 < lines.length) {
        nombres = lines[i + 1];
      }
    }

    // 4. CARGO Y TIPO SERVIDOR
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();
      if (line == 'CARGO' && i + 1 < lines.length) {
        cargo = lines[i + 1];
      }
      if (line == 'TIPO SERVIDOR' && i + 1 < lines.length) {
        tipoServidor = lines[i + 1];
      }
      if (line == 'CENTRO DE TRABAJO' && i + 1 < lines.length) {
        centroTrabajo = lines[i + 1];
      }
    }

    // 5. CONCEPTOS DE INGRESOS Y DESCUENTOS
    int ingresosStartIndex = -1;
    int descuentosStartIndex = -1;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();
      if (line == 'INGRESOS' && ingresosStartIndex == -1) {
        ingresosStartIndex = i;
      }
      if (line == 'DESCUENTOS' && descuentosStartIndex == -1) {
        descuentosStartIndex = i;
      }
    }

    for (int i = 0; i < lines.length - 1; i++) {
      final line = lines[i].trim();
      final nextLine = lines[i + 1].trim();

      final montoMatch = RegExp(r'^S/\s*([\d,]+\.\d{2})$').firstMatch(nextLine);
      if (montoMatch != null) {
        final monto = double.tryParse(montoMatch.group(1)!.replaceAll(',', '')) ?? 0.0;
        if (monto > 0) {
          final upperLine = line.toUpperCase();
          if (upperLine.contains('TOTAL') ||
              upperLine.contains('CONCEPTO') ||
              upperLine.contains('MONTO') ||
              upperLine.contains('AFECTO') ||
              upperLine.contains('LIQUIDO') ||
              upperLine.contains('DKD') ||
              upperLine.contains('S/')) {
            continue;
          }

          final isIngreso = (ingresosStartIndex != -1 &&
                  i >= ingresosStartIndex &&
                  (descuentosStartIndex == -1 || i < descuentosStartIndex)) ||
              upperLine.contains('REM.MENSUAL') ||
              upperLine.contains('AGUINALDO') ||
              upperLine.contains('BONIF') ||
              upperLine.contains('ASGEIB') ||
              upperLine.contains('ASGRT');

          if (isIngreso) {
            _hasScannedIngresosTable = true;
            if (!ingresos.any((e) => e.concepto == line && e.monto == monto)) {
              ingresos.add(ConceptoMonto(
                codigo: _extractCodigoConcepto(line),
                concepto: line,
                monto: monto,
                tipo: TipoDescuento.otro,
              ));
            }
          } else {
            _hasScannedDescuentosTable = true;
            final tipo = _clasificarTipoDescuentoConcepto(line);
            if (!descuentos.any((e) => e.concepto == line && e.monto == monto)) {
              descuentos.add(ConceptoMonto(
                codigo: _extractCodigoConcepto(line),
                concepto: line,
                monto: monto,
                tipo: tipo,
              ));
            }
          }
        }
      }
    }

    // 6. TOTALES (TOTAL INGRESOS Y TOTAL DESCUENTOS)
    final sumIngresos = ingresos.fold(0.0, (sum, i) => sum + i.monto);
    final sumDescuentos = descuentos.fold(0.0, (sum, d) => sum + d.monto);

    if (sumIngresos > 0) {
      totalIngresos = sumIngresos;
    }
    if (sumDescuentos > 0) {
      totalDescuentos = sumDescuentos;
    }

    if (totalIngresos == null || totalDescuentos == null) {
      final montosFooter = <double>[];
      for (int i = lines.length - 1; i >= 0 && i >= lines.length - 15; i--) {
        final m = RegExp(r'S/\s*([\d,]+\.\d{2})').firstMatch(lines[i]);
        if (m != null) {
          final val = double.tryParse(m.group(1)!.replaceAll(',', ''));
          if (val != null && val > 0) montosFooter.add(val);
        }
      }
      if (montosFooter.length >= 2) {
        if (totalIngresos == null) totalIngresos = montosFooter.reduce((a, b) => a > b ? a : b);
        if (totalDescuentos == null) totalDescuentos = montosFooter.reduce((a, b) => a < b ? a : b);
      }
    }
  }

  String _extractCodigoConcepto(String conceptoStr) {
    final match = RegExp(r'^\d+').firstMatch(conceptoStr);
    return match?.group(0) ?? '';
  }

  TipoDescuento _clasificarTipoDescuentoConcepto(String descStr) {
    final upper = descStr.toUpperCase();
    if (upper.contains('AFP') || upper.contains('ONP') || upper.contains('25897')) {
      return TipoDescuento.pension;
    }
    if (RegExp(r'\bMULTIPLESCB\b').hasMatch(upper) ||
        RegExp(r'\bCOOPMULT\b').hasMatch(upper)) {
      return TipoDescuento.cooperativaCB;
    }
    if (upper.contains('COOP') || upper.contains('LTDA') || upper.contains('CULTU') || upper.contains('MUTUAL')) {
      return TipoDescuento.cooperativaExterna;
    }
    return TipoDescuento.otro;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // RESET — Limpiar todo
  // ═══════════════════════════════════════════════════════════════════════════

  void reset() {
    region = null;
    ugel = null;
    rucUgel = null;
    codigoModularSecuencial = null;
    periodo = null;
    tipoPlanilla = null;
    apellidos = null;
    nombres = null;
    dni = null;
    centroTrabajo = null;
    cargo = null;
    tipoServidor = null;
    regimenLaboral = null;
    vinculoLaboral = null;
    entidadBancaria = null;
    leyendaPermanente = null;
    docReferencia = null;
    regimenPensionario = null;
    tipoRegimenPension = null;
    jornadaLaboral = null;
    diasMensual = null;
    nivelMagisterial = null;
    situacion = null;
    nivelEducativo = null;
    codigoPlazaNexus = null;
    diasInasistencia = null;
    tardanza = null;
    diasLicencia = null;
    codigoModularIe = null;
    totalIngresos = null;
    totalDescuentos = null;
    totalLiquido = null;
    afectoCargas = null;
    _hasScannedIngresosTable = false;
    _hasScannedDescuentosTable = false;
    ingresos.clear();
    descuentos.clear();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BUILD MODEL — Construir el modelo final
  // ═══════════════════════════════════════════════════════════════════════════

  BoletaModel buildModel() {
    // Parsear fechas de vínculo
    String vinculoIng = '';
    String vinculoTerm = '';
    if (vinculoLaboral != null) {
      final im = RegExp(r'INGRESO[:\s]*(\d{2}/\d{2}/\d{4})').firstMatch(vinculoLaboral!);
      final tm = RegExp(r'T[EÉ]RMINO[:\s]*(\d{2}/\d{2}/\d{4})').firstMatch(vinculoLaboral!);
      vinculoIng = im?.group(1) ?? '';
      vinculoTerm = tm?.group(1) ?? '';
    }

    return BoletaModel(
      encabezado: EncabezadoModel(
        region: region ?? '',
        ugel: ugel ?? '',
        rucUgel: rucUgel ?? '',
        codigoModularSecuencial: codigoModularSecuencial ?? '',
        periodo: periodo ?? '',
        tipoPlanilla: tipoPlanilla ?? 'ACTIVO',
      ),
      persona: PersonaModel(
        apellidos: apellidos ?? '',
        nombres: nombres ?? '',
        dni: dni ?? '',
      ),
      laboral: LaboralModel(
        centroTrabajo: centroTrabajo ?? '',
        cargo: cargo ?? '',
        tipoServidor: tipoServidor ?? '',
        regimenLaboral: regimenLaboral ?? '',
        vinculoIngreso: vinculoIng,
        vinculoTermino: vinculoTerm,
        entidadBancaria: entidadBancaria ?? '',
        regimenPensionario: regimenPensionario ?? '',
        tipoRegimenPension: tipoRegimenPension ?? '',
        nivelMagisterial: nivelMagisterial ?? '',
        nivelEducativo: nivelEducativo ?? '',
        codigoPlazaNexus: codigoPlazaNexus ?? '',
        codigoModularIe: codigoModularIe ?? '',
        jornadaLaboral: int.tryParse(jornadaLaboral ?? '') ?? 30,
        diasMensual: int.tryParse(diasMensual ?? '') ?? 30,
        situacion: situacion ?? '',
        diasInasistencia: int.tryParse(diasInasistencia ?? '') ?? 0,
        diasLicencia: int.tryParse(diasLicencia ?? '') ?? 0,
      ),
      ingresos: ingresos,
      descuentos: descuentos,
      totales: TotalesModel(
        totalIngresos: totalIngresos ?? 0,
        totalDescuentos: totalDescuentos ?? 0,
        totalLiquido: totalLiquido ?? 0,
        afectoCargas: afectoCargas ?? 0,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Merge helpers privados
  // ═══════════════════════════════════════════════════════════════════════════

  void _mergeString(
    String? Function() getter,
    void Function(String) setter,
    String? newValue, {
    bool Function(String)? validator,
  }) {
    if (newValue == null || newValue.isEmpty) return;
    if (validator != null && !validator(newValue)) return;
    final current = getter();
    // Solo actualizar si no tenemos valor o el nuevo es más largo (más completo)
    if (current == null || current.isEmpty || newValue.length > current.length) {
      setter(newValue);
    }
  }

  void _mergeDni(String? newDni) {
    if (newDni == null) return;
    final clean = newDni.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length == 8) {
      dni = clean;
    }
  }

  void _mergeDouble(
    double? Function() getter,
    void Function(double) setter,
    String? newValue, {
    required bool Function(double) validator,
  }) {
    if (newValue == null) return;
    final parsed = double.tryParse(newValue);
    if (parsed == null || !validator(parsed)) return;
    final current = getter();
    if (current == null || !validator(current)) {
      setter(parsed);
    }
  }

  void _mergeConceptos(String? encodedConceptos, List<ConceptoMonto> target) {
    if (encodedConceptos == null || encodedConceptos.isEmpty) return;
    final entries = encodedConceptos.split(';;');
    for (final entry in entries) {
      final parts = entry.split('|');
      if (parts.length < 2) continue;
      final concepto = parts[0].trim();
      final monto = double.tryParse(parts[1]) ?? 0;
      if (monto <= 0) continue;

      final tipo = parts.length > 2
          ? TipoDescuento.values.firstWhere(
              (t) => t.name == parts[2], orElse: () => TipoDescuento.otro)
          : TipoDescuento.otro;

      // Evitar duplicados
      final exists = target.any(
          (c) => c.codigo == concepto && (c.monto - monto).abs() < 0.05);
      if (!exists) {
        target.add(ConceptoMonto(
          codigo: concepto,
          concepto: concepto,
          monto: monto,
          tipo: tipo,
        ));
      }
    }
  }
}
