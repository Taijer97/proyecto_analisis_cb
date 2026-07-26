import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../domain/boleta_model.dart';
import 'boleta_normalizer.dart';

// =============================================================================
// BOLETA ZONE MAPPER — Mapeo por zonas de la estructura fija MINEDU
// =============================================================================
//
// Estructura de la boleta (basada en boletas reales UGEL Atalaya):
//
//  ┌────────────────────────────────────────────────────────────────┐
//  │  LOGO        BOLETA DE PAGO              UCAYALI              │ Zone 0
//  │  CódigoMod                               UGEL ATALAYA         │ (0-12% Y)
//  │  1000163935-305009                       JUNIO - 2026         │
//  ├──────────┬────────────────┬─────────────────────────────────────┤
//  │ DATOS PERSONALES         │          TIPO DE PLANILLA ACTIVO   │ Zone 1
//  ├──────────┬───────────────┬────────────────────────────────────┤ (12-55% Y)
//  │APELLIDOS │ NOMBRES       │ D.N.I                             │ Row A
//  │VELASQ... │ GLADIS OFELIA │ 00163935                          │
//  ├──────────┼───────────────┼────────────────────────────────────┤
//  │CENTRO    │ CARGO         │ TIPO SERVIDOR                     │ Row B
//  │791-B...  │ PROFESOR      │ Docente Contratado                │
//  ├──────────┼───────────────┼────────────────────────────────────┤
//  │RÉGIMEN   │ VÍNCULO       │ ENTIDAD BANCARIA                  │ Row C
//  │Ley 30328 │ ING:02/03/26  │ BCO. NACION                      │
//  ├──────────┼───────────────┼────────────────────────────────────┤
//  │LEYENDA   │ DOC. REF.     │ RÉGIMEN PENSIONARIO               │ Row D
//  │---       │ RD N° 000424  │ AFP - Profuturo Mixta             │
//  ├──────────┼───────────────┼────────────────────────────────────┤
//  │JORNADA   │ DÍAS/MENSUAL  │ NIVEL MAGISTERIAL                 │ Row E
//  │30        │ 30            │ G-Titulo Pedagogico               │
//  ├──────────┼───────────────┼────────────────────────────────────┤
//  │SITUACIÓN │ NIVEL EDUC.   │ CÓDIGO PLAZA NEXUS                │ Row F
//  │Habilitado│ EBR Nivel...  │ 721411215617                      │
//  ├──────────┼───────────────┼────────────────────────────────────┤
//  │DÍAS INAS.│ TARDANZA      │ DÍAS DE LICENCIA                  │ Row G
//  │0         │ 00:00         │ 0                                 │
//  ├──────────┴───────────────┴────────────────────────────────────┤
//  │ CÓDIGO MODULAR IE: 1786771                                   │ Zone 2
//  ├─────────────────────┬────────────────────────────────────────┤ (55-60%)
//  │     INGRESOS        │       DESCUENTOS                      │
//  │ CONCEPTO     MONTO  │ CONCEPTO              MONTO           │ Zone 3
//  │ Bonif.Esc  S/400.00 │ D.L.25897 AFP      S/258.72          │ (60-78%)
//  │ Rem.Mens S/3500.70  │ MULTIPLESCB        S/480.03          │
//  │ azguni   S/200.00   │ SERV MULT CULTU    S/491.00          │
//  │ ...                 │ ...                                   │
//  ├─────────────────────┴────────────────────────────────────────┤
//  │ TOTAL INGRESOS  S/4,350.70   TOTAL DESCUENTOS  S/1,229.75  │ Zone 4
//  ├─────────────────────────────────────────────────────────────┤ (78-85%)
//  │ TOTAL LÍQUIDO S/3,120.95  AFECTO A CARGAS SOC. S/2,275.46  │ Zone 5
//  ├─────────────────────────────────────────────────────────────┤ (85-92%)
//  │  [QR]        MENSAJE                                        │ Zone 6
//  │              Visite la página web del MINEDU...              │ (92-100%)
//  └─────────────────────────────────────────────────────────────┘

