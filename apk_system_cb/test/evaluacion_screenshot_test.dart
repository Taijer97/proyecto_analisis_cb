import 'package:flutter_test/flutter_test.dart';
import 'package:apk_system_cb/features/boleta/domain/boleta_priority_evaluator.dart';

void main() {
  test('evaluación coincide con el ejemplo', () {
    final r = BoletaPriorityEvaluator.evaluate({
      'total_ingresos': 4590.70,
      'total_descuentos': 1899.55,
      'ingresos': [
        {'concepto': 'Basica', 'monto': 4290.70},
        {'concepto': 'Grat.Aguinaldo', 'monto': 300.0},
      ],
      'descuentos': [
        {'concepto': 'DL19990 SNP', 'monto': 295.81},
        {'concepto': 'MULTIPLESCB', 'monto': 744.0},
        {'concepto': 'COOP.ANDRELI', 'monto': 259.74},
        {'concepto': 'SERV MULT CULTU', 'monto': 600.0},
      ],
    }, isPriorityMode: true, restarDescuentosIgnorados: true);
    expect(r.ingresosValidos, closeTo(4290.70, 0.005));
    expect(r.ingresoNetoTrasLey, closeTo(3994.89, 0.005));
    expect(r.capacidadBase, closeTo(1997.445, 0.006));
    expect(r.descuentosIgnoradosMonto, closeTo(859.74, 0.005));
    expect(r.cuotaMaximaCooperativa, closeTo(1137.71, 0.006));
    expect(r.liquidezDisponible, closeTo(393.71, 0.006));
  });
}
