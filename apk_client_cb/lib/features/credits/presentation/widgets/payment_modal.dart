import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/credit_models.dart';

class PaymentModal extends StatelessWidget {
  final CreditAccount credit;

  const PaymentModal({super.key, required this.credit});

  static void show(BuildContext context, CreditAccount credit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => PaymentModal(credit: credit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final proxima = credit.proximaCuota;
    final montoCuota = proxima?.montoCuota ?? credit.montoCuotaPromedio;
    final bg = AppTheme.bgColor(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);
    final drag = AppTheme.dragHandle(context);
    final border = AppTheme.borderColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(top: BorderSide(color: AppTheme.emeraldGreen, width: 1.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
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

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.emeraldGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.payments_outlined, color: AppTheme.emeraldGreen, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Opciones de Pago y Cuentas',
                        style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Cuentas bancarias oficiales y Yape de COOPERATIVA CB',
                        style: TextStyle(color: textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white10, height: 20),

          Divider(color: border, height: 20),

          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                // Highlight Amount Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: isDark
                      ? AppTheme.glassBoxDecoration(
                          borderRadius: 18,
                          borderColor: AppTheme.emeraldGreen.withValues(alpha: 0.4),
                          gradientColors: const [Color(0xFF064E3B), Color(0xFF1E293B)])
                      : BoxDecoration(
                          color: AppTheme.emeraldGreen,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                                color: AppTheme.emeraldGreen.withValues(alpha: 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 6))
                          ],
                        ),
                  child: Column(
                    children: [
                      Text('PRÓXIMA CUOTA A PAGAR',
                          style: TextStyle(
                              color: isDark ? AppTheme.emeraldGreen : Colors.white.withValues(alpha: 0.85),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1)),
                      const SizedBox(height: 6),
                      Text(
                        'S/ ${montoCuota.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        proxima != null ? 'Cuota #${proxima.numeroCuota} — Vence: ${proxima.fechaVencimiento}' : 'Al día en tus pagos',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Text('CANALES Y CUENTAS BANCARIAS OFICIALES',
                    style: TextStyle(color: AppTheme.primaryCyan, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                const SizedBox(height: 12),

                // 💜 1. YAPE
                _buildYapeCard(context),

                const SizedBox(height: 12),

                // 💙 2. BCP (Banco de Crédito del Perú)
                _buildBankCard(
                  context,
                  bankName: 'BCP - Banco de Crédito del Perú',
                  accountType: 'Cuenta Corriente',
                  accountNumber: '480-2086489-0-28',
                  cciNumber: '002-480-00208648902828',
                  brandColor: const Color(0xFFF58220),
                ),

                const SizedBox(height: 12),

                // 💙 3. BBVA (BBVA Perú)
                _buildBankCard(
                  context,
                  bankName: 'BBVA Perú',
                  accountType: 'Cuenta Corriente',
                  accountNumber: '0011-0982-0100003511',
                  cciNumber: '011-982-000100003511-61',
                  brandColor: const Color(0xFF1464A5),
                ),

                const SizedBox(height: 12),

                // ❤️ 4. BANCO DE LA NACIÓN
                _buildBankCard(
                  context,
                  bankName: 'Banco de la Nación Perú',
                  accountType: 'Cuenta Ahorros',
                  accountNumber: '04-519-902880',
                  cciNumber: '018-519-004519902880-99',
                  brandColor: const Color(0xFFDC2626),
                ),

                const SizedBox(height: 12),

                // 📄 5. Descuento por Planilla MINEDU
                _buildChannelCard(
                  context,
                  icon: Icons.assignment_turned_in_rounded,
                  title: 'Descuento Directo por Planilla MINEDU',
                  subtitle: 'Tus cuotas se descuentan automáticamente de tu planilla de haberes.',
                  badge: 'AUTOMÁTICO',
                  badgeColor: AppTheme.emeraldGreen,
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),

          // Bottom Button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.emeraldGreen,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: AppTheme.emeraldGreen.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  _enviarComprobanteWhatsApp(context);
                },
                icon: const Icon(Icons.send_rounded, size: 22),
                label: const Text(
                  'CONFIRMAR Y ENVIAR COMPROBANTE',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Future<void> _enviarComprobanteWhatsApp(BuildContext context) async {
    final proxima = credit.proximaCuota;
    final montoCuota = proxima?.montoCuota ?? credit.montoCuotaPromedio;
    final numCuotaStr = proxima != null ? 'Cuota #${proxima.numeroCuota}' : 'Abono a Saldo';
    final fechaVencStr = proxima != null ? proxima.fechaVencimiento : 'Al día';

    final mensajeText = 
'''*COMPROBANTE DE PAGO - COOPERATIVA CB* 💳

👋 *Hola COOPERATIVA CB*, adjunto mi comprobante de pago:

👤 *Socio Titular:* ${credit.cliente.nombreCompleto}
🪪 *DNI:* ${credit.cliente.dni}
📄 *N° Contrato:* ${credit.numeroContrato}
🏢 *Convenio:* ${credit.convenio ?? 'Planilla MINEDU'}

📌 *Detalle del Pago:*
• *Concepto:* $numCuotaStr
• *Monto del Pago:* S/ ${montoCuota.toStringAsFixed(2)}
• *Vencimiento:* $fechaVencStr

📎 *Adjunto mi comprobante de transferencia / Yape en este chat para su validación.*''';

    final encodedMessage = Uri.encodeComponent(mensajeText);
    const whatsappPhone = '51925763903'; // Número de prueba oficial
    final whatsappUrl = 'https://wa.me/$whatsappPhone?text=$encodedMessage';

    try {
      final uri = Uri.parse(whatsappUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Abriendo enlace de WhatsApp... Comunícate al +51 925 763 903'),
            backgroundColor: AppTheme.emeraldGreen,
          ),
        );
      }
    }
  }

  Widget _buildYapeCard(BuildContext context) {
    const yapeNumber = '990 582 460';
    final cardBg = AppTheme.cardColor(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.qr_code_2_rounded, color: Color(0xFFA78BFA), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Yape',
                            style: TextStyle(
                                color: AppTheme.textPrimary(context),
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: const BoxDecoration(
                            color: Color(0xFF8B5CF6),
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          child: const Text('INSTANTÁNEO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('Paga directamente desde tu app Yape',
                        style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Número de Yape COOPERATIVA CB', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  SizedBox(height: 2),
                  Text(
                    yapeNumber,
                    style: TextStyle(color: Color(0xFFA78BFA), fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Clipboard.setData(const ClipboardData(text: '990582460'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('📱 Número de Yape copiado: 990 582 460'), duration: Duration(seconds: 2)),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('COPIAR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBankCard(
    BuildContext context, {
    required String bankName,
    required String accountType,
    required String accountNumber,
    required String cciNumber,
    required Color brandColor,
  }) {
    final cardBg = AppTheme.cardColor(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brandColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.account_balance_rounded, color: brandColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bankName,
                        style: TextStyle(
                            color: AppTheme.textPrimary(context),
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                    Text('Titular: COOPERATIVA CB • $accountType',
                        style: TextStyle(color: brandColor, fontSize: 11, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: AppTheme.borderColor(context), height: 1),
          const SizedBox(height: 12),

          _buildCopyRow(context, accountType, accountNumber),
          const SizedBox(height: 8),
          _buildCopyRow(context, 'CCI Interbancario', cciNumber),
        ],
      ),
    );
  }

  Widget _buildCopyRow(BuildContext context, String label, String number) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 11)),
            Text(number, style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Clipboard.setData(ClipboardData(text: number.replaceAll('-', '').replaceAll(' ', '')));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('📋 Copiado al portapapeles: $number'), duration: const Duration(seconds: 2)),
            );
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white12),
            ),
            child: const Row(
              children: [
                Icon(Icons.copy_rounded, color: AppTheme.primaryCyan, size: 14),
                SizedBox(width: 4),
                Text('Copiar', style: TextStyle(color: AppTheme.primaryCyan, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChannelCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
  }) {
    final cardBg = AppTheme.cardColor(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: badgeColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(title,
                          style: TextStyle(
                              color: AppTheme.textPrimary(context),
                              fontSize: 13,
                              fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(badge, style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