/// Zonas verticales de la boleta (% del alto de la imagen)
enum BoletaZone {
  encabezado,       // 0-12%   — Logo, UGEL, período, código
  datosPersonales,  // 12-55%  — Grid de 7 filas × 3 columnas
  codigoModularIe,  // 55-60%  — Código Modular IE
  tablasConceptos,  // 60-78%  — INGRESOS (izq) y DESCUENTOS (der)
  totalesLinea,     // 78-85%  — TOTAL INGRESOS | TOTAL DESCUENTOS
  totalesFooter,    // 85-92%  — TOTAL LÍQUIDO | AFECTO A CARGAS
  qrMensaje,        // 92-100% — QR y mensaje
}

/// Sub-filas dentro de la zona datosPersonales
enum _DatosRow {
  rowA, // APELLIDOS | NOMBRES | DNI
  rowB, // CENTRO TRABAJO | CARGO | TIPO SERVIDOR
  rowC, // RÉGIMEN LABORAL | VÍNCULO LABORAL | ENTIDAD BANCARIA
  rowD, // LEYENDA | DOC. REFERENCIA | RÉGIMEN PENSIONARIO
  rowE, // JORNADA | DÍAS/MENSUAL | NIVEL MAGISTERIAL
  rowF, // SITUACIÓN | NIVEL EDUCATIVO | CÓDIGO PLAZA NEXUS
  rowG, // DÍAS INASISTENCIA | TARDANZA | DÍAS LICENCIA
}

/// Columna horizontal dentro de una zona de 3 columnas
enum _Column { left, center, right }

// =============================================================================
// ZONA MAPPER — Clasifica texto por posición relativa
// =============================================================================

class BoletaZoneMapper {
  /// Límites Y (%) para cada zona
  static const _zoneYBounds = {
    BoletaZone.encabezado:       [0.0, 0.12],
    BoletaZone.datosPersonales:  [0.12, 0.55],
    BoletaZone.codigoModularIe:  [0.55, 0.60],
    BoletaZone.tablasConceptos:  [0.60, 0.78],
    BoletaZone.totalesLinea:     [0.78, 0.85],
    BoletaZone.totalesFooter:    [0.85, 0.92],
    BoletaZone.qrMensaje:       [0.92, 1.0],
  };

  /// Límites Y (%) dentro de datosPersonales para cada sub-fila
  /// Cada fila ocupa ~(55-12)/7 ≈ 6.1% del alto total
  /// Label + Value en cada fila = ~3% cada uno
  static const _dpRowYBounds = {
    _DatosRow.rowA: [0.12, 0.19],
    _DatosRow.rowB: [0.19, 0.25],
    _DatosRow.rowC: [0.25, 0.31],
    _DatosRow.rowD: [0.31, 0.37],
    _DatosRow.rowE: [0.37, 0.43],
    _DatosRow.rowF: [0.43, 0.49],
    _DatosRow.rowG: [0.49, 0.55],
  };

  /// Columnas X para la zona de datos personales
  static _Column _getColumn(double xPercent) {
    if (xPercent < 0.35) return _Column.left;
    if (xPercent < 0.65) return _Column.center;
    return _Column.right;
  }

  /// Clasifica un bloque de texto por su posición
  static BoletaZone _getZone(double yPercent) {
    for (final entry in _zoneYBounds.entries) {
      if (yPercent >= entry.value[0] && yPercent < entry.value[1]) {
        return entry.key;
      }
    }
    return BoletaZone.qrMensaje;
  }

  /// Sub-fila dentro de datosPersonales
  static _DatosRow? _getDatosRow(double yPercent) {
    for (final entry in _dpRowYBounds.entries) {
      if (yPercent >= entry.value[0] && yPercent < entry.value[1]) {
        return entry.key;
      }
    }
    return null;
  }

  // ===========================================================================
  // API PRINCIPAL — Extraer campos de un RecognizedText usando mapeo de zonas
  // ===========================================================================

