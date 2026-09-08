// =============================================================================
// BOLETA MODEL — Modelos de datos para boleta MINEDU Perú
// =============================================================================

import 'boleta_qr_models.dart';

class BoletaModel {
  final EncabezadoModel encabezado;
  final PersonaModel persona;
  final LaboralModel laboral;
  final List<ConceptoMonto> ingresos;
  final List<ConceptoMonto> descuentos;
  final TotalesModel totales;

  const BoletaModel({
    required this.encabezado,
    required this.persona,
    required this.laboral,
    required this.ingresos,
    required this.descuentos,
    required this.totales,
  });

  /// Remuneración Mensual base (Rem.Mensual)
  double get remuneracionBase {
    return ingresos
        .where((i) => i.codigo.toLowerCase().contains('rem.mensual'))
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  /// Ingresos no afectos / extraordinarios (Bonif.Escolar, Grat.Aguinaldo)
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

  /// Descuentos solo del tipo pensión (AFP / SNP)
  double get descuentosPension {
    return descuentos
        .where((d) => d.tipo == TipoDescuento.pension)
        .fold(0.0, (sum, d) => sum + d.monto);
  }

  /// Descuentos con Cooperativa CB (Palabra exacta: MULTIPLESCB o COOPMULT únicamente)
  double get descuentosCooperativaCB {
    for (final d in descuentos) {
      final text = '${d.codigo} ${d.concepto}'.toUpperCase();
      if (RegExp(r'\bMULTIPLESCB\b').hasMatch(text) ||
          RegExp(r'\bCOOPMULT\b').hasMatch(text)) {
        return d.monto;
      }
    }
    return 0.0;
  }

  /// Descuentos con cooperativas externas
  double get descuentosExternos {
    return descuentos
        .where((d) => d.tipo == TipoDescuento.cooperativaExterna)
        .fold(0.0, (sum, d) => sum + d.monto);
  }

  Map<String, dynamic> toJson() => {
        'encabezado': encabezado.toJson(),
        'persona': persona.toJson(),
        'laboral': laboral.toJson(),
        'ingresos': ingresos.map((i) => i.toJson()).toList(),
        'descuentos': descuentos.map((d) => d.toJson()).toList(),
        'totales': totales.toJson(),
        'evaluacion_liquidez': {
          'remuneracion_base': remuneracionBase,
          'ingresos_no_afectos': ingresosNoAfectos,
          'total_ingresos': totales.totalIngresos,
          'descuentos_pension': descuentosPension,
          'descuentos_cooperativa_cb': descuentosCooperativaCB,
          'descuentos_externos': descuentosExternos,
          'total_descuentos': totales.totalDescuentos,
          'liquido_neto': totales.totalLiquido,
          'afecto_cargas': totales.afectoCargas,
          'regimen_pension': laboral.tipoRegimenPension,
        },
      };
}

// -----------------------------------------------------------------------------

class EncabezadoModel {
  final String region;
  final String ugel;
  final String rucUgel;
  final String codigoModularSecuencial;
  final String periodo;
  final String tipoPlanilla;

  const EncabezadoModel({
    required this.region,
    required this.ugel,
    required this.rucUgel,
    required this.codigoModularSecuencial,
    required this.periodo,
    required this.tipoPlanilla,
  });

  Map<String, dynamic> toJson() => {
        'region': region,
        'ugel': ugel,
        'ruc_ugel': rucUgel,
        'codigo_modular_secuencial': codigoModularSecuencial,
        'periodo': periodo,
        'tipo_planilla': tipoPlanilla,
      };
}

// -----------------------------------------------------------------------------

class PersonaModel {
  final String apellidos;
  final String nombres;
  final String dni;

  const PersonaModel({
    required this.apellidos,
    required this.nombres,
    required this.dni,
  });

  String get nombreCompleto => '$apellidos, $nombres';

  Map<String, dynamic> toJson() => {
        'apellidos': apellidos,
        'nombres': nombres,
        'dni': dni,
      };
}

// -----------------------------------------------------------------------------

class LaboralModel {
  final String centroTrabajo;
  final String cargo;
  final String tipoServidor;
  final String regimenLaboral;
  final String vinculoIngreso;
  final String vinculoTermino;
  final String entidadBancaria;
  final String regimenPensionario;
  final String tipoRegimenPension; // 'AFP' | 'SNP'
  final String nivelMagisterial;
  final String nivelEducativo;
  final String codigoPlazaNexus;
  final String codigoModularIe;
  final int jornadaLaboral;
  final int diasMensual;
  final String situacion;
  final int diasInasistencia;
  final int diasLicencia;

