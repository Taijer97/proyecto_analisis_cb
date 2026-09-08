import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/contract_detail_models.dart';

class ContractDetailModal extends StatelessWidget {
  final ContractDetail detail;

  const ContractDetailModal({super.key, required this.detail});

  static Future<void> abrirPdf(
      BuildContext context, String dni, String idCredito) async {
    final pdfUrl =
        'https://gnsis-api.jamuywasi.com/api/credito/$dni/pdf?id=$idCredito';
    try {
      final uri = Uri.parse(pdfUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo abrir el PDF: $pdfUrl'),
            backgroundColor: AppTheme.roseRed,
          ),
        );
      }
    }
  }

  static void show(BuildContext context, ContractDetail detail) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => ContractDetailModal(detail: detail),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resumen = detail.resumen;
    final bg = AppTheme.bgColor(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);
    final cardBg = AppTheme.cardColor(context);
    final border = AppTheme.borderColor(context);
    final drag = AppTheme.dragHandle(context);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 24,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Drag handle ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: drag,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // ── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.description_rounded,
                        color: AppTheme.primaryCyan, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CONTRATO N° ${detail.idCredito}',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Emisión: ${detail.fechaContrato} • ${detail.convenio}',
                          style:
                              TextStyle(color: textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Abrir PDF',
                    icon: const Icon(Icons.picture_as_pdf_rounded,
                        color: AppTheme.roseRed),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      abrirPdf(context, detail.dni, detail.idCredito);
                    },
                  ),
                  IconButton(
                    icon:
                        Icon(Icons.close_rounded, color: textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            Divider(color: border, height: 16),

            // ── Content ─────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  // 📊 Resumen
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.adaptiveGlassDecoration(context,
                        borderRadius: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.payments_outlined,
                              color: AppTheme.primaryCyan, size: 18),
                          const SizedBox(width: 8),
                          Text('Resumen del Préstamo',
                              style: TextStyle(
                                  color: AppTheme.primaryCyan,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold)),
                        ]),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _statItem('Monto Total',
                                'S/ ${detail.montoTotal.toStringAsFixed(2)}',
                                textPrimary),
                            _statItem('Cuota Mensual',
                                'S/ ${detail.cuotaMensual.toStringAsFixed(2)}',
                                AppTheme.amberGold),
                            _statItem('N° Cuotas',
                                '${detail.numCuotas} cuotas', textPrimary),
                          ],
                        ),
                        if (resumen != null) ...[
                          const SizedBox(height: 14),
                          Divider(color: border, height: 1),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              _statItem('Pagos Acum.',
                                  'S/ ${resumen.pagosAcumulados.toStringAsFixed(2)}',
                                  AppTheme.emeraldGreen),
                              _statItem('Por Pagar',
                                  'S/ ${resumen.porPagar.toStringAsFixed(2)}',
                                  AppTheme.roseRed),
                              _statItem('Pendientes',
                                  '${resumen.cuotasPendientes} cuotas',
                                  textPrimary),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 👤 Datos del Socio
                  _sectionTitle(
                      context, Icons.badge_outlined, 'Datos del Socio y Contrato'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Column(children: [
                      _infoRow(context, 'Titular:', detail.nombreCliente),
                      _infoRow(context, 'DNI / Cod. Modular:',
                          '${detail.dni} / ${detail.codModular}'),
                      _infoRow(context, 'Centro de Trabajo:',
                          detail.centroTrabajo),
                      _infoRow(context, 'Condición Laboral:',
                          detail.condicionLaboral),
                      _infoRow(context, 'Modo de Pago:',
                          '${detail.modoPago} (${detail.frecuenciaPago})'),
                      _infoRow(context, 'Domicilio:',
                          detail.domicilio.isEmpty ? '-' : detail.domicilio),
                      _infoRow(context, 'Teléfono / Celular:',
                          '${detail.telefono} / ${detail.celular}'),
                    ]),
                  ),

                  const SizedBox(height: 24),

                  // 🛒 Productos
                  _sectionTitle(context, Icons.shopping_bag_outlined,
                      'Productos Adquiridos (${detail.productos.length})'),
                  const SizedBox(height: 10),
                  if (detail.productos.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'No se registran productos detallados.',
                        style:
                            TextStyle(color: textSecondary, fontSize: 12),
                      ),
                    )
                  else
                    ...detail.productos.map((prod) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: AppTheme.primaryCyan
                                    .withValues(alpha: 0.2)),
                          ),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryCyan
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '#${prod.n}',
                                style: const TextStyle(
                                    color: AppTheme.primaryCyan,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(prod.descripcion,
                                        style: TextStyle(
                                            color: textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text(
                                        'Cant: ${prod.cantidad}  •  P. Unit: S/ ${prod.precioUnitario.toStringAsFixed(2)}',
                                        style: TextStyle(
                                            color: textSecondary,
                                            fontSize: 11)),
                                  ]),
                            ),
                            Text(
                              'S/ ${prod.importe.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  color: AppTheme.amberGold,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                          ]),
                        )),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, IconData icon, String title) {
    return Row(children: [
      Icon(icon, color: AppTheme.primaryCyan, size: 18),
      const SizedBox(width: 8),
      Text(title,
          style: TextStyle(
              color: AppTheme.textPrimary(context),
              fontSize: 14,
              fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
      const SizedBox(height: 2),
      Text(value,
          style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 130,
          child: Text(label,
              style: TextStyle(
                  color: AppTheme.textSecondary(context), fontSize: 12)),
        ),
        Expanded(
          child: Text(value,
              style: TextStyle(
                  color: AppTheme.textPrimary(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}
