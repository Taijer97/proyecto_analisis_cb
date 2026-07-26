import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/boleta_model.dart';
import '../providers/boleta_providers.dart';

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
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A2235),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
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
                        color: const Color(0xFF1691D5).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.document_scanner_rounded, color: Color(0xFF1691D5), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Datos Detectados',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            boleta.encabezado.periodo.isNotEmpty
                                ? '${boleta.encabezado.periodo} · ${boleta.encabezado.ugel}'
                                : 'Boleta de Pago MINEDU',
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    // Badge de validación
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: validation.isValid
                            ? Colors.teal.withOpacity(0.15)
                            : Colors.redAccent.withOpacity(0.15),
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
                          const SizedBox(width: 4),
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

              const Divider(color: Colors.white10, height: 1),

              // Contenido scrollable
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Errores y warnings
                    if (validation.errors.isNotEmpty) ...[
                      _buildAlertBox(
                        icon: Icons.error_rounded,
                        color: Colors.redAccent,
                        title: 'Errores detectados',
                        items: validation.errors,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (validation.warnings.isNotEmpty) ...[
                      _buildAlertBox(
                        icon: Icons.warning_amber_rounded,
                        color: Colors.amber,
                        title: 'Advertencias',
                        items: validation.warnings,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Datos personales
                    _buildSection(
                      icon: Icons.person_rounded,
                      title: 'Datos Personales',
                      children: [
                        _buildRow('Apellidos', boleta.persona.apellidos),
                        _buildRow('Nombres', boleta.persona.nombres),
                        _buildRow('DNI', boleta.persona.dni,
                            isValid: RegExp(r'^\d{8}$').hasMatch(boleta.persona.dni)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Datos laborales
                    _buildSection(
                      icon: Icons.work_rounded,
                      title: 'Datos Laborales',
                      children: [
                        _buildRow('Centro de Trabajo', boleta.laboral.centroTrabajo),
                        _buildRow('Cargo', boleta.laboral.cargo),
                        _buildRow('Tipo Servidor', boleta.laboral.tipoServidor),
                        _buildRow('Régimen', boleta.laboral.regimenLaboral),
                        _buildRow('Pensión', boleta.laboral.regimenPensionario),
                        if (boleta.laboral.vinculoTermino.isNotEmpty)
                          _buildRow('Término contrato', boleta.laboral.vinculoTermino,
                              highlight: boleta.laboral.esContratado),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Ingresos
                    _buildSection(
                      icon: Icons.trending_up_rounded,
                      title: 'Ingresos',
                      trailing: 'S/ ${boleta.totales.totalIngresos.toStringAsFixed(2)}',
                      children: boleta.ingresos.map((i) =>
                        _buildRow(i.concepto, 'S/ ${i.monto.toStringAsFixed(2)}')
                      ).toList(),
                    ),
                    const SizedBox(height: 12),

                    // Descuentos
                    _buildSection(
                      icon: Icons.trending_down_rounded,
                      title: 'Descuentos',
                      trailing: 'S/ ${boleta.totales.totalDescuentos.toStringAsFixed(2)}',
                      children: boleta.descuentos.map((d) =>
                        _buildRow(
                          d.concepto,
                          'S/ ${d.monto.toStringAsFixed(2)}',
                          badge: _tipoDescuentoBadge(d.tipo),
                        )
                      ).toList(),
                    ),
                    const SizedBox(height: 12),

                    // Totales — tarjeta destacada
                    _buildTotalesCard(boleta),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // Botones inferiores
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                decoration: const BoxDecoration(
                  color: Color(0xFF0F1420),
                  border: Border(top: BorderSide(color: Colors.white10)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white54,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Descartar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1691D5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.analytics_rounded, size: 20),
                        label: const Text(
                          'Usar en Evaluación',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          // Guardar boleta en el provider global
                          ref.read(boletaScaneadaProvider.notifier).set(boleta);
                          // Cerrar el scanner y la revisión
                          Navigator.of(context).pop(); // cierra review sheet
                          Navigator.of(context).pop(); // cierra scanner screen
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ Datos cargados. Abre el evaluador de liquidez.'),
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

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
    String? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1420),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFF1691D5)),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    )),
                if (trailing != null) ...[
                  const Spacer(),
                  Text(trailing,
                      style: const TextStyle(
                        color: Color(0xFF1691D5),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value,
      {bool? isValid, bool highlight = false, String? badge}) {
    Color valueColor = Colors.white;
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
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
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
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(badge,
                        style: const TextStyle(
                          color: Colors.white54,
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

  Widget _buildTotalesCard(BoletaModel boleta) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1691D5).withOpacity(0.15),
            const Color(0xFF0F1420),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1691D5).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text('RESUMEN FINANCIERO',
              style: TextStyle(
                color: Color(0xFF1691D5),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              )),
          const SizedBox(height: 12),
          _buildTotalRow('Total Ingresos', boleta.totales.totalIngresos, Colors.teal),
          _buildTotalRow('Total Descuentos', boleta.totales.totalDescuentos, Colors.redAccent),
          const Divider(color: Colors.white12, height: 20),
          _buildTotalRow('Total Líquido', boleta.totales.totalLiquido, Colors.white,
              big: true),
          const SizedBox(height: 8),
          _buildTotalRow('Afecto a Cargas Soc.', boleta.totales.afectoCargas,
              const Color(0xFF1691D5)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, double monto, Color color,
      {bool big = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
              color: big ? Colors.white : Colors.white70,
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
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(title,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 6),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text('• $e',
                    style: TextStyle(color: color.withOpacity(0.85), fontSize: 11)),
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