  /// Extrae todos los campos detectados en un frame OCR.
  /// Retorna un mapa de campo → valor.
  static Map<String, String> extractFields(RecognizedText result) {
    final fields = <String, String>{};

    // Calcular bounds totales de la imagen
    final imgBounds = _computeImageBounds(result);
    if (imgBounds == null) return fields;

    final imgW = imgBounds.width;
    final imgH = imgBounds.height;
    final imgLeft = imgBounds.left;
    final imgTop = imgBounds.top;

    // Clasificar todos los bloques de texto por zona
    final zoneBlocks = <BoletaZone, List<_PositionedText>>{};
    for (final zone in BoletaZone.values) {
      zoneBlocks[zone] = [];
    }

    for (final block in result.blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isEmpty) continue;

        final cx = (line.boundingBox.center.dx - imgLeft) / imgW;
        final cy = (line.boundingBox.center.dy - imgTop) / imgH;
        final zone = _getZone(cy);

        zoneBlocks[zone]!.add(_PositionedText(
          text: text,
          xPercent: cx.clamp(0, 1),
          yPercent: cy.clamp(0, 1),
          left: (line.boundingBox.left - imgLeft) / imgW,
          top: (line.boundingBox.top - imgTop) / imgH,
          right: (line.boundingBox.right - imgLeft) / imgW,
          bottom: (line.boundingBox.bottom - imgTop) / imgH,
        ));
      }
    }

    // ── Zone 0: ENCABEZADO ──────────────────────────────────────────────
    _extractEncabezado(zoneBlocks[BoletaZone.encabezado]!, fields);

    // ── Zone 1: DATOS PERSONALES ────────────────────────────────────────
    _extractDatosPersonales(zoneBlocks[BoletaZone.datosPersonales]!, fields);

    // ── Zone 2: CÓDIGO MODULAR IE ───────────────────────────────────────
    _extractCodigoModularIe(zoneBlocks[BoletaZone.codigoModularIe]!, fields);

    // ── Zone 3: TABLAS INGRESOS / DESCUENTOS ────────────────────────────
    _extractTablas(zoneBlocks[BoletaZone.tablasConceptos]!, fields);

    // ── Zone 4: TOTALES LÍNEA ───────────────────────────────────────────
    _extractTotalesLinea(zoneBlocks[BoletaZone.totalesLinea]!, fields);

    // ── Zone 5: TOTALES FOOTER ──────────────────────────────────────────
    _extractTotalesFooter(zoneBlocks[BoletaZone.totalesFooter]!, fields);

    return fields;
  }

  // ===========================================================================
  // Extractores por zona
  // ===========================================================================

  static void _extractEncabezado(List<_PositionedText> blocks, Map<String, String> f) {
    for (final b in blocks) {
      final upper = b.text.toUpperCase();
      // Región (esquina superior derecha, primera línea)
      if (b.xPercent > 0.6 && b.yPercent < 0.04) {
        _setIfBetter(f, 'region', b.text);
      }
      // UGEL
      if (upper.contains('UGEL')) {
        _setIfBetter(f, 'ugel', b.text);
      }
      // RUC
      if (upper.contains('RUC')) {
        _setIfBetter(f, 'ruc_ugel', b.text.replaceAll(RegExp(r'[^0-9]'), ''));
      }
      // Período (MES - AÑO)
      final periodoMatch = RegExp(
        r'(ENERO|FEBRERO|MARZO|ABRIL|MAYO|JUNIO|JULIO|AGOSTO|SEPTIEMBRE|OCTUBRE|NOVIEMBRE|DICIEMBRE)\s*[-–]\s*(\d{4})',
        caseSensitive: false,
      ).firstMatch(upper);
      if (periodoMatch != null) {
        _setIfBetter(f, 'periodo', '${periodoMatch.group(1)}-${periodoMatch.group(2)}');
      }
      // Código modular secuencial (número largo en zona izquierda)
      if (b.xPercent < 0.4 && RegExp(r'\d{10,}').hasMatch(b.text)) {
        _setIfBetter(f, 'codigo_modular_secuencial', b.text.replaceAll(RegExp(r'[^0-9\-]'), ''));
      }
    }
  }

  static void _extractDatosPersonales(List<_PositionedText> blocks, Map<String, String> f) {
    // Organizar por sub-fila
    final rowTexts = <_DatosRow, List<_PositionedText>>{};
    for (final row in _DatosRow.values) {
      rowTexts[row] = [];
    }

    for (final b in blocks) {
      final row = _getDatosRow(b.yPercent);
      if (row != null) {
        rowTexts[row]!.add(b);
      }
    }

    // Para cada sub-fila, separar labels de values
    // El label está en la primera mitad vertical de la fila, el valor en la segunda
    for (final rowEntry in rowTexts.entries) {
      final row = rowEntry.key;
      final texts = rowEntry.value;
      if (texts.isEmpty) continue;

      // Separar por columna
      final left = texts.where((t) => _getColumn(t.xPercent) == _Column.left).toList();
      final center = texts.where((t) => _getColumn(t.xPercent) == _Column.center).toList();
      final right = texts.where((t) => _getColumn(t.xPercent) == _Column.right).toList();

      // Ordenar cada columna por Y (label arriba, value abajo)
      left.sort((a, b) => a.yPercent.compareTo(b.yPercent));
      center.sort((a, b) => a.yPercent.compareTo(b.yPercent));
      right.sort((a, b) => a.yPercent.compareTo(b.yPercent));

      // Extraer values (el último texto en cada columna es generalmente el valor)
      switch (row) {
        case _DatosRow.rowA:
          _extractValueFromColumn(left, 'APELLIDOS', 'apellidos', f);
          _extractValueFromColumn(center, 'NOMBRES', 'nombres', f);
          _extractValueFromColumn(right, 'D.N.I', 'dni', f);
          break;
        case _DatosRow.rowB:
          _extractValueFromColumn(left, 'CENTRO', 'centro_trabajo', f);
          _extractValueFromColumn(center, 'CARGO', 'cargo', f);
          _extractValueFromColumn(right, 'TIPO SERVIDOR', 'tipo_servidor', f);
          break;
        case _DatosRow.rowC:
          _extractValueFromColumn(left, 'RÉGIMEN', 'regimen_laboral', f);
          _extractValueFromColumn(center, 'VÍNCULO', 'vinculo_laboral', f);
          _extractValueFromColumn(right, 'ENTIDAD', 'entidad_bancaria', f);
          break;
        case _DatosRow.rowD:
          _extractValueFromColumn(left, 'LEYENDA', 'leyenda_permanente', f);
          _extractValueFromColumn(center, 'DOC', 'doc_referencia', f);
          _extractValueFromColumn(right, 'RÉGIMEN PENSION', 'regimen_pensionario', f);
          break;
        case _DatosRow.rowE:
          _extractValueFromColumn(left, 'JORNADA', 'jornada_laboral', f);
          _extractValueFromColumn(center, 'DÍAS', 'dias_mensual', f);
          _extractValueFromColumn(right, 'NIVEL MAG', 'nivel_magisterial', f);
          break;
        case _DatosRow.rowF:
          _extractValueFromColumn(left, 'SITUACIÓN', 'situacion', f);
          _extractValueFromColumn(center, 'NIVEL EDUC', 'nivel_educativo', f);
          _extractValueFromColumn(right, 'CÓDIGO PLAZA', 'codigo_plaza_nexus', f);
          break;
        case _DatosRow.rowG:
          _extractValueFromColumn(left, 'DÍAS DE INAS', 'dias_inasistencia', f);
          _extractValueFromColumn(center, 'TARDANZA', 'tardanza', f);
          _extractValueFromColumn(right, 'DÍAS DE LIC', 'dias_licencia', f);
          break;
      }
    }

    // Tipo de planilla (primera fila, extremo derecho)
    for (final b in blocks) {
      if (b.xPercent > 0.5 && b.yPercent < 0.15) {
        if (b.text.toUpperCase().contains('ACTIVO') || b.text.toUpperCase().contains('PLANILLA')) {
          _setIfBetter(f, 'tipo_planilla', b.text);
        }
      }
    }
  }

  static void _extractCodigoModularIe(List<_PositionedText> blocks, Map<String, String> f) {
    for (final b in blocks) {
      final text = b.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (text.length >= 6) {
        _setIfBetter(f, 'codigo_modular_ie', text);
      }
    }
  }

  static void _extractTablas(List<_PositionedText> blocks, Map<String, String> f) {
    // Separar izquierda (INGRESOS) y derecha (DESCUENTOS)
    final leftBlocks = blocks.where((b) => b.xPercent < 0.5).toList();
    final rightBlocks = blocks.where((b) => b.xPercent >= 0.5).toList();

    // Extraer conceptos
    final ingresos = _extractConceptosMonto(leftBlocks);
    final descuentos = _extractConceptosMonto(rightBlocks);

    if (ingresos.isNotEmpty) {
      f['ingresos_json'] = ingresos.map((c) => '${c.concepto}|${c.monto}|${c.tipo.name}').join(';;');
    }
    if (descuentos.isNotEmpty) {
      f['descuentos_json'] = descuentos.map((c) => '${c.concepto}|${c.monto}|${c.tipo.name}').join(';;');
    }
  }

  static void _extractTotalesLinea(List<_PositionedText> blocks, Map<String, String> f) {
    for (final b in blocks) {
      final norm = BoletaNormalizer.normalizeLine(b.text);
      final upper = norm.toUpperCase();
      if (upper.contains('TOTAL INGRESOS') || upper.contains('TOTAL INGRESO')) {
        final m = _extractMontoFromText(norm);
        if (m != null) _setIfBetter(f, 'total_ingresos', m.toStringAsFixed(2));
      }
      if (upper.contains('TOTAL DESCUENTOS') || upper.contains('TOTAL DESCUENTO')) {
        final m = _extractMontoFromText(norm);
        if (m != null) _setIfBetter(f, 'total_descuentos', m.toStringAsFixed(2));
      }
    }

    // Fallback: si no encontramos en la misma línea, buscar montos sueltos
    if (!f.containsKey('total_ingresos') || !f.containsKey('total_descuentos')) {
      final sorted = blocks.toList()..sort((a, b) => a.xPercent.compareTo(b.xPercent));
      for (final b in sorted) {
        final m = _extractMontoFromText(BoletaNormalizer.normalizeLine(b.text));
        if (m == null || m <= 0) continue;
        if (b.xPercent < 0.5 && !f.containsKey('total_ingresos')) {
          f['total_ingresos'] = m.toStringAsFixed(2);
        } else if (b.xPercent >= 0.5 && !f.containsKey('total_descuentos')) {
          f['total_descuentos'] = m.toStringAsFixed(2);
        }
      }
    }
  }

  static void _extractTotalesFooter(List<_PositionedText> blocks, Map<String, String> f) {
    for (final b in blocks) {
      final norm = BoletaNormalizer.normalizeLine(b.text);
      final upper = norm.toUpperCase();
      if (upper.contains('TOTAL') && upper.contains('LÍQUIDO') ||
          upper.contains('TOTAL') && upper.contains('LIQUIDO')) {
        final m = _extractMontoFromText(norm);
        if (m != null) _setIfBetter(f, 'total_liquido', m.toStringAsFixed(2));
      }
      if (upper.contains('AFECTO') && upper.contains('CARGAS')) {
        final m = _extractMontoFromText(norm);
        if (m != null) _setIfBetter(f, 'afecto_cargas', m.toStringAsFixed(2));
      }
    }

    // Fallback posicional
    if (!f.containsKey('total_liquido') || !f.containsKey('afecto_cargas')) {
      final sorted = blocks.toList()..sort((a, b) => a.xPercent.compareTo(b.xPercent));
      for (final b in sorted) {
        final m = _extractMontoFromText(BoletaNormalizer.normalizeLine(b.text));
        if (m == null || m <= 0) continue;
        if (b.xPercent < 0.5 && !f.containsKey('total_liquido')) {
          f['total_liquido'] = m.toStringAsFixed(2);
        } else if (b.xPercent >= 0.5 && !f.containsKey('afecto_cargas')) {
          f['afecto_cargas'] = m.toStringAsFixed(2);
        }
      }
    }
  }

  // ===========================================================================
  // Helpers
  // ===========================================================================

  /// Extrae el valor de una columna de texto, descartando los labels
  static void _extractValueFromColumn(
    List<_PositionedText> columnTexts,
    String labelPrefix,
    String fieldKey,
    Map<String, String> f,
  ) {
    if (columnTexts.isEmpty) return;

    // Buscar textos que NO sean labels
    final values = <_PositionedText>[];
    for (final t in columnTexts) {
      final upper = t.text.toUpperCase().trim();
      // Saltear si es un label conocido
      if (_isLabel(upper)) continue;
      // Saltear si es vacío o muy corto
      if (upper.length < 1) continue;
      values.add(t);
    }

    if (values.isEmpty) return;

    // Tomar el valor más bajo (más abajo en Y = más probablemente el valor)
    values.sort((a, b) => b.yPercent.compareTo(a.yPercent));
    final bestValue = values.first.text.trim();

    if (bestValue.isNotEmpty) {
      // Para DNI, limpiar y validar
      if (fieldKey == 'dni') {
        final clean = bestValue.replaceAll(RegExp(r'[^0-9]'), '');
        if (clean.length == 8) {
          _setIfBetter(f, fieldKey, clean);
        }
      } else {
        _setIfBetter(f, fieldKey, bestValue);
      }
    }
  }

  /// Extrae conceptos + montos de una lista de bloques (una columna de la tabla)
  static List<ConceptoMonto> _extractConceptosMonto(List<_PositionedText> blocks) {
    final result = <ConceptoMonto>[];
    final sorted = blocks.toList()..sort((a, b) => a.yPercent.compareTo(b.yPercent));

    // Saltear headers (INGRESOS, DESCUENTOS, CONCEPTO, MONTO)
    final dataBlocks = sorted.where((b) {
      final upper = b.text.toUpperCase().trim();
      return !upper.startsWith('INGRESO') &&
             !upper.startsWith('DESCUENTO') &&
             upper != 'CONCEPTO' &&
             upper != 'MONTO';
    }).toList();

    final montoRx = RegExp(r'S[/\\]\s*[\d,\.]+');

    for (final b in dataBlocks) {
      final norm = BoletaNormalizer.normalizeLine(b.text);
      final match = montoRx.firstMatch(norm);
      if (match == null) continue;

      final monto = BoletaNormalizer.parseMonto(match.group(0)!);
      if (monto == null || monto <= 0) continue;

      final concepto = norm.replaceAll(match.group(0)!, '').trim();
      if (concepto.isEmpty) continue;

      result.add(ConceptoMonto(
        codigo: concepto,
        concepto: concepto,
        monto: monto,
        tipo: _clasificarDescuento(concepto),
      ));
    }

    return result;
  }

  /// Extrae un monto S/xxxx.xx de un texto
  static double? _extractMontoFromText(String text) {
    final match = RegExp(r'S[/\\]\s*[\d,\.]+').firstMatch(text);
    if (match == null) return null;
    return BoletaNormalizer.parseMonto(match.group(0)!);
  }

  /// Solo actualiza si no existe o si el nuevo valor es más largo
  static void _setIfBetter(Map<String, String> f, String key, String value) {
    final current = f[key];
    if (current == null || value.length > current.length) {
      f[key] = value;
    }
  }

  /// Detecta si un texto es un label (encabezado de celda)
  static bool _isLabel(String upper) {
    const labels = [
      'DATOS PERSONALES', 'TIPO DE PLANILLA',
      'APELLIDOS', 'APELLIDO', 'NOMBRES', 'NOMBRE', 'D.N.I', 'DNI',
      'CENTRO DE TRABAJO', 'CARGO', 'TIPO SERVIDOR', 'TIPO DE SERVIDOR',
      'RÉGIMEN LABORAL', 'REGIMEN LABORAL', 'VÍNCULO LABORAL', 'VINCULO LABORAL',
      'ENTIDAD BANCARIA',
      'LEYENDA PERMANENTE', 'DOC. DE REFERENCIA', 'DOC DE REFERENCIA',
      'RÉGIMEN PENSIONARIO', 'REGIMEN PENSIONARIO',
      'JORNADA LABORAL', 'DÍAS/MENSUAL', 'DIAS/MENSUAL', 'DÍAS MENSUAL',
      'NIVEL MAGISTERIAL',
      'SITUACIÓN', 'SITUACION', 'NIVEL EDUCATIVO', 'CÓDIGO PLAZA NEXUS',
      'CODIGO PLAZA NEXUS',
      'DÍAS DE INASISTENCIA', 'DIAS DE INASISTENCIA', 'TARDANZA',
      'DÍAS DE LICENCIA', 'DIAS DE LICENCIA',
      'CÓDIGO MODULAR IE', 'CODIGO MODULAR IE',
      'INGRESOS', 'DESCUENTOS', 'CONCEPTO', 'MONTO',
      'TOTAL INGRESOS', 'TOTAL DESCUENTOS',
      'TOTAL LÍQUIDO', 'TOTAL LIQUIDO', 'AFECTO A CARGAS SOCIALES',
    ];
    return labels.any((l) => upper.startsWith(l) || upper == l);
  }

  /// Clasificación de descuentos
  static TipoDescuento _clasificarDescuento(String codigo) {
    final upper = codigo.toUpperCase();
    if (upper.contains('AFP') || upper.contains('SNP') ||
        upper.contains('25897') || upper.contains('19990') ||
        upper.contains('DLL9990') || upper.contains('D.L.')) {
      return TipoDescuento.pension;
    }
    if (upper.contains('MULTIPLESCB') || upper.contains('MULTIPLES CB') ||
        upper.contains('MULTIPLE CB')) {
      return TipoDescuento.cooperativaCB;
    }
    if (upper.contains('COOP') || upper.contains('LTDA') ||
        upper.contains('MULT CULTU') || upper.contains('SERV MULT')) {
      return TipoDescuento.cooperativaExterna;
    }
    return TipoDescuento.otro;
  }

  /// Calcula el bounding box total del texto reconocido
  static _ImageBounds? _computeImageBounds(RecognizedText result) {
    if (result.blocks.isEmpty) return null;
    double minX = double.infinity, minY = double.infinity;
    double maxX = 0, maxY = 0;
    for (final block in result.blocks) {
      if (block.boundingBox.left < minX) minX = block.boundingBox.left;
      if (block.boundingBox.top < minY) minY = block.boundingBox.top;
      if (block.boundingBox.right > maxX) maxX = block.boundingBox.right;
      if (block.boundingBox.bottom > maxY) maxY = block.boundingBox.bottom;
    }
    final w = maxX - minX;
    final h = maxY - minY;
    if (w <= 0 || h <= 0) return null;
    return _ImageBounds(left: minX, top: minY, width: w, height: h);
  }
}

// =============================================================================
// Tipos internos
// =============================================================================

class _PositionedText {
  final String text;
  final double xPercent; // centro X normalizado 0..1
  final double yPercent; // centro Y normalizado 0..1
  final double left, top, right, bottom;

  _PositionedText({
    required this.text,
    required this.xPercent,
    required this.yPercent,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });
}

class _ImageBounds {
  final double left, top, width, height;
  _ImageBounds({required this.left, required this.top, required this.width, required this.height});
}
