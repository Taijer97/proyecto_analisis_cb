import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_theme.dart';
import '../../credits/presentation/providers/credit_providers.dart';
import '../../credits/presentation/client_dashboard_screen.dart';
import '../../../core/utils/device_utils.dart';
import 'client_register_screen.dart';

class ClientAuthScreen extends ConsumerStatefulWidget {
  const ClientAuthScreen({super.key});

  @override
  ConsumerState<ClientAuthScreen> createState() => _ClientAuthScreenState();
}

class _ClientAuthScreenState extends ConsumerState<ClientAuthScreen> {
  final _dniController = TextEditingController();
  final _pinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final LocalAuthentication _localAuth = LocalAuthentication();
  
  bool _isLoading = false;
  bool _obscurePin = true;
  bool _canCheckBiometrics = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricSupport();
    _loadSavedDni();
  }

  Future<void> _checkBiometricSupport() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      setState(() {
        _canCheckBiometrics = isAvailable && isDeviceSupported;
      });
    } catch (_) {}
  }

  Future<void> _loadSavedDni() async {
    final storage = ref.read(storageServiceProvider);
    final savedDni = await storage.getDni();
    if (savedDni != null && savedDni.isNotEmpty) {
      _dniController.text = savedDni;
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final dni = _dniController.text.trim();
    final pin = _pinController.text.trim();

    try {
      final deviceDetails = await DeviceUtils.getDeviceHardwareDetails();
      final deviceStr = deviceDetails['model'] ?? 'Dispositivo Móvil';
      final deviceId = deviceDetails['unique_id'] ?? '';

      debugPrint('====================================================');
      debugPrint('🔑 [APK CLIENTE] AUTENTICANDO CON BACKEND');
      debugPrint('   - DNI: $dni');
      debugPrint('   - Dispositivo: $deviceStr (UUID: $deviceId)');
      debugPrint('====================================================');

      final api = ref.read(apiClientProvider);

      final response = await api.post('/auth/login', data: {
        'username': dni,
        'password': pin,
        'dispositivo': deviceStr,
        'dispositivo_id': deviceId,
      });

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final token = data['access_token'];
        final clientName = data['nombre_completo'] ?? 'SOCIO DNI $dni';

        debugPrint('🎉 [APK CLIENTE] AUTENTICACIÓN Y DISPOSITIVO VALIDADOS!');

        final storage = ref.read(storageServiceProvider);
        await storage.saveSession(
          dni: dni,
          clientName: clientName.toString(),
          token: token?.toString(),
          pin: pin,
        );

        ref.read(currentDniProvider.notifier).setDni(dni);

        if (mounted) {
          setState(() => _isLoading = false);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ClientDashboardScreen()),
          );
        }
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackBar('DNI o PIN incorrecto. Si eres socio nuevo, completa tu registro.');
      }
    } on DioException catch (e) {
      setState(() => _isLoading = false);
      String detailMsg = 'DNI o PIN incorrectos. Si eres socio nuevo, completa tu registro.';
      if (e.response != null && e.response?.data != null && e.response?.data['detail'] != null) {
        detailMsg = e.response?.data['detail'];
      }
      debugPrint('❌ [APK CLIENTE] ERROR AUTENTICACIÓN DIO: $detailMsg');
      _showErrorSnackBar(detailMsg);
    } catch (e) {
      debugPrint('💥 [APK CLIENTE] ERROR INESPERADO AUTENTICACIÓN: $e');
      setState(() => _isLoading = false);
      _showErrorSnackBar('No se pudo conectar con el servidor. Verifica tu conexión a internet.');
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.roseRed,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _handleBiometricLogin() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Escanea tu huella o rostro para acceder a tus créditos',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (authenticated) {
        _handleLogin();
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('No se pudo verificar la huella digital. Ingrese con su clave.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          gradient: LinearGradient(
            colors: [Color(0xFF0B1120), Color(0xFF0F172A), Color(0xFF1E1B4B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Header Rectangular Corporativo con asset oficial logo-cb.png
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: AppTheme.glassBoxDecoration(
                      borderRadius: 18,
                      borderColor: AppTheme.primaryCyan.withValues(alpha: 0.4),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/logo-cb.png',
                          height: 54,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: AppTheme.primaryCyan,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'COOPERATIVA CB',
                          style: TextStyle(
                            color: AppTheme.primaryCyan,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Título principal
                  const Text(
                    'Banca Móvil Socios',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ingresa tu DNI y PIN de 6 dígitos de socio',
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),

                  const SizedBox(height: 30),

                  // Form Card Glassmorphic
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: AppTheme.glassBoxDecoration(
                      borderRadius: 24,
                      borderColor: AppTheme.primaryCyan.withValues(alpha: 0.2),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DNI del Socio',
                            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _dniController,
                            keyboardType: TextInputType.number,
                            maxLength: 8,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: 'Ingresa tu DNI (8 dígitos)',
                              hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
                              prefixIcon: const Icon(Icons.badge_outlined, color: AppTheme.primaryCyan),
                              filled: true,
                              fillColor: Colors.black.withValues(alpha: 0.3),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Colors.white12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Colors.white12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppTheme.primaryCyan),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().length != 8 || !RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
                                return 'Ingresa un DNI válido de 8 dígitos';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          const Text(
                            'PIN de Seguridad (6 dígitos)',
                            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            obscureText: _obscurePin,
                            maxLength: 6,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 3),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: '******',
                              hintStyle: const TextStyle(color: Colors.white30, letterSpacing: 1),
                              prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.primaryCyan),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: Colors.white54,
                                ),
                                onPressed: () => setState(() => _obscurePin = !_obscurePin),
                              ),
                              filled: true,
                              fillColor: Colors.black.withValues(alpha: 0.3),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Colors.white12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Colors.white12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppTheme.primaryCyan),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().length != 6) {
                                return 'Ingresa tu PIN de 6 dígitos';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 24),

                          // Botón Iniciar Sesión
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryCyan,
                                foregroundColor: Colors.black,
                                elevation: 4,
                                shadowColor: AppTheme.primaryCyan.withValues(alpha: 0.4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: _isLoading ? null : _handleLogin,
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('INICIAR SESIÓN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1)),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward_rounded, size: 18),
                                      ],
                                    ),
                            ),
                          ),

                          if (_canCheckBiometrics) ...[
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: AppTheme.primaryCyan.withValues(alpha: 0.5)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                onPressed: _handleBiometricLogin,
                                icon: const Icon(Icons.fingerprint_rounded, color: AppTheme.primaryCyan),
                                label: const Text('Ingresar con Huella / Biometría', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Registro de nuevo cliente
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '¿Eres socio y aún no tienes cuenta?',
                        style: TextStyle(color: Colors.white60, fontSize: 13),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ClientRegisterScreen()),
                          );
                        },
                        child: const Text(
                          'Regístrate aquí',
                          style: TextStyle(
                            color: AppTheme.primaryCyan,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                            decorationColor: AppTheme.primaryCyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
