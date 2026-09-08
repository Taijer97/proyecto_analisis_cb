import '../domain/boleta_model.dart';

/// Valida la integridad de los datos extraídos de una boleta MINEDU.
class BoletaValidator {
  static BoletaValidationResult validate(BoletaModel boleta) {
    final errors = <String>[];
    final warnings = <String>[];

    // 1. DNI — exactamente 8 dígitos numéricos
    if (!RegExp(r'^\d{8}$').hasMatch(boleta.persona.dni)) {
      if (boleta.persona.dni.isEmpty) {
        errors.add('No se detectó el DNI (8 dígitos).');
      } else {
        errors.add('DNI inválido: "${boleta.persona.dni}" (debe tener 8 dígitos).');
      }
    }

    // 2. Período / Fecha de Boleta
    if (boleta.encabezado.periodo.isEmpty) {
      errors.add('No se detectó la fecha de la boleta (ej. JUNIO-2026).');
    }

    // 3. Total Ingresos
    if (boleta.totales.totalIngresos <= 0) {
      errors.add('No se detectó el Total Ingresos.');
    }

    // 4. Total Descuentos
    if (boleta.totales.totalDescuentos < 0) {
      errors.add('No se detectó el Total Descuentos.');
    }

    // 5. Verificación de lectura de Ingresos No Afectos (Bonif.Escolar / Aguinaldo)
    if (boleta.ingresosNoAfectos > 0) {
      warnings.add('Ingresos no afectos detectados: S/${boleta.ingresosNoAfectos.toStringAsFixed(2)}');
    }

    // 6. Verificación de Descuentos Cooperativa (MULTIPLESCB / COOP)
    if (boleta.descuentosCooperativaCB > 0 || boleta.descuentosExternos > 0) {
      warnings.add('Descuentos por Cooperativa detectados: S/${(boleta.descuentosCooperativaCB + boleta.descuentosExternos).toStringAsFixed(2)}');
    }

    // 7. Verificación de Antigüedad de Boleta (2 o más meses transcurridos)
    if (boleta.toBoletaDatos().esAntigua) {
      warnings.add('La boleta corresponde a un periodo antiguo (${boleta.encabezado.periodo}), con 2 meses o más de antigüedad.');
    }

    return BoletaValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }
}
