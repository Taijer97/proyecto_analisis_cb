import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/boleta_model.dart';
import '../domain/boleta_priority_evaluator.dart';
import '../providers/boleta_providers.dart';
import '../providers/boleta_qr_provider.dart';

/// Hoja de revisión que muestra los datos extraídos de la boleta.
/// Permite al usuario verificar y confirmar antes de usar en la evaluación.
class BoletaReviewSheet extends ConsumerWidget {
  final BoletaModel boleta;
  final BoletaValidationResult validation;

  const BoletaReviewSheet({
    super.key,
    required this.boleta,
    required this.validation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prioAsync = ref.watch(evaluacionBoletaPrioridadProvider);
    final restarAsync = ref.watch(restarDescuentosIgnoradosProvider);
    final bool isPriorityMode = prioAsync.asData?.value ?? false;
    final bool restarIgnorados = restarAsync.asData?.value ?? false;

    final Map<String, dynamic> boletaMap = {
      'total_ingresos': boleta.totales.totalIngresos,
      'total_descuentos': boleta.totales.totalDescuentos,
      'ingresos': boleta.ingresos.map((i) => {'concepto': i.concepto, 'monto': i.monto}).toList(),
      'descuentos': boleta.descuentos.map((d) => {'concepto': d.concepto, 'monto': d.monto}).toList(),
    };

    final evalResult = BoletaPriorityEvaluator.evaluate(
      boletaMap,
      isPriorityMode: isPriorityMode,
      restarDescuentosIgnorados: restarIgnorados,
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.document_scanner_rounded, color: Color(0xFF1691D5), size: 22),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Datos Detectados',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            boleta.encabezado.periodo.isNotEmpty
                                ? '${boleta.encabezado.periodo} · ${boleta.encabezado.ugel}'
                                : 'Boleta de Pago MINEDU',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    // Badge de validación
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: validation.isValid
                            ? Colors.teal.withValues(alpha: 0.15)
                            : Colors.redAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            validation.isValid ? Icons.check_circle_rounded : Icons.warning_rounded,
                            size: 14,
                            color: validation.isValid ? Colors.teal : Colors.redAccent,
                          ),
                          SizedBox(width: 4),
                          Text(
                            validation.isValid ? 'Válida' : 'Con errores',
                            style: TextStyle(
                              color: validation.isValid ? Colors.teal : Colors.redAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Divider(color: Theme.of(context).dividerColor, height: 1),

              // Contenido scrollable
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Badge modo prioridad si esta activo
                    if (evalResult.isPriorityMode) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.bolt_rounded, color: Color(0xFF10B981), size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Modo Evaluación por Prioridad Activo',
                                style: TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Errores y warnings
                    if (validation.errors.isNotEmpty) ...[
                      _buildAlertBox(
                        icon: Icons.error_rounded,
                        color: Colors.redAccent,
                        title: 'Errores detectados',
                        items: validation.errors,
                      ),
                      SizedBox(height: 12),
                    ],
                    if (validation.warnings.isNotEmpty) ...[
                      _buildAlertBox(
                        icon: Icons.warning_amber_rounded,
                        color: Colors.amber,
                        title: 'Advertencias',
                        items: validation.warnings,
                      ),
                      SizedBox(height: 16),
                    ],

                    // Ingresos Excluidos alert box (modo prioridad)
                    if (evalResult.ingresosExcluidosDetalle.isNotEmpty) ...[
                      _buildAlertBox(
                        icon: Icons.money_off_rounded,
                        color: Colors.deepOrangeAccent,
                        title: 'Ingresos No Permanentes Excluidos (S/ ${evalResult.ingresosExcluidosMonto.toStringAsFixed(2)})',
                        items: evalResult.ingresosExcluidosDetalle.map((e) => '${e.concepto}: S/ ${e.monto.toStringAsFixed(2)} (${e.motivo})').toList(),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Descuentos Ignorados por menor prioridad alert box (modo prioridad)
                    if (evalResult.descuentosIgnoradosDetalle.isNotEmpty) ...[
                      _buildAlertBox(
                        icon: Icons.shield_outlined,
                        color: Colors.amber,
                        title: 'Descuentos Ignorados por Menor Prioridad (S/ ${evalResult.descuentosIgnoradosMonto.toStringAsFixed(2)})',
                        items: evalResult.descuentosIgnoradosDetalle.map((d) => '${d.concepto}: S/ ${d.monto.toStringAsFixed(2)} (${d.motivo})').toList(),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Datos personales
                    _buildSection(
                      context,
                      icon: Icons.person_rounded,
                      title: 'Datos Personales',
                      children: [
                        _buildRow(context, 'Apellidos', boleta.persona.apellidos),
                        _buildRow(context, 'Nombres', boleta.persona.nombres),
                        _buildRow(context, 'DNI', boleta.persona.dni,
                            isValid: RegExp(r'^\d{8}$').hasMatch(boleta.persona.dni)),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Datos laborales
                    _buildSection(
                      context,
                      icon: Icons.work_rounded,
                      title: 'Datos Laborales',
                      children: [
                        _buildRow(context, 'Centro de Trabajo', boleta.laboral.centroTrabajo),
                        _buildRow(context, 'Cargo', boleta.laboral.cargo),
                        _buildRow(context, 'Tipo Servidor', boleta.laboral.tipoServidor),
                        _buildRow(context, 'Régimen', boleta.laboral.regimenLaboral),
                        _buildRow(context, 'Pensión', boleta.laboral.regimenPensionario),
                        if (boleta.laboral.vinculoTermino.isNotEmpty)
                          _buildRow(context, 'Término contrato', boleta.laboral.vinculoTermino,
                              highlight: boleta.laboral.esContratado),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Ingresos
                    _buildSection(
                      context,
                      icon: Icons.trending_up_rounded,
                      title: 'Ingresos',
                      trailing: 'S/ ${boleta.totales.totalIngresos.toStringAsFixed(2)}',
                      children: boleta.ingresos.map((i) =>
                        _buildRow(context, i.concepto, 'S/ ${i.monto.toStringAsFixed(2)}')
                      ).toList(),
                    ),
                    SizedBox(height: 12),

                    // Descuentos
                    _buildSection(
                      context,
                      icon: Icons.trending_down_rounded,
                      title: 'Descuentos',
                      trailing: 'S/ ${boleta.totales.totalDescuentos.toStringAsFixed(2)}',
                      children: boleta.descuentos.map((d) =>
                        _buildRow(
                          context,
                          d.concepto,
                          'S/ ${d.monto.toStringAsFixed(2)}',
                          badge: _tipoDescuentoBadge(d.tipo),
                        )
                      ).toList(),
                    ),
                    SizedBox(height: 12),

                    // Totales — tarjeta destacada
                    _buildTotalesCard(context, boleta, evalResult),
                    SizedBox(height: 24),
                  ],
                ),
              ),

              // Botones inferiores
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.onSurface,
                          side: BorderSide(color: Theme.of(context).dividerColor),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text('Descartar'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1691D5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(Icons.analytics_rounded, size: 20),
                        label: Text(
                          'Usar',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: () async {
                          final datos = boleta.toBoletaDatos();
                          if (datos.esAntigua) {
                            final bool? continuar = await showDialog<bool>(
                              context: context,
                              barrierDismissible: false,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: Theme.of(context).cardColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
                                ),
                                title: Row(
                                  children: [
                                    const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 28),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Alerta: Boleta Antigua',
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onSurface,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'La boleta PDF corresponde al periodo "${boleta.encabezado.periodo}", la cual tiene 2 meses o más de antigüedad.',
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                                      ),
                                      child: const Text(
                                        '⚠️ Se recomienda solicitar al docente la boleta del mes actual o anterior para una evaluación válida.',
                                        style: TextStyle(
                                          color: Colors.amber,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: Text(
                                      'Cancelar',
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text(
                                      'Usar de todos modos',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (continuar != true) return;
                          }

                          // Guardar boleta en el provider global
                          ref.read(boletaScaneadaProvider.notifier).set(boleta);
                          ref.read(boletaQrProvider.notifier).setBoleta(datos);
                          // Cerrar la revisión y el scanner/upload screen retornando true
                          Navigator.of(context).pop(); // cierra review sheet
                          Navigator.of(context).pop(true); // cierra scanner/upload screen retornando true
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ Datos cargados en la evaluación.'),
                              backgroundColor: Colors.teal,
                              duration: Duration(seconds: 4),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers de UI
  // ---------------------------------------------------------------------------

  Widget _buildSection(BuildContext context, {
    required IconData icon,
    required String title,
    String? trailing,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFF1691D5)),
                SizedBox(width: 8),
                Text(title,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    )),
                if (trailing != null) ...[
                  const Spacer(),
                  Text(trailing,
                      style: TextStyle(
                        color: Color(0xFF1691D5),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ],
            ),
          ),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value,
      {bool? isValid, bool highlight = false, String? badge}) {
    Color valueColor = Theme.of(context).colorScheme.onSurface;
    if (isValid == false) valueColor = Colors.redAccent;
    if (highlight) valueColor = Colors.amber;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65), fontSize: 12)),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(value,
                      style: TextStyle(
                        color: valueColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      )),
                ),
                if (badge != null) ...[
                  SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(badge,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 10,
                        )),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalesCard(BuildContext context, BoletaModel boleta, BoletaEvaluationResult evalResult) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: evalResult.isPriorityMode
              ? const Color(0xFF10B981).withValues(alpha: 0.5)
              : const Color(0xFF1691D5).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            evalResult.isPriorityMode ? 'EVALUACIÓN POR PRIORIDAD DE BOLETA' : 'RESUMEN FINANCIERO TRADICIONAL',
            style: TextStyle(
              color: evalResult.isPriorityMode ? const Color(0xFF10B981) : const Color(0xFF1691D5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          _buildTotalRow(context, 'Total Ingresos Boleta', boleta.totales.totalIngresos, Colors.teal),
          if (evalResult.isPriorityMode && evalResult.ingresosExcluidosMonto > 0)
            _buildTotalRow(context, '(-) Ingresos No Permanentes', evalResult.ingresosExcluidosMonto, Colors.deepOrangeAccent),
          if (evalResult.isPriorityMode)
            _buildTotalRow(context, 'Total Ingresos Válidos Netos', evalResult.ingresosValidos, Colors.teal, big: true),
          Divider(color: Theme.of(context).dividerColor, height: 16),
          if (evalResult.isPriorityMode) ...[
            _buildTotalRow(context, '(-) Descuentos de Ley (Restan al Ingreso)', evalResult.descuentosLeyMonto, Colors.redAccent),
            _buildTotalRow(context, 'Ingreso Neto Remanente tras Ley', evalResult.ingresoNetoTrasLey, Colors.teal),
            Divider(color: Theme.of(context).dividerColor, height: 16),
            _buildTotalRow(context, 'Capacidad Base (50% Neto tras Ley)', evalResult.capacidadBase, const Color(0xFF1691D5)),
            if (evalResult.descuentosPreviosNoLeyMonto > 0)
              _buildTotalRow(context, '(-) Descuentos Previos a MultipleCB', evalResult.descuentosPreviosNoLeyMonto, Colors.orangeAccent),
            if (evalResult.descuentoMultipleCB > 0)
              _buildTotalRow(context, '(-) Descuento MultipleCB', evalResult.descuentoMultipleCB, Colors.purpleAccent),
            if (evalResult.descuentosIgnoradosMonto > 0)
              _buildTotalRow(context, ' (i) Descuentos Ignorados (Menor Prio.)', evalResult.descuentosIgnoradosMonto, Colors.amber),
            Divider(color: Theme.of(context).dividerColor, height: 20),
            _buildTotalRow(
              context,
              'LIQUIDEZ DISPONIBLE FINAL',
              evalResult.liquidezDisponible,
              evalResult.liquidezDisponible > 0 ? const Color(0xFF10B981) : Colors.redAccent,
              big: true,
            ),
          ] else ...[
            _buildTotalRow(context, 'Total Descuentos', boleta.totales.totalDescuentos, Colors.redAccent),
            Divider(color: Theme.of(context).dividerColor, height: 20),
            _buildTotalRow(context, 'Total Líquido', boleta.totales.totalLiquido, Theme.of(context).colorScheme.onSurface,
                big: true),
            SizedBox(height: 8),
            _buildTotalRow(context, 'Afecto a Cargas Soc.', boleta.totales.afectoCargas,
                const Color(0xFF1691D5)),
          ],
        ],
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context, String label, double monto, Color color,
      {bool big = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
              color: big ? Theme.of(context).colorScheme.onSurface : Theme.of(context).textTheme.bodySmall?.color,
              fontSize: big ? 14 : 12,
              fontWeight: big ? FontWeight.bold : FontWeight.normal,
            )),
        Text(
          'S/ ${monto.toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontSize: big ? 16 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildAlertBox({
    required IconData icon,
    required Color color,
    required String title,
    required List<String> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: 16),
            SizedBox(width: 6),
            Text(title,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
          SizedBox(height: 6),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text('• $e',
                    style: TextStyle(color: color.withValues(alpha: 0.85), fontSize: 11)),
              )),
        ],
      ),
    );
  }

  String _tipoDescuentoBadge(TipoDescuento tipo) {
    switch (tipo) {
      case TipoDescuento.pension:
        return 'Pensión';
      case TipoDescuento.cooperativaCB:
        return 'Coop. CB';
      case TipoDescuento.cooperativaExterna:
        return 'Coop. Externa';
      default:
        return '';
    }
  }
}