  const LaboralModel({
    required this.centroTrabajo,
    required this.cargo,
    required this.tipoServidor,
    required this.regimenLaboral,
    required this.vinculoIngreso,
    required this.vinculoTermino,
    required this.entidadBancaria,
    required this.regimenPensionario,
    required this.tipoRegimenPension,
    required this.nivelMagisterial,
    required this.nivelEducativo,
    required this.codigoPlazaNexus,
    required this.codigoModularIe,
    this.jornadaLaboral = 30,
    this.diasMensual = 30,
    this.situacion = '',
    this.diasInasistencia = 0,
    this.diasLicencia = 0,
  });

  /// True si el docente es contratado (vínculo termina en diciembre)
  bool get esContratado => tipoServidor.toLowerCase().contains('contratado');

  Map<String, dynamic> toJson() => {
        'centro_trabajo': centroTrabajo,
        'cargo': cargo,
        'tipo_servidor': tipoServidor,
        'regimen_laboral': regimenLaboral,
        'vinculo_ingreso': vinculoIngreso,
        'vinculo_termino': vinculoTermino,
        'entidad_bancaria': entidadBancaria,
        'regimen_pensionario': regimenPensionario,
        'tipo_regimen_pension': tipoRegimenPension,
        'nivel_magisterial': nivelMagisterial,
        'nivel_educativo': nivelEducativo,
        'codigo_plaza_nexus': codigoPlazaNexus,
        'codigo_modular_ie': codigoModularIe,
        'jornada_laboral': jornadaLaboral,
        'dias_mensual': diasMensual,
        'situacion': situacion,
        'dias_inasistencia': diasInasistencia,
        'dias_licencia': diasLicencia,
      };
}

// -----------------------------------------------------------------------------

enum TipoDescuento {
  pension,            // AFP o SNP
  cooperativaCB,      // MULTIPLESCB
  cooperativaExterna, // otras cooperativas/mutuales
  otro,
}

class ConceptoMonto {
  final String codigo;    // Código interno MINEDU o nombre en boleta
  final String concepto;  // Nombre legible
  final double monto;
  final TipoDescuento tipo;

  const ConceptoMonto({
    required this.codigo,
    required this.concepto,
    required this.monto,
    this.tipo = TipoDescuento.otro,
  });

  factory ConceptoMonto.zero() => const ConceptoMonto(
        codigo: '',
        concepto: '',
        monto: 0,
      );

  Map<String, dynamic> toJson() => {
        'codigo': codigo,
        'concepto': concepto,
        'monto': monto,
        'tipo': tipo.name,
      };
}

// -----------------------------------------------------------------------------

class TotalesModel {
  final double totalIngresos;
  final double totalDescuentos;
  final double totalLiquido;
  final double afectoCargas; // "AFECTO A CARGAS SOCIALES" — base para nuevas deudas

  const TotalesModel({
    required this.totalIngresos,
    required this.totalDescuentos,
    required this.totalLiquido,
    required this.afectoCargas,
  });

  Map<String, dynamic> toJson() => {
        'total_ingresos': totalIngresos,
        'total_descuentos': totalDescuentos,
        'total_liquido': totalLiquido,
        'afecto_cargas_sociales': afectoCargas,
      };
}

// -----------------------------------------------------------------------------

class BoletaValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;

  const BoletaValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
  });

  bool get hasWarnings => warnings.isNotEmpty;
}

/// Extension para convertir BoletaModel (de PDF) a BoletaDatos (usado en evaluador de liquidez)
extension BoletaModelConverter on BoletaModel {
  BoletaDatos toBoletaDatos() {
    return BoletaDatos(
      region: encabezado.region,
      ugel: encabezado.ugel,
      ruc: encabezado.rucUgel,
      periodo: encabezado.periodo,
      titulo: 'Boleta de Pago MINEDU',
      codigoBoleta: '',
      tipoPlanilla: encabezado.tipoPlanilla,
      apellidos: persona.apellidos,
      nombres: persona.nombres,
      dni: persona.dni,
      centroTrabajo: laboral.centroTrabajo,
      cargo: laboral.cargo,
      tipoServidor: laboral.tipoServidor,
      entidadBancaria: '',
      regimenLey: laboral.regimenLaboral,
      situacion: '',
      codigoPlanilla: '',
      numeroCuenta: '',
      ingresos: ingresos
          .map((i) => BoletaConcepto(
                concepto: '${i.codigo} ${i.concepto}'.trim(),
                monto: i.monto,
              ))
          .toList(),
      descuentos: descuentos
          .map((d) => BoletaConcepto(
                concepto: '${d.codigo} ${d.concepto}'.trim(),
                monto: d.monto,
              ))
          .toList(),
      totalIngresos: totales.totalIngresos,
      totalDescuentos: totales.totalDescuentos,
      netoPagar: totales.totalLiquido,
      afectoCargasSociales: totales.afectoCargas,
    );
  }
}
