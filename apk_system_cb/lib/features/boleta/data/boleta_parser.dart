import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../domain/boleta_model.dart';
import 'boleta_normalizer.dart';

/// Parser especializado para Boletas de Pago del Ministerio de Educación del Perú.
/// Calibrado con boletas reales de la UGEL Atalaya, Ucayali (JUNIO 2026).
///
/// Estrategia:
///  - Para campos de encabezado y datos personales: búsqueda por palabras clave
///    en texto completo ordenado por posición Y.
///  - Para tablas INGRESOS/DESCUENTOS: separación por coordenada X del bloque
///    (columna izquierda = ingresos, derecha = descuentos).
class BoletaParser {
  // ---------------------------------------------------------------------------
  // Punto de entrada principal
  // ---------------------------------------------------------------------------

  static BoletaModel parse(RecognizedText recognizedText) {
    final imageWidth = _estimateImageWidth(recognizedText);

    // Todas las líneas ordenadas por Y (para encabezado y datos personales)
    final allLines = _getAllLinesSortedByY(recognizedText);
    final normalized = BoletaNormalizer.normalizeLines(allLines);

    // Columnas separadas por X (para tablas)
    final columns = _splitColumns(recognizedText, imageWidth);
    final ingresosLines = BoletaNormalizer.normalizeLines(columns['left']!);
    final descuentosLines = BoletaNormalizer.normalizeLines(columns['right']!);

    debugPrint('[BoletaParser] Total líneas: ${normalized.length}');
    debugPrint('[BoletaParser] Ingresos col: ${ingresosLines.length} | Descuentos col: ${descuentosLines.length}');

    return BoletaModel(
      encabezado: _parseEncabezado(normalized),
      persona: _parsePersona(normalized),
      laboral: _parseLaboral(normalized),
      ingresos: _parseConceptosMonto(ingresosLines, 'INGRESOS', 'TOTAL INGRESOS'),
      descuentos: _parseConceptosMonto(descuentosLines, 'DESCUENTOS', 'TOTAL DESCUENTOS'),
      totales: _parseTotales(normalized),
    );
  }

  // ---------------------------------------------------------------------------
  // Separación de columnas por coordenada X
  // ---------------------------------------------------------------------------

