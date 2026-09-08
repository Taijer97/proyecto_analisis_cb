import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/network/websocket_provider.dart';
import '../../../core/network/websocket_service.dart';
import 'providers/credit_providers.dart';
import 'tabs/home_tab.dart';
import 'tabs/credits_tab.dart';
import 'tabs/schedule_tab.dart';
import 'tabs/profile_tab.dart';

class ClientDashboardScreen extends ConsumerStatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  ConsumerState<ClientDashboardScreen> createState() =>
      _ClientDashboardScreenState();
}

class _ClientDashboardScreenState
    extends ConsumerState<ClientDashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _themeIconController;

  @override
  void initState() {
    super.initState();
    _themeIconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Conectar WebSocket después del primer frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dni = ref.read(currentDniProvider);
      connectWebSocket(ref, dni);
    });
  }

  @override
  void dispose() {
    _themeIconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creditsAsync = ref.watch(clientCreditsProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final dataSource = ref.watch(dataSourceProvider);
    final wsState = ref.watch(wsConnectionStateProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Image.asset(
              'assets/logo-cb.png',
              height: 32,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.account_balance_wallet_rounded,
                color: AppTheme.primaryCyan,
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            // Indicador de estado de conexión
            _buildConnectionBadge(wsState, dataSource),
          ],
        ),
        actions: [
          // ── Dark / Light Toggle ──────────────────────────────────
          Tooltip(
            message: isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
            child: GestureDetector(
              onTap: () async {
                HapticFeedback.lightImpact();
                if (isDark) {
                  _themeIconController.forward();
                } else {
                  _themeIconController.reverse();
                }
                await ref.read(themeModeProvider.notifier).toggle();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppTheme.primaryCyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white24
                        : AppTheme.primaryCyan.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RotationTransition(
                      turns: Tween(begin: 0.0, end: 0.5)
                          .animate(CurvedAnimation(
                              parent: _themeIconController,
                              curve: Curves.easeInOut)),
                      child: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        size: 16,
                        color: isDark ? Colors.white70 : AppTheme.primaryCyan,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isDark ? 'Oscuro' : 'Claro',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : AppTheme.primaryCyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Refresh ──────────────────────────────────────────────
          IconButton(
            icon: Icon(Icons.refresh_rounded,
                color: isDark ? Colors.white70 : const Color(0xFF64748B)),
            tooltip: 'Actualizar Créditos',
            onPressed: () {
              HapticFeedback.mediumImpact();
              final dni = ref.read(currentDniProvider);
              connectWebSocket(ref, dni);
              ref.read(clientCreditsProvider.notifier).invalidateAndRefresh();
            },
          ),

          // ── Notificaciones ───────────────────────────────────────
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.notifications_none_rounded,
                    color: isDark ? Colors.white : const Color(0xFF0F172A)),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.emeraldGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                      '🔔 Tu cuota fue procesada correctamente en planilla.'),
                  backgroundColor: isDark ? AppTheme.surface : Colors.white,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),

      // ── Body ──────────────────────────────────────────────────────────────
      body: creditsAsync.when(
        data: (credits) {
          final tabs = [
            HomeTab(credits: credits),
            CreditsTab(credits: credits),
            ScheduleTab(credits: credits),
            ProfileTab(credits: credits),
          ];
          return IndexedStack(index: _currentIndex, children: tabs);
        },
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.primaryCyan),
              const SizedBox(height: 16),
              Text(
                'Cargando tu estado de cuenta…',
                style: TextStyle(color: AppTheme.textSecondary(context)),
              ),
            ],
          ),
        ),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off_rounded,
                    color: AppTheme.roseRed, size: 56),
                const SizedBox(height: 16),
                Text(
                  'No se pudo sincronizar',
                  style: TextStyle(
                    color: AppTheme.textPrimary(context),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Revisa tu conexión a internet e inténtalo nuevamente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary(context)),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryCyan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    final dni = ref.read(currentDniProvider);
                    connectWebSocket(ref, dni);
                    ref.read(clientCreditsProvider.notifier).invalidateAndRefresh();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),

      // ── Bottom Navigation ─────────────────────────────────────────────────
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          setState(() => _currentIndex = index);
        },
        backgroundColor:
            isDark ? const Color(0xFF0B1120) : AppTheme.surfaceWhite,
        indicatorColor: AppTheme.primaryCyan.withValues(alpha: 0.15),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        animationDuration: const Duration(milliseconds: 350),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined,
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
            selectedIcon:
                const Icon(Icons.home_rounded, color: AppTheme.primaryCyan),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined,
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
            selectedIcon: const Icon(Icons.account_balance_wallet_rounded,
                color: AppTheme.primaryCyan),
            label: 'Mis Créditos',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined,
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
            selectedIcon: const Icon(Icons.calendar_today_rounded,
                color: AppTheme.primaryCyan),
            label: 'Cronograma',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded,
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
            selectedIcon: const Icon(Icons.person_rounded,
                color: AppTheme.primaryCyan),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  /// Badge compacto que muestra el estado de conexión y origen de datos
  Widget _buildConnectionBadge(
      AsyncValue<WsConnectionState> wsState, DataSource dataSource) {

    final WsConnectionState ws;
    switch (wsState) {
      case AsyncData(:final value):
        ws = value;
      default:
        ws = WsConnectionState.disconnected;
    }
    final Color dotColor;
    final String label;

    if (ws == WsConnectionState.connected) {
      dotColor = AppTheme.emeraldGreen;
      label = 'En vivo';
    } else if (dataSource == DataSource.cache || dataSource == DataSource.cacheFresh) {
      dotColor = AppTheme.amberGold;
      label = 'Caché';
    } else if (ws == WsConnectionState.reconnecting || ws == WsConnectionState.connecting) {
      dotColor = AppTheme.amberGold;
      label = 'Conectando…';
    } else {
      dotColor = AppTheme.roseRed;
      label = 'Sin conexión';
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: dotColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dotColor.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: dotColor.withValues(alpha: 0.5),
                    blurRadius: 4,
                    spreadRadius: 1)
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
                color: dotColor, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
