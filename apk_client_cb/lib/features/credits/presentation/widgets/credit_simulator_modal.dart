import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/credit_models.dart';

class CreditSimulatorModal extends StatefulWidget {
  final CreditAccount credit;

  const CreditSimulatorModal({super.key, required this.credit});

  static void show(BuildContext context, CreditAccount credit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => CreditSimulatorModal(credit: credit),
    );
  }

  @override
  State<CreditSimulatorModal> createState() => _CreditSimulatorModalState();
}

class _CreditSimulatorModalState extends State<CreditSimulatorModal> {
  double _montoSolicitado = 5000;
  int _mesesPlazo = 12;

  double get _tasaAnual => widget.credit.tasaInteres;

  double get _cuotaMensualEstimada {
    final i = (_tasaAnual / 100) / 12;
    final n = _mesesPlazo;
    if (i == 0) return _montoSolicitado / n;
    final pow = (1 + i) * n;
    final cuota = _montoSolicitado * (i * pow) / (pow - 1);
    return cuota.isFinite ? cuota : (_montoSolicitado * 1.15 / n);
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppTheme.bgColor(context);
    final textPrimary = AppTheme.textPrimary(context);
    final drag = AppTheme.dragHandle(context);
    final border = AppTheme.borderColor(context);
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.calculate_outlined,
                      color: AppTheme.primaryCyan, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Simulador de Ampliación',
                          style: TextStyle(
                              color: textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.bold)),
                      Text('Calcula tu cuota mensual estimada',
                          style: TextStyle(
                              color: AppTheme.textSecondary(context),
                              fontSize: 12)),
                    ],
                  ),
                ),
              ]),
            ),

            Divider(color: border, height: 20),

            // ── Body ────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                children: [
                  // Slider Monto
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration:
                        AppTheme.adaptiveGlassDecoration(context, borderRadius: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Monto a Solicitar',
                                style: TextStyle(
                                    color:
                                        AppTheme.textSecondary(context),
                                    fontSize: 13)),
                            Text(
                              'S/ ${_montoSolicitado.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  color: AppTheme.primaryCyan,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Slider(
                          value: _montoSolicitado,
                          min: 1000,
                          max: 25000,
                          divisions: 48,
                          activeColor: AppTheme.primaryCyan,
                          inactiveColor: isDark
                              ? Colors.white12
                              : const Color(0xFFCBD5E1),
                          onChanged: (val) {
                            HapticFeedback.selectionClick();
                            setState(() => _montoSolicitado = val);
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('S/ 1,000',
                                style: TextStyle(
                                    color: AppTheme.textSecondary(context),
                                    fontSize: 11)),
                            Text('S/ 25,000',
                                style: TextStyle(
                                    color: AppTheme.textSecondary(context),
                                    fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Selector Meses
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration:
                        AppTheme.adaptiveGlassDecoration(context, borderRadius: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Plazo de Pago',
                                style: TextStyle(
                                    color:
                                        AppTheme.textSecondary(context),
                                    fontSize: 13)),
                            Text('$_mesesPlazo Meses',
                                style: const TextStyle(
                                    color: AppTheme.emeraldGreen,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [6, 12, 18, 24, 36].map((meses) {
                            final selected = _mesesPlazo == meses;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _mesesPlazo = meses);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppTheme.emeraldGreen
                                      : (isDark
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFFE2E8F0)),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? AppTheme.emeraldGreen
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Text(
                                  '$meses m',
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : AppTheme.textSecondary(context),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Resultado
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _cuotaMensualEstimada),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (context, value, _) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: isDark
                            ? AppTheme.glassBoxDecoration(
                                borderRadius: 18,
                                borderColor: AppTheme.primaryCyan
                                    .withValues(alpha: 0.5),
                                gradientColors: const [
                                  Color(0xFF0F2B48),
                                  Color(0xFF0F172A)
                                ])
                            : BoxDecoration(
                                color: AppTheme.primaryCyan,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                      color: AppTheme.primaryCyan
                                          .withValues(alpha: 0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 6))
                                ],
                              ),
                        child: Column(children: [
                          Text(
                            'CUOTA MENSUAL ESTIMADA',
                            style: TextStyle(
                                color: isDark
                                    ? AppTheme.primaryCyan
                                    : Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'S/ ${value.toStringAsFixed(2)}',
                            style: TextStyle(
                                color: isDark ? Colors.white : Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'TEA de referencia: $_tasaAnual% • Planilla',
                            style: TextStyle(
                                color: isDark
                                    ? Colors.white60
                                    : Colors.white.withValues(alpha: 0.8),
                                fontSize: 12),
                          ),
                        ]),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),

            // ── Bottom Action ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryCyan,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor:
                        AppTheme.primaryCyan.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            '✅ Solicitud enviada para S/ ${_montoSolicitado.toStringAsFixed(0)} a $_mesesPlazo meses. Tu asesor revisará tu capacidad de descuento.'),
                        backgroundColor: AppTheme.emeraldGreen,
                        duration: const Duration(seconds: 4),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_rounded, size: 20),
                  label: const Text(
                    'SOLICITAR AMPLIACIÓN',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 0.8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
