// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Connectivity, cache, biometrics, and background service methods
/// for _DashboardScreenState.
extension DashboardConnectivity on _DashboardScreenState {

  Future<void> _initBackgroundExecution() async {
    if (!Platform.isAndroid) return;
    try {
      const androidConfig = FlutterBackgroundAndroidConfig(
        notificationTitle: "CB Campo",
        notificationText: "El aplicativo se está ejecutando en segundo plano",
        notificationImportance: AndroidNotificationImportance.normal,
        notificationIcon: AndroidResource(name: 'icono_cb', defType: 'mipmap'),
      );

      bool initialized = await FlutterBackground.initialize(androidConfig: androidConfig);
      if (initialized) {
        await FlutterBackground.enableBackgroundExecution();
        debugPrint('Flutter Background: Servicio de segundo plano activado');
      }
    } catch (e) {
      debugPrint('Flutter Background: Error al activar servicio de segundo plano: $e');
    }
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(minutes: 10), _handleInactivityLogout);
  }

  void _handleInactivityLogout() async {
    _inactivityTimer?.cancel();
    if (!mounted) return;

    try {
      if (Platform.isAndroid) {
        await FlutterBackground.disableBackgroundExecution();
      }
    } catch (_) {}

    await ref.read(authProvider.notifier).logout();

    if (mounted) {
      CustomAlert.show(
        context,
        title: 'Sesión Expirada',
        message: 'Tu sesión fue cerrada por inactividad de 10 minutos.',
        type: AlertType.info,
        duration: const Duration(seconds: 5),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  void _loadSearchPreference() async {
    final storage = ref.read(secureStorageProvider);
    final val = await storage.read(key: 'prefer_local_search');
    final valMonto = await storage.read(key: 'monto_no_afecto');
    if (mounted) {
      setState(() {
        _preferLocalSearch = val != 'false';
        if (valMonto != null) {
          _montoNoAfectoConfigured = double.tryParse(valMonto) ?? 300.0;
        }
      });
    }
  }

  void _checkBiometricStatus() async {
    final biometricService = ref.read(biometricServiceProvider);
    final hasHardware = await biometricService.isBiometricAvailable();
    final enabled = await biometricService.isBiometricEnabled();
    final displayInfo = await biometricService.getDisplayInfo();
    if (mounted) {
      setState(() {
        _hasBiometricHardware = hasHardware;
        _isBiometricEnabled = enabled;
        _biometricLabel = displayInfo.label;
        _biometricIcon = displayInfo.icon;
        _biometricType = displayInfo.type;
      });
    }
  }

  Future<void> _loadUserSedeAndRefreshProfile() async {
    final storage = ref.read(secureStorageProvider);
    final val = await storage.read(key: 'user_sede') ?? await storage.read(key: 'user_region');
    if (val != null && mounted) {
      setState(() {
        _userRegion = val;
      });
    }

    try {
      final username = await storage.read(key: 'username');
      if (username == null) return;

      final dioClient = ref.read(dioClientProvider);
      final res = await dioClient.dio.get('/auth/me', queryParameters: {'username': username});
      if (res.statusCode == 200 && res.data != null) {
        final data = res.data;
        String? sedeName;
        if (data['sede'] != null && data['sede'] is Map) {
          sedeName = data['sede']['nombre'];
        } else if (data['sede_nombre'] != null) {
          sedeName = data['sede_nombre'].toString();
        }

        if (sedeName != null && mounted) {
          setState(() {
            _userRegion = sedeName!;
          });
          await storage.write(key: 'user_sede', value: sedeName);
        }
      }
    } catch (e) {
      debugPrint('Dashboard: No se pudo refrescar perfil: $e');
    }
  }

  Future<void> _updateConnectionStatus(dynamic results) async {
    bool hasNetwork = false;
    if (results is List) {
      hasNetwork = results.isNotEmpty && !results.contains(ConnectivityResult.none);
    } else if (results is ConnectivityResult) {
      hasNetwork = results != ConnectivityResult.none;
    }

    if (!hasNetwork) {
      if (mounted) {
        setState(() {
          _isOnline = false;
        });
      }
      return;
    }

    // Verify true internet access via captive portal HTTP request (generate_204)
    bool online = false;
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(milliseconds: 1500);
      final request = await client.getUrl(Uri.parse('https://clients3.google.com/generate_204'));
      final response = await request.close();
      online = response.statusCode == 204;
      client.close();
    } catch (_) {
      online = false;
    }

    if (mounted) {
      setState(() {
        _isOnline = online;
      });
    }
  }

  Future<void> _loadCacheCounts() async {
    final db = ref.read(localDatabaseProvider);
    try {
      final clients = await db.select(db.clientes).get();
      final credits = await db.select(db.creditos).get();
      final pending = await db.getPendingSyncQueue();
      
      if (mounted) {
        setState(() {
          _cachedClientsCount = clients.length;
          _cachedCreditsCount = credits.length;
          _pendingSyncCount = pending.length;
        });
      }
    } catch (e) {
      debugPrint('Error loading cache counts: $e');
    }
  }
}