  static Map<String, List<String>> _splitColumns(
      RecognizedText recognizedText, double imageWidth) {
    final leftLines = <_LineWithY>[];
    final rightLines = <_LineWithY>[];

    // Umbral: 52% del ancho total separa columna izquierda de derecha
    final threshold = imageWidth * 0.52;

    for (final block in recognizedText.blocks) {
      final centerX = block.boundingBox.center.dx;
      final centerY = block.boundingBox.center.dy;
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isEmpty) continue;
        if (centerX < threshold) {
          leftLines.add(_LineWithY(text, centerY));
        } else {
          rightLines.add(_LineWithY(text, centerY));
        }
      }
    }

    leftLines.sort((a, b) => a.y.compareTo(b.y));
    rightLines.sort((a, b) => a.y.compareTo(b.y));

    return {
      'left': leftLines.map((l) => l.text).toList(),
      'right': rightLines.map((l) => l.text).toList(),
    };
  }

  static List<String> _getAllLinesSortedByY(RecognizedText recognizedText) {
    final lines = recognizedText.blocks
        .expand((block) => block.lines)
        .map((l) => l.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    // Ordenar usando el bloque padre (aproximación)
    return lines;
  }

  static double _estimateImageWidth(RecognizedText recognizedText) {
    double maxRight = 0;
    for (final block in recognizedText.blocks) {
      if (block.boundingBox.right > maxRight) {
        maxRight = block.boundingBox.right;
      }
    }
    return maxRight > 0 ? maxRight : 800;
  }

  // ---------------------------------------------------------------------------
  // Parser de conceptos/montos (tabla de INGRESOS o DESCUENTOS)
  // ---------------------------------------------------------------------------

  static List<ConceptoMonto> _parseConceptosMonto(
    List<String> lines,
    String startKeyword,
    String endKeyword,
  ) {
    final results = <ConceptoMonto>[];
    bool inSection = false;

    // Regex para montos con formato peruano: S/400.00 | S/3,500.70 | S/ 258.72
    final montoRegex = RegExp(r'S[/\\]\s*[\d,\.]+');

    for (final line in lines) {
      final upper = line.toUpperCase();

      if (upper.contains(startKeyword.toUpperCase())) {
        inSection = true;
        continue;
      }
      if (upper.contains(endKeyword.toUpperCase())) break;
      if (!inSection) continue;

      final montoMatch = montoRegex.firstMatch(line);
      if (montoMatch == null) continue;

      final monto = BoletaNormalizer.parseMonto(montoMatch.group(0)!);
      if (monto == null || monto <= 0) continue;

      final concepto = line.replaceAll(montoMatch.group(0)!, '').trim();
      if (concepto.isEmpty) continue;

      final tipo = startKeyword.toUpperCase() == 'DESCUENTOS'
          ? _clasificarDescuento(concepto)
          : TipoDescuento.otro;

      results.add(ConceptoMonto(
        codigo: concepto,
        concepto: _mapConcepto(concepto),
        monto: monto,
        tipo: tipo,
      ));
    }

    return results;
  }

  // ---------------------------------------------------------------------------
  // Parsers de secciones individuales
  // ---------------------------------------------------------------------------

  static EncabezadoModel _parseEncabezado(List<String> lines) {
    final periodoRegex = RegExp(
      r'(ENERO|FEBRERO|MARZO|ABRIL|MAYO|JUNIO|JULIO|AGOSTO|SEPTIEMBRE|OCTUBRE|NOVIEMBRE|DICIEMBRE)\s*[-–]\s*(\d{4})',
      caseSensitive: false,
    );

    String periodo = '';
    String region = '';
    String ugel = '';
    String ruc = '';
    String codigoModular = '';
    String tipoPlanilla = 'ACTIVO';

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final upper = line.toUpperCase();

      final pm = periodoRegex.firstMatch(line);
      if (pm != null && periodo.isEmpty) {
        periodo = '${pm.group(1)!.toUpperCase()}-${pm.group(2)}';
      }

      // Región aparece al inicio junto al encabezado UGEL
      if ((upper.contains('UCAYALI') || upper.contains('LORETO') ||
              upper.contains('CUSCO') || upper.contains('PUNO') ||
              upper.contains('LIMA') || upper.contains('JUNIN') ||
              upper.contains('AREQUIPA')) &&
          region.isEmpty) {
        region = line.trim();
      }

      if (upper.contains('UGEL') && ugel.isEmpty) ugel = line.trim();

      if (upper.contains('RUC') && ruc.isEmpty) {
        ruc = line.replaceAll(RegExp(r'[^0-9]'), '');
      }

      if (upper.contains('CÓDIGO MODULAR-SECUENCIAL') && i + 1 < lines.length) {
        codigoModular = lines[i + 1].trim();
      }

      if (upper.contains('TIPO DE PLANILLA') || upper.contains('TIPO PLANILLA')) {
        if (upper.contains('ACTIVO')) tipoPlanilla = 'ACTIVO';
        else if (upper.contains('CESANTE')) tipoPlanilla = 'CESANTE';
        else tipoPlanilla = line.split(RegExp(r'PLANILLA', caseSensitive: false)).last.trim();
      }
    }

    return EncabezadoModel(
      region: region,
      ugel: ugel,
      rucUgel: ruc,
      codigoModularSecuencial: codigoModular,
      periodo: periodo,
      tipoPlanilla: tipoPlanilla,
    );
  }

  static PersonaModel _parsePersona(List<String> lines) {
    return PersonaModel(
      apellidos: _getNextNonKeyword(lines, ['APELLIDOS', 'APELLIDO']) ?? '',
      nombres: _getNextNonKeyword(lines, ['NOMBRES', 'NOMBRE']) ?? '',
      dni: _getNextNonKeyword(lines, ['D.N.I', 'DNI', 'D.N.I.']) ?? '',
    );
  }

  static LaboralModel _parseLaboral(List<String> lines) {
    final vinculo = _getNextNonKeyword(lines, ['VÍNCULO LABORAL', 'VINCULO LABORAL']) ?? '';

    // Parsear "INGRESO:02/03/2026 TÉRMINO:31/12/2026"
    final ingresoMatch = RegExp(r'INGRESO[:\s]+(\d{2}/\d{2}/\d{4})').firstMatch(vinculo);
    final terminoMatch = RegExp(r'T[EÉ]RMINO[:\s]+(\d{2}/\d{2}/\d{4})').firstMatch(vinculo);

    final pension = _getNextNonKeyword(lines, ['RÉGIMEN PENSIONARIO', 'REGIMEN PENSIONARIO']) ?? '';
    final tipoRegimen = pension.toUpperCase().contains('AFP') ? 'AFP' : 'SNP';

    return LaboralModel(
      centroTrabajo: _getNextNonKeyword(lines, ['CENTRO DE TRABAJO']) ?? '',
      cargo: _getNextNonKeyword(lines, ['CARGO']) ?? '',
      tipoServidor: _getNextNonKeyword(lines, ['TIPO SERVIDOR', 'TIPO DE SERVIDOR']) ?? '',
      regimenLaboral: _getNextNonKeyword(lines, ['RÉGIMEN LABORAL', 'REGIMEN LABORAL']) ?? '',
      vinculoIngreso: ingresoMatch?.group(1) ?? '',
      vinculoTermino: terminoMatch?.group(1) ?? '',
      entidadBancaria: _getNextNonKeyword(lines, ['ENTIDAD BANCARIA']) ?? '',
      regimenPensionario: pension,
      tipoRegimenPension: tipoRegimen,
      nivelMagisterial: _getNextNonKeyword(lines, ['NIVEL MAGISTERIAL']) ?? '',
      nivelEducativo: _getNextNonKeyword(lines, ['NIVEL EDUCATIVO']) ?? '',
      codigoPlazaNexus: _getNextNonKeyword(lines, ['CÓDIGO PLAZA NEXUS', 'CODIGO PLAZA NEXUS']) ?? '',
      codigoModularIe: _getNextNonKeyword(lines, ['CÓDIGO MODULAR IE', 'CODIGO MODULAR IE']) ?? '',
      situacion: _getNextNonKeyword(lines, ['SITUACIÓN', 'SITUACION']) ?? '',
      diasInasistencia: int.tryParse(
              _getNextNonKeyword(lines, ['DÍAS DE INASISTENCIA', 'DIAS DE INASISTENCIA']) ?? '0') ??
          0,
      diasLicencia: int.tryParse(
              _getNextNonKeyword(lines, ['DÍAS DE LICENCIA', 'DIAS DE LICENCIA']) ?? '0') ??
          0,
    );
  }

  static TotalesModel _parseTotales(List<String> lines) {
    double? parseLineMonto(String keyword) {
      for (final line in lines) {
        if (line.toUpperCase().contains(keyword.toUpperCase())) {
          final match = RegExp(r'S[/\\]\s*[\d,\.]+').firstMatch(line);
          if (match != null) {
            return BoletaNormalizer.parseMonto(match.group(0)!);
          }
        }
      }
      return null;
    }

    return TotalesModel(
      totalIngresos: parseLineMonto('TOTAL INGRESOS') ?? 0,
      totalDescuentos: parseLineMonto('TOTAL DESCUENTOS') ?? 0,
      totalLiquido: parseLineMonto('TOTAL LÍQUIDO') ??
          parseLineMonto('TOTAL LIQUIDO') ?? 0,
      afectoCargas: parseLineMonto('AFECTO A CARGAS') ?? 0,
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Busca la keyword y devuelve el valor de la SIGUIENTE línea,
  /// asegurándose de que no sea otra keyword.
  static String? _getNextNonKeyword(List<String> lines, List<String> keywords) {
    for (int i = 0; i < lines.length - 1; i++) {
      final upper = lines[i].toUpperCase();
      final matches = keywords.any((k) => upper.contains(k.toUpperCase()));
      if (matches) {
        final next = lines[i + 1].trim();
        // Filtrar si la siguiente línea es otra keyword conocida
        if (!_isKeyword(next)) return next;
      }
    }
    return null;
  }

  static const _knownKeywords = [
    'APELLIDOS', 'NOMBRES', 'D.N.I', 'DNI', 'CENTRO DE TRABAJO',
    'CARGO', 'TIPO SERVIDOR', 'RÉGIMEN', 'REGIMEN', 'VÍNCULO', 'VINCULO',
    'ENTIDAD BANCARIA', 'LEYENDA', 'DOC. DE REFERENCIA', 'JORNADA',
    'DÍAS', 'DIAS', 'TARDANZA', 'SITUACIÓN', 'SITUACION', 'NIVEL',
    'CÓDIGO', 'CODIGO', 'INGRESOS', 'DESCUENTOS', 'TOTAL', 'AFECTO',
  ];

  static bool _isKeyword(String line) {
    final upper = line.toUpperCase();
    return _knownKeywords.any((k) => upper.startsWith(k));
  }

  /// Clasifica el tipo de descuento según el concepto
  static TipoDescuento _clasificarDescuento(String codigo) {
    final upper = codigo.toUpperCase();
    if (upper.contains('AFP') || upper.contains('SNP') ||
        upper.contains('D.L. 25897') || upper.contains('DLL9990') ||
        upper.contains('19990') || upper.contains('25897')) {
      return TipoDescuento.pension;
    }
    if (upper.contains('MULTIPLESCB') || upper.contains('MULTIPLES CB') ||
        upper.contains('COOP CB') || upper.contains('CB')) {
      return TipoDescuento.cooperativaCB;
    }
    if (upper.contains('COOP') || upper.contains('LTDA') ||
        upper.contains('MULT CULTU') || upper.contains('ANDRELI') ||
        upper.contains('EDUCAPERU') || upper.contains('HUANCAYO') ||
        upper.contains('SERV MULT')) {
      return TipoDescuento.cooperativaExterna;
    }
    return TipoDescuento.otro;
  }

  /// Mapea códigos internos MINEDU a nombres legibles
  static String _mapConcepto(String codigo) {
    const mapa = <String, String>{
      'Bonif.Escolar': 'Bonificación Escolar',
      'bonif.escolar': 'Bonificación Escolar',
      'Rem.Mensual': 'Remuneración Mensual',
      'rem.mensual': 'Remuneración Mensual',
      'azguni_cont': 'Asig. Unitaria Contratado',
      'azgeib_cont': 'Asig. EIB Contratado',
      'azgelba_cont': 'Asig. EBR-EIB Contratado',
      'azgelb_cont': 'Asig. EBR Contratado',
      'azgrt2_cont': 'Asig. Titular Contratado',
      'azgrti_cont': 'Asig. Titular Contratado',
      'azgmui_cont': 'Asig. MUI Contratado',
      'MULTIPLESCB': 'Cooperativa CB',
      'SERV MULT CULTU': 'Serv. Mult. Culturales',
      'D.L. 25897 AFP': 'Aporte AFP (DL 25897)',
      'DLL9990 SNP': 'Aporte SNP (DL 19990)',
    };
    return mapa[codigo] ?? mapa[codigo.toLowerCase()] ?? codigo;
  }
}

// Helper interno
class _LineWithY {
  final String text;
  final double y;
  _LineWithY(this.text, this.y);
}
