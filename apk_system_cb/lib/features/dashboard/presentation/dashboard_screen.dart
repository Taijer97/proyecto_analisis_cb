import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/custom_alert.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../../auth/presentation/login_screen.dart';
import '../../config/data/jamuywasi_offline_service.dart';
import '../../config/data/sede_download_manager.dart';
import '../../config/presentation/sedes_download_screen.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_background/flutter_background.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../boleta/providers/boleta_qr_provider.dart';
import '../../boleta/providers/boleta_providers.dart';
import '../../boleta/domain/boleta_priority_evaluator.dart';
import '../../boleta/presentation/boleta_qr_scanner_screen.dart';
import '../../boleta/presentation/widgets/evaluacion_desglose.dart';
import '../../../core/services/share_intent_service.dart';

// Standalone widget imports
import 'widgets/arc_progress_painter.dart';
import 'widgets/money_center_info.dart';
import 'widgets/cuotas_center_info.dart';
import 'widgets/shimmer_block.dart';

// Part files — extensions of _DashboardScreenState
part 'dashboard_connectivity.dart';
part 'dashboard_search.dart';
part 'dashboard_dialogs.dart';
part 'dashboard_tabs_mobile.dart';
part 'dashboard_tabs_tablet.dart';
part 'dashboard_shared_widgets.dart';
part 'dashboard_utils.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  int _currentTab = 0;
  final _dniSearchController = TextEditingController();

  // Calculator inputs
  final _ingresoController = TextEditingController();
  final _descuentoController = TextEditingController();
  final _montoNoAfectoController = TextEditingController();
  final _descuentoCbController = TextEditingController();
  final _montoNuevoController = TextEditingController();
  final _mesesNuevoController = TextEditingController();
  final _cuotaNuevoController = TextEditingController();

  // Connectivity
  bool _isOnline = true;
  StreamSubscription? _connectivitySubscription;
  Timer? _connectivityTimer;

  // Profile & Cache details
  String _userRegion = 'General';
  bool _isBiometricEnabled = false;
  bool _hasBiometricHardware = false;
  String _biometricLabel = 'Huella Dactilar';
  IconData _biometricIcon = Icons.fingerprint_rounded;
  bool _preferLocalSearch = true; // default value
  bool _evaluacionBoletaPrioridad = true; // Evaluacion por prioridad de boleta QR/PDF
  bool _restarDescuentosIgnorados = true; // Restar descuentos ignorados (debajo de MultipleCB)
  bool _qrLecturaAutomatica = true; // false = el QR de boleta va directo al captcha manual
  bool _isUpdateDialogOpen = false;
  Timer? _inactivityTimer;

  // Search Results
  bool _hasShownWelcome = false;
  bool _isSearching = false;
  String? _searchError;
  Map<String, dynamic>? _creditData; // Current active/selected credit
  List<dynamic>? _searchResults;      // List of all credits found
  Map<String, dynamic>? _clientInfo; // Info about the found client
  Map<String, dynamic>? _ugelData;   // Info about the client's UGEL contract/income

  // Evaluation Results
  double? _calculatedLiquidez;
  String? _evaluationStatus;
  String? _evaluationMessage;
  Color? _evaluationColor;
  double _montoNoAfectoConfigured = 0.0;

  // Cooperativa CB Pending Loans
  List<dynamic>? _pendingLoans;
  bool _isLoadingPendingLoans = false;

  // UX Animation
  AnimationController? _pulseController;
  Animation<double>? _pulseAnim;
  int _tabKey = 0; // used to rebuild AnimatedSwitcher

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController!, curve: Curves.easeInOut),
    );
    Future.microtask(() {
      ref.read(webSocketClientProvider).connect(
        onMessageReceived: (payload) {
          if (payload['event'] == 'push_notification') {
            final data = payload['data'];
            _showNotificationDialog(data['titulo'], data['mensaje']);
          }
        }
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Instantiate SyncEngine to begin monitoring connectivity and run periodic GPS sync
      ref.read(syncEngineProvider);

      if (!_hasShownWelcome) {
        _showFloatingWelcomeAlert();
        _hasShownWelcome = true;
      }
    });

    // Initialize connection status monitoring
    Connectivity().checkConnectivity().then((results) {
      _updateConnectionStatus(results);
    });
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      _updateConnectionStatus(results);
    });
    // Periodically verify internet connection status every 5 seconds
    _connectivityTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final results = await Connectivity().checkConnectivity();
      await _updateConnectionStatus(results);
    });

    // Load sede from secure storage and refresh from server
    _loadUserSedeAndRefreshProfile();

    // Check for active announcement on dashboard load
    _checkActiveAnnouncement();
    _checkAppUpdate();

    // Load initial cache counts
    _loadCacheCounts();
    _checkBiometricStatus();
    _loadSearchPreference();
    _initBackgroundExecution();
    _resetInactivityTimer();

    // Imagen/PDF compartido desde otra app ("Compartir" → Analisis CB): se atiende
    // lo que llegó antes de iniciar sesión y lo que llegue con la app abierta.
    ShareIntentService.instance.pending.addListener(_onSharedFileReceived);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSharedFileReceived());
  }

  void _onSharedFileReceived() {
    if (!mounted || _isOpeningSharedFile) return;
    final file = ShareIntentService.instance.take();
    if (file != null) _openSharedFile(file);
  }

  bool _isOpeningSharedFile = false;

  /// PDF o imagen → se busca el QR de la boleta y se sigue el flujo del QR
  /// (no se leen los datos directo del PDF). Si la boleta se usa, se consulta su DNI.
  Future<void> _openSharedFile(SharedFile file) async {
    final Widget? screen = file.isPdf
        ? BoletaQrScannerScreen(initialPdfPath: file.path)
        : file.isImage
            ? BoletaQrScannerScreen(initialImagePath: file.path)
            : null;
    if (screen == null) {
      CustomAlert.show(
        context,
        title: 'Archivo no compatible',
        message: 'Solo se pueden analizar boletas en PDF o imágenes con el código QR de la boleta.',
        type: AlertType.warning,
      );
      return;
    }

    _isOpeningSharedFile = true;
    try {
      _resetInactivityTimer();
      final used = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => screen),
      );
      if (used == true && mounted) {
        final boleta = ref.read(boletaQrProvider);
        if (boleta != null && boleta.dni.isNotEmpty) {
          _dniSearchController.text = boleta.dni;
          await _queryDniOnline();
        }
      }
    } finally {
      _isOpeningSharedFile = false;
      // Si llegó otro archivo mientras se analizaba este, se abre ahora
      if (mounted && ShareIntentService.instance.pending.value != null) _onSharedFileReceived();
    }
  }

  @override
  void dispose() {
    ShareIntentService.instance.pending.removeListener(_onSharedFileReceived);
    WidgetsBinding.instance.removeObserver(this);
    _connectivityTimer?.cancel();
    _connectivitySubscription?.cancel();
    _pulseController?.dispose();
    _dniSearchController.dispose();
    _ingresoController.dispose();
    _descuentoController.dispose();
    _montoNoAfectoController.dispose();
    _descuentoCbController.dispose();
    _montoNuevoController.dispose();
    _mesesNuevoController.dispose();
    _cuotaNuevoController.dispose();
    _inactivityTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('DashboardScreen: App retornó del segundo plano. Restableciendo conexión...');
      _resetInactivityTimer();
      
      // 1. Chequeo inmediato de conectividad
      Connectivity().checkConnectivity().then((results) {
        _updateConnectionStatus(results);
      });

      // 2. Reconexión WebSocket (forzada con desconexión limpia previa)
      final wsClient = ref.read(webSocketClientProvider);
      wsClient.disconnect();
      wsClient.connect(
        onMessageReceived: (payload) {
          if (payload['event'] == 'push_notification') {
            final data = payload['data'];
            _showNotificationDialog(data['titulo'], data['mensaje']);
          }
        }
      );

      // 3. Ciclo de sincronización y refresh de caches
      ref.read(syncEngineProvider).triggerSync();
      _loadCacheCounts();
      _loadUserSedeAndRefreshProfile();

      // 4. Chequear comunicados y actualizaciones al resumir
      _checkActiveAnnouncement();
      _checkAppUpdate();
    }
  }

  @override 
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isLandscapeTablet = screenWidth >= 720 && MediaQuery.of(context).orientation == Orientation.landscape;

    final Widget dashboardChild;
    if (isLandscapeTablet) {
      dashboardChild = Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Row(
          children: [
            _buildTabletSidebar(context, authState),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Active Background Download Banner
                      _buildActiveDownloadBanner(context),
                      
                      // DNI Lookup Search Card - Only visible in Inicio (Tab 0)
                      if (_currentTab == 0) ...[
                        _buildTabletSearchBox(context),
                        if (_searchError != null) ...[
                          SizedBox(height: 12),
                          Text(_searchError!, style: TextStyle(color: Colors.redAccent, fontSize: 12), textAlign: TextAlign.center),
                        ],
                        SizedBox(height: 24),
                      ],
                      
                      // Render corresponding tab content based on search results
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.04),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(_tabKey),
                          child: _currentTab == 4
                            ? _buildProfileTabTablet()
                            : _currentTab == 3
                              ? _buildSettingsTabTablet()
                              : _isSearching
                                ? _buildSearchingShimmer()
                                : _searchResults == null
                                  ? _buildTabletWelcomeScreen()
                                  : _buildActiveTabContentTablet(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      dashboardChild = Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Image.asset(
          'assets/logo-cb.png',
          height: 36,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Text('COOPERATIVA CB', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1691D5)));
          },
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _isOnline ? Colors.teal.withAlpha(30) : Colors.redAccent.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isOnline ? Colors.teal.withAlpha(100) : Colors.redAccent.withAlpha(100),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _isOnline ? Colors.teal : Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6),
                Text(
                  _isOnline ? 'ONLINE' : 'OFFLINE',
                  style: TextStyle(
                    color: _isOnline ? Colors.teal : Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'Mi Perfil',
            child: IconButton(
              icon: Icon(Icons.person_rounded, color: Color(0xFF1691D5)),
              onPressed: () {
                setState(() {
                  _currentTab = 4;
                  _tabKey++;
                });
                _loadCacheCounts();
              },
            ),
          ),
          Tooltip(
            message: 'Cerrar sesión',
            child: IconButton(
              icon: Icon(Icons.logout_rounded, color: Colors.redAccent),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final confirmed = await CustomConfirmDialog.show(
                  context,
                  title: 'Cerrar Sesión',
                  message: '¿Deseas cerrar la sesión activa del asesor?',
                  confirmLabel: 'Cerrar Sesión',
                  cancelLabel: 'Cancelar',
                  icon: Icons.logout_rounded,
                  iconColor: Colors.redAccent,
                  confirmColor: Colors.redAccent,
                );
                if (confirmed == true) {
                  await ref.read(authProvider.notifier).logout();
                  if (mounted) {
                    navigator.pushReplacement(
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Active Background Download Banner
              Builder(
                builder: (context) {
                  final activeTask = ref.read(sedeDownloadProvider.notifier).activeTask;
                  ref.watch(sedeDownloadProvider);
                  if (activeTask != null && activeTask.isDownloading) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.4)),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const SedesDownloadScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1691D5)),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Descargando ${activeTask.sedeNombre}: ${activeTask.procesados} / ${activeTask.total} créditos (${(activeTask.progress * 100).toInt()}%)',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, color: Color(0xFF1691D5), size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              // DNI Lookup Search Card - Only visible in Inicio (Tab 0)
              if (_currentTab == 0) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _dniSearchController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                          decoration: InputDecoration(
                            hintText: 'Buscar por DNI del cliente...',
                            hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 13),
                            prefixIcon: Icon(Icons.search, color: const Color(0xFF1691D5), size: 18),
                            suffixIcon: (_dniSearchController.text.isNotEmpty || _searchResults != null || _creditData != null)
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                                    tooltip: 'Limpiar datos y comenzar de cero',
                                    onPressed: _resetSearchAndState,
                                  )
                                : null,
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1691D5),
                          foregroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _isSearching ? null : _queryDniOnline,
                        child: _isSearching
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.surfaceContainerHigh),
                              )
                            : Icon(Icons.send_rounded, size: 18),
                      ),
                      if (_searchResults != null || _creditData != null || _dniSearchController.text.isNotEmpty) ...[
                        SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Limpiar todo y comenzar de cero',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.15),
                            foregroundColor: Colors.redAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.all(12),
                          ),
                          icon: Icon(Icons.cleaning_services_rounded, size: 20),
                          onPressed: _resetSearchAndState,
                        ),
                      ],
                    ],
                  ),
                ),

                if (_searchError != null) ...[
                  SizedBox(height: 12),
                  Text(_searchError!, style: TextStyle(color: Colors.redAccent, fontSize: 12), textAlign: TextAlign.center),
                ],
                SizedBox(height: 20),
              ],

              // Render corresponding tab content based on search results
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_tabKey),
                  child: _currentTab == 4
                    ? _buildProfileTab()
                    : _currentTab == 3
                      ? _buildSettingsTab()
                      : _isSearching
                        ? _buildSearchingShimmer()
                        : _searchResults == null
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40.0),
                              child: Column(
                                children: [
                                  ScaleTransition(
                                    scale: _pulseAnim ?? const AlwaysStoppedAnimation(1.0),
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF1691D5).withValues(alpha: 0.08),
                                        border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.2), width: 1.5),
                                      ),
                                      child: Icon(Icons.person_search_rounded, size: 38, color: Color(0xFF1691D5)),
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Busca un cliente por DNI',
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.w600),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Ingresa el número de documento\npara cargar el reporte de crédito.',
                                    style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : _buildActiveTabContent(),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openQrScanner,
        elevation: 6,
        shape: const CircleBorder(),
        backgroundColor: Colors.transparent,
        child: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF1691D5), Color(0xFF0D6EFD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x551691D5),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6.0,
        clipBehavior: Clip.antiAlias,
        elevation: 8,
        color: Theme.of(context).cardColor,
        child: SizedBox(
          height: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Inicio',
              ),
              _buildBottomNavItem(
                index: 1,
                icon: Icons.visibility_outlined,
                activeIcon: Icons.visibility_rounded,
                label: 'Ver',
              ),
              const SizedBox(width: 44),
              _buildBottomNavItem(
                index: 2,
                icon: Icons.analytics_outlined,
                activeIcon: Icons.analytics_rounded,
                label: 'Análisis',
              ),
              _buildBottomNavItem(
                index: 3,
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: 'Ajustes',
              ),
            ],
          ),
        ),
      ),
    );
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetInactivityTimer(),
      onPointerMove: (_) => _resetInactivityTimer(),
      child: dashboardChild,
    );
  }

  Widget _buildBottomNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final bool isSelected = _currentTab == index;
    final color = isSelected
        ? const Color(0xFF1691D5)
        : (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B));

    return InkWell(
      onTap: () {
        setState(() {
          _currentTab = index;
          _tabKey++;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: color,
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
