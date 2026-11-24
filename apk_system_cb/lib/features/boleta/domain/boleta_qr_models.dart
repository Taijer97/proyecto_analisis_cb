import 'package:flutter/foundation.dart';
import 'boleta_model.dart';

class BoletaConcepto {
  final String concepto;
  final double monto;

  BoletaConcepto({
    required this.concepto,
    required this.monto,
  });

  factory BoletaConcepto.fromJson(Map<String, dynamic> json) {
    return BoletaConcepto(
      concepto: _cleanText(json['concepto']),
      monto: _toDouble(json['monto']),
    );
  }

  Map<String, dynamic> toJson() => {
        'concepto': concepto,
        'monto': monto,
      };

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  static String _cleanText(dynamic val) {
    if (val == null) return '';
    return val
        .toString()
        .replaceAll(RegExp(r'\(cid:\d+\)'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class BoletaDatos {
  final String region;
  final String ugel;
  final String ruc;
  final String periodo;
  final String titulo;
  final String codigoBoleta;
  final String tipoPlanilla;
  final String apellidos;
  final String nombres;
  final String dni;
  final String centroTrabajo;
  final String cargo;
  final String tipoServidor;
  final String entidadBancaria;
  final String regimenLey;
  final String situacion;
  final String codigoPlanilla;
  final String numeroCuenta;

  final List<BoletaConcepto> ingresos;
  final List<BoletaConcepto> descuentos;

  final double totalIngresos;
  final double totalDescuentos;
  final double netoPagar;
  final double afectoCargasSociales;

  BoletaDatos({
    required this.region,
    required this.ugel,
    required this.ruc,
    required this.periodo,
    required this.titulo,
    required this.codigoBoleta,
    required this.tipoPlanilla,
    required this.apellidos,
    required this.nombres,
    required this.dni,
    required this.centroTrabajo,
    required this.cargo,
    required this.tipoServidor,
    required this.entidadBancaria,
    required this.regimenLey,
    required this.situacion,
    required this.codigoPlanilla,
    required this.numeroCuenta,
    required this.ingresos,
    required this.descuentos,
    required this.totalIngresos,
    required this.totalDescuentos,
    required this.netoPagar,
    required this.afectoCargasSociales,
  });

  factory BoletaDatos.fromJson(Map<String, dynamic> json) {
    final List ingList = json['ingresos'] as List? ?? [];
    final List descList = json['descuentos'] as List? ?? [];

    return BoletaDatos(
      region: BoletaConcepto._cleanText(json['region']),
      ugel: BoletaConcepto._cleanText(json['ugel']),
      ruc: BoletaConcepto._cleanText(json['ruc']),
      periodo: BoletaConcepto._cleanText(json['periodo']),
      titulo: BoletaConcepto._cleanText(json['titulo']),
      codigoBoleta: BoletaConcepto._cleanText(json['codigo_boleta']),
      tipoPlanilla: BoletaConcepto._cleanText(json['tipo_planilla']),
      apellidos: BoletaConcepto._cleanText(json['apellidos']),
      nombres: BoletaConcepto._cleanText(json['nombres']),
      dni: BoletaConcepto._cleanText(json['dni']),
      centroTrabajo: BoletaConcepto._cleanText(json['centro_trabajo']),
      cargo: BoletaConcepto._cleanText(json['cargo']),
      tipoServidor: BoletaConcepto._cleanText(json['tipo_servidor']),
      entidadBancaria: BoletaConcepto._cleanText(json['entidad_bancaria']),
      regimenLey: BoletaConcepto._cleanText(json['regimen_ley']),
      situacion: BoletaConcepto._cleanText(json['situacion']),
      codigoPlanilla: BoletaConcepto._cleanText(json['codigo_planilla']),
      numeroCuenta: BoletaConcepto._cleanText(json['numero_cuenta']),
      ingresos: ingList.map((i) => BoletaConcepto.fromJson(i)).toList(),
      descuentos: descList.map((d) => BoletaConcepto.fromJson(d)).toList(),
      totalIngresos: _toDouble(json['total_ingresos']),
      totalDescuentos: _toDouble(json['total_descuentos']),
      netoPagar: _toDouble(json['neto_pagar']),
      afectoCargasSociales: _toDouble(json['afecto_cargas_sociales']),
    );
  }

  Map<String, dynamic> toJson() => {
        'region': region,
        'ugel': ugel,
        'ruc': ruc,
        'periodo': periodo,
        'titulo': titulo,
        'codigo_boleta': codigoBoleta,
        'tipo_planilla': tipoPlanilla,
        'apellidos': apellidos,
        'nombres': nombres,
        'dni': dni,
        'centro_trabajo': centroTrabajo,
        'cargo': cargo,
        'tipo_servidor': tipoServidor,
        'entidad_bancaria': entidadBancaria,
        'regimen_ley': regimenLey,
        'situacion': situacion,
        'codigo_planilla': codigoPlanilla,
        'numero_cuenta': numeroCuenta,
        'ingresos': ingresos.map((i) => i.toJson()).toList(),
        'descuentos': descuentos.map((d) => d.toJson()).toList(),
        'total_ingresos': totalIngresos,
        'total_descuentos': totalDescuentos,
        'neto_pagar': netoPagar,
        'afecto_cargas_sociales': afectoCargasSociales,
      };

  String get nombreCompleto => '$nombres $apellidos'.trim();

  BoletaModel toBoletaModel() {
    return BoletaModel(
      encabezado: EncabezadoModel(
        region: region,
        ugel: ugel,
        rucUgel: ruc,
        codigoModularSecuencial: '',
        periodo: periodo,
        tipoPlanilla: tipoPlanilla,
      ),
      persona: PersonaModel(
        apellidos: apellidos,
        nombres: nombres,
        dni: dni,
      ),
      laboral: LaboralModel(
        centroTrabajo: centroTrabajo,
        cargo: cargo,
        tipoServidor: tipoServidor,
        regimenLaboral: regimenLey,
        vinculoIngreso: '',
        vinculoTermino: '',
        entidadBancaria: entidadBancaria,
        regimenPensionario: '',
        tipoRegimenPension: '',
        nivelMagisterial: '',
        nivelEducativo: '',
        codigoPlazaNexus: '',
        codigoModularIe: '',
        situacion: situacion,
      ),
      ingresos: ingresos.map((i) => ConceptoMonto(codigo: '', concepto: i.concepto, monto: i.monto)).toList(),
      descuentos: descuentos.map((d) => ConceptoMonto(codigo: '', concepto: d.concepto, monto: d.monto)).toList(),
      totales: TotalesModel(
        totalIngresos: totalIngresos,
        totalDescuentos: totalDescuentos,
        totalLiquido: netoPagar,
        afectoCargas: afectoCargasSociales,
      ),
    );
  }

  /// Calcula el monto de ingresos no afectos rastreando conceptos con "Bonif.", "Grat.", "Escolar", "Aguinaldo"
  double get montoNoAfecto {
    double total = 0.0;
    for (final ing in ingresos) {
      final cLower = ing.concepto.toLowerCase();
      if (cLower.contains('bonif') ||
          cLower.contains('grat') ||
          cLower.contains('escolar') ||
          cLower.contains('aguinaldo')) {
        total += ing.monto;
      }
    }
    return total;
  }

  /// Calcula el descuento de nuestra entidad Cooperativa CB ("MULTIPLESCB", "COOPMULT")
  double get descuentoCb {
    double total = 0.0;
    for (final desc in descuentos) {
      final cLower = desc.concepto.toLowerCase();
      if (cLower.contains('multiplescb') ||
          cLower.contains('cooperativacb') ||
          cLower.contains('coopmult') ||
          cLower == 'cb') {
        total += desc.monto;
      }
    }
    return total;
  }

  /// Verifica si la boleta tiene 2 meses o más de antigüedad
  bool get esAntigua {
    if (periodo.isEmpty) return false;

    final Map<String, int> meses = {
      'ENERO': 1,
      'FEBRERO': 2,
      'MARZO': 3,
      'ABRIL': 4,
      'MAYO': 5,
      'JUNIO': 6,
      'JULIO': 7,
      'AGOSTO': 8,
      'SETIEMBRE': 9,
      'SEPTIEMBRE': 9,
      'OCTUBRE': 10,
      'NOVIEMBRE': 11,
      'DICIEMBRE': 12,
    };

    try {
      final parts = periodo.trim().split(RegExp(r'[\s\-]+'));
      if (parts.length >= 2) {
        final mesName = parts[0].toUpperCase();
        final year = int.tryParse(parts[1]) ?? DateTime.now().year;
        final mesNum = meses[mesName] ?? 1;

        final now = DateTime.now();
        final int mesDiff = (now.year - year) * 12 + (now.month - mesNum);
        return mesDiff >= 2;
      }
    } catch (e) {
      debugPrint('Error parseando periodo de boleta: $e');
    }
    return false;
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }
}

class BoletaQrResponse {
  final bool success;
  final String? pdfBase64;
  final int? bytes;
  final BoletaDatos? datos;
  final String? error;

  /// Solo en el flujo manual: captcha nuevo cuando el ingresado fue incorrecto.
  final String? nuevoCaptchaBase64;

  BoletaQrResponse({
    required this.success,
    this.pdfBase64,
    this.bytes,
    this.datos,
    this.error,
    this.nuevoCaptchaBase64,
  });

  bool get tienePdf => pdfBase64 != null && pdfBase64!.isNotEmpty;

  factory BoletaQrResponse.fromJson(Map<String, dynamic> json) {
    final detail = json['detail'];
    return BoletaQrResponse(
      success: json['success'] == true,
      pdfBase64: json['pdf']?.toString(),
      bytes: json['bytes'] is num ? (json['bytes'] as num).toInt() : null,
      datos: json['datos'] != null && json['datos'] is Map<String, dynamic>
          ? BoletaDatos.fromJson(json['datos'] as Map<String, dynamic>)
          : null,
      error: json['error']?.toString() ??
          json['message']?.toString() ??
          (detail is String ? detail : null),
      nuevoCaptchaBase64: json['nuevo_captcha_img_base64']?.toString(),
    );
  }
}

/// Sesión del flujo manual de lectura de boletas (captcha ingresado por el asesor).
class BoletaCaptchaSesion {
  final String sesionId;
  final Uint8List imagen;
  final int expiraEnSeg;

  BoletaCaptchaSesion({
    required this.sesionId,
    required this.imagen,
    required this.expiraEnSeg,
  });
}

class BoletaQrException implements Exception {
  final String message;
  BoletaQrException(this.message);

  @override
  String toString() => message;
}
