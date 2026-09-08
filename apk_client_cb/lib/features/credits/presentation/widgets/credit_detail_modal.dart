import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/credit_models.dart';

class CreditDetailModal extends StatelessWidget {
  final CreditAccount credit;

  const CreditDetailModal({super.key, required this.credit});

  static void show(BuildContext context, CreditAccount credit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => CreditDetailModal(credit: credit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppTheme.bgColor(context);
    final textPrimary = AppTheme.textPrimary(context);
    final border = AppTheme.borderColor(context);
    final drag = AppTheme.dragHandle(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
              top: BorderSide(color: AppTheme.primaryCyan, width: 1.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Drag handle ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: drag,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.description_outlined,
                      color: AppTheme.primaryCyan, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Detalle del Préstamo',
                          style: TextStyle(
                              color: textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text('Contrato ${credit.numeroContrato}',
                          style: const TextStyle(
                              color: AppTheme.primaryCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.emeraldGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.emeraldGreen),
                  ),
                  child: Text(credit.estado,
                      style: const TextStyle(
                          color: AppTheme.emeraldGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ]),
            ),

            Divider(color: border, height: 20),

            // ── Content ─────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                children: [
                  // Highlight box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: isDark
                        ? AppTheme.glassBoxDecoration(
                            borderRadius: 16,
                            gradientColors: const [
                              Color(0xFF0F2B48),
                              Color(0xFF1E293B)
                            ])
                        : BoxDecoration(
                            color: AppTheme.surfaceWhite,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: AppTheme.primaryCyan
                                    .withValues(alpha: 0.2)),
                            boxShadow: [
                              BoxShadow(
                                  color: AppTheme.primaryCyan
                                      .withValues(alpha: 0.06),
                                  blurRadius: 12)
                            ],
                          ),
                    child: Column(children: [
                      _detailRow(context, 'Monto Original Prestado',
                          'S/ ${credit.montoPrestado.toStringAsFixed(2)}',
                          textPrimary),
                      const SizedBox(height: 10),
                      _detailRow(context, 'Saldo Actual Pendiente',
                          'S/ ${credit.saldoPendiente.toStringAsFixed(2)}',
                          AppTheme.amberGold),
                      const SizedBox(height: 10),
                      _detailRow(context, 'Capital Total Amortizado',
                          'S/ ${credit.montoPagadoTotal.toStringAsFixed(2)}',
                          AppTheme.emeraldGreen),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  const Text('CONDICIONES DE CRÉDITO',
                      style: TextStyle(
                          color: AppTheme.primaryCyan,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1)),
                  const SizedBox(height: 10),
                  _infoTile(context, Icons.percent_rounded,
                      'Tasa de Interés Nominal (TEA)',
                      '${credit.tasaInteres}% anualmente'),
                  _infoTile(context, Icons.calendar_month_rounded,
                      'Plazo y Cuotas',
                      '${credit.cuotasTotales} meses (${credit.cuotasPagadas} pagadas / ${credit.cuotasRestantes} pendientes)'),
                  _infoTile(context, Icons.account_balance_rounded,
                      'Convenio Institucional',
                      credit.convenio ?? 'Descuento por Planilla MINEDU'),

                  const SizedBox(height: 20),

                  const Text('INFORMACIÓN DEL TITULAR',
                      style: TextStyle(
                          color: AppTheme.primaryCyan,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1)),
                  const SizedBox(height: 10),
                  _infoTile(context, Icons.person_outline_rounded,
                      'Socio Titular', credit.cliente.nombreCompleto),
                  _infoTile(context, Icons.badge_outlined, 'DNI',
                      credit.cliente.dni),
                  _infoTile(context, Icons.location_on_outlined,
                      'Dirección Registrada',
                      credit.cliente.direccion ?? 'Registrada en Sede Pucallpa'),

                  const SizedBox(height: 24),
                ],
              ),
            ),

            // ── Bottom Action ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? AppTheme.surfaceLight
                        : const Color(0xFFE2E8F0),
                    foregroundColor: textPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cerrar Detalle'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
      BuildContext context, String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: AppTheme.textSecondary(context), fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: valueColor,
                fontSize: 15,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _infoTile(
      BuildContext context, IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Row(children: [
        Icon(icon, color: AppTheme.primaryCyan, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: AppTheme.textSecondary(context), fontSize: 11)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(
                      color: AppTheme.textPrimary(context),
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ]),
    );
  }
}
