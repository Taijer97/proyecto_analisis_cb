import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/credit_models.dart';
import '../../domain/contract_detail_models.dart';
import '../widgets/credit_detail_modal.dart';
import '../widgets/contract_detail_modal.dart';
import '../widgets/payment_modal.dart';
import '../widgets/credit_simulator_modal.dart';
import '../providers/credit_providers.dart';

class HomeTab extends ConsumerStatefulWidget {
  final List<CreditAccount> credits;

  const HomeTab({super.key, required this.credits});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.credits.isEmpty) {
      return _buildEmptyState(context);
    }

    // Filtrar créditos vigentes/pendientes
    final vigentes = widget.credits.where((c) => c.estado != 'Cancelado').toList();
    final activeList = vigentes.isNotEmpty ? vigentes : widget.credits;

    // Asegurar que el índice esté dentro del rango
    if (_selectedIndex >= activeList.length) {
      _selectedIndex = 0;
    }

    final selectedCredit = activeList[_selectedIndex];
    final proxima = selectedCredit.proximaCuota;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Saludo & Sede Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, socio(a)',
                  style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 13),
                ),
                Text(
                  selectedCredit.cliente.nombres,
                  style: TextStyle(
                    color: AppTheme.textPrimary(context),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: AppTheme.primaryCyan, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'Socio Al Día',
                    style: TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── SECTOR SELECTOR DE CRÉDITOS VIGENTES ───────────────────────────
        if (activeList.length > 1) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TUS CRÉDITOS VIGENTES',
                style: TextStyle(
                  color: AppTheme.primaryCyan,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              Text(
                '${activeList.length} Créditos Activos',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Horizontal Carousel de Créditos
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: activeList.length,
              itemBuilder: (context, index) {
                final creditItem = activeList[index];
                final isSelected = index == _selectedIndex;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  child: Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryCyan : Colors.white12,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryCyan.withValues(alpha: 0.25),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Contrato #${creditItem.numeroContrato}',
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.emeraldGreen.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'VIGENTE',
                                style: TextStyle(
                                  color: AppTheme.emeraldGreen,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'S/ ${creditItem.saldoPendiente.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppTheme.primaryCyan,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Monto Orig: S/ ${creditItem.montoPrestado.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // ── HERO DETAIL CARD DEL CRÉDITO SELECCIONADO ──────────────────────
        Container(
          padding: const EdgeInsets.all(22),
          decoration: AppTheme.glassBoxDecoration(
            borderRadius: 24,
            borderColor: AppTheme.primaryCyan.withValues(alpha: 0.5),
            gradientColors: [
              const Color(0xFF0284C7),
              const Color(0xFF0F172A),
              const Color(0xFF0D9488),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CRÉDITO SELECCIONADO #${_selectedIndex + 1}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    'Contrato ${selectedCredit.numeroContrato}',
                    style: const TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              const Text(
                'Saldo Pendiente a la Fecha',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'S/ ${selectedCredit.saldoPendiente.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'de S/ ${selectedCredit.montoPrestado.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Progress Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progreso de Pago (${(selectedCredit.porcentajePagado * 100).toStringAsFixed(0)}%)',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '${selectedCredit.cuotasPagadas}/${selectedCredit.cuotasTotales} cuotas',
                        style: const TextStyle(
                          color: AppTheme.primaryCyan,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: selectedCredit.porcentajePagado,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.emeraldGreen),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Próxima Cuota Banner
              if (proxima != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.emeraldGreen.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.emeraldGreen.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.event_repeat_rounded, color: AppTheme.emeraldGreen, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Próxima Cuota Pendiente a Vencer',
                              style: TextStyle(color: Colors.white54, fontSize: 11),
                            ),
                            Text(
                              'Cuota #${proxima.numeroCuota} — Vencimiento: ${proxima.fechaVencimiento}',
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'S/ ${proxima.montoCuota.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppTheme.emeraldGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: AppTheme.primaryCyan, size: 22),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Estado de Cuotas del Crédito', style: TextStyle(color: Colors.white54, fontSize: 11)),
                            Text('Cuotas al día / Crédito en orden', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Botón rápido de Pago
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emeraldGreen,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: AppTheme.emeraldGreen.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    PaymentModal.show(context, selectedCredit);
                  },
                  icon: const Icon(Icons.payment_rounded, size: 18),
                  label: const Text('PAGAR CUOTA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Quick Actions Grid para el crédito seleccionado
        Text(
          'ACCIONES RÁPIDAS',
          style: TextStyle(
            color: AppTheme.primaryCyan,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                context,
                icon: Icons.payments_outlined,
                title: 'Opciones de Pago',
                subtitle: 'Cuentas / Planilla',
                color: AppTheme.emeraldGreen,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  PaymentModal.show(context, selectedCredit);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(
                context,
                icon: Icons.description_outlined,
                title: 'Ver Contrato',
                subtitle: 'Detalle de crédito',
                color: AppTheme.primaryBlue,
                onTap: () {
                  HapticFeedback.lightImpact();
                  _verDetalleContratoOficial(context, ref, selectedCredit);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                context,
                icon: Icons.calculate_outlined,
                title: 'Simular Ampliación',
                subtitle: 'Nuevo crédito',
                color: AppTheme.amberGold,
                onTap: () {
                  HapticFeedback.lightImpact();
                  CreditSimulatorModal.show(context, selectedCredit);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(
                context,
                icon: Icons.support_agent_rounded,
                title: 'Contactar Asesor',
                subtitle: 'Sede Pucallpa',
                color: AppTheme.primaryCyan,
                onTap: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('📞 Asesor COOPERATIVA CB: 961 824 512'),
                      backgroundColor: AppTheme.primaryCyan,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppTheme.cardColor(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: color.withValues(alpha: 0.15),
        highlightColor: color.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(title,
                  style: TextStyle(
                      color: AppTheme.textPrimary(context),
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(
                      color: AppTheme.textSecondary(context), fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_rounded,
                size: 64,
                color: AppTheme.textSecondary(context).withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(
              'No registras créditos activos',
              style: TextStyle(
                  color: AppTheme.textPrimary(context),
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Solicita tu primer préstamo por convenio con la COOPERATIVA CB.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verDetalleContratoOficial(BuildContext context, WidgetRef ref, CreditAccount credit) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryCyan),
      ),
    );

    try {
      final api = ref.read(apiClientProvider);
      final response = await api.get('/credits/${credit.cliente.dni}/detalle');

      if (context.mounted) Navigator.pop(context); // Close loader

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final detalleListRaw = data['detalle'] as List? ?? [];
        final detalles = detalleListRaw.map((d) => ContractDetail.fromJson(d)).toList();

        if (detalles.isNotEmpty) {
          // Find matching contract ID or default to first
          final matched = detalles.firstWhere(
            (d) => d.idCredito.toString() == credit.numeroContrato.toString(),
            orElse: () => detalles.first,
          );
          if (context.mounted) {
            ContractDetailModal.show(context, matched);
          }
        } else {
          if (context.mounted) {
            CreditDetailModal.show(context, credit);
          }
        }
      } else {
        if (context.mounted) {
          CreditDetailModal.show(context, credit);
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error al consultar detalle en API Jamuywasi: $e');
      if (context.mounted) Navigator.pop(context); // Close loader
      if (context.mounted) {
        CreditDetailModal.show(context, credit);
      }
    }
  }
}
