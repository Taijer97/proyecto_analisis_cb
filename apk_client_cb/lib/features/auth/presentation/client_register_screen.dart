import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_theme.dart';
import '../../credits/presentation/providers/credit_providers.dart';
import '../../credits/presentation/client_dashboard_screen.dart';
import '../../../core/utils/device_utils.dart';

class ClientRegisterScreen extends ConsumerStatefulWidget {
  const ClientRegisterScreen({super.key});

  @override
  ConsumerState<ClientRegisterScreen> createState() => _ClientRegisterScreenState();
}

class _ClientRegisterScreenState extends ConsumerState<ClientRegisterScreen> {
  final _formKeyPaso1 = GlobalKey<FormState>();
  final _formKeyPaso2 = GlobalKey<FormState>();

  final _dniController = TextEditingController(text: '47557002');
  final _celularController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  int _step = 1; // 1: Validación DNI, 2: Formulario de Registro
  bool _isLoading = false;
  bool _obscurePin = true;
  bool _obscureConfirmPin = true;

  String? _clientNombres;
  String? _clientApellidos;
  String? _errorMessage;

  Future<void> _evaluarDniPaso1() async {
    if (!_formKeyPaso1.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final dni = _dniController.text.trim();
    debugPrint('====================================================');
    debugPrint('🔍 [APK CLIENTE] INICIANDO VERIFICACIÓN DE DNI: $dni');
    debugPrint('====================================================');

    try {
      // Llamar al backend para verificar DNI de forma segura servidor-a-servidor
      final api = ref.read(apiClientProvider);
      final response = await api.post('/auth/verify-dni', data: {'dni': dni});

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        _clientNombres = data['nombre_completo'] ?? 'SOCIO DNI $dni';
        _clientApellidos = '';
        if (data['celular'] != null && data['celular'].toString().isNotEmpty) {
          _celularController.text = data['celular'].toString();
        }

        debugPrint('✅ [APK CLIENTE] VERIFICACIÓN DNI EXITOSA!');
        debugPrint('   - DNI: $dni');
        debugPrint('   - Titular: $_clientNombres');
        debugPrint('   - Teléfono sugerido: ${_celularController.text}');

        // Avanzar al Paso 2
        setState(() {
          _isLoading = false;
          _step = 2;
        });
      } else {
        debugPrint('⛔ [APK CLIENTE] DNI NO ENCONTRADO EN SISTEMA: $dni');
        setState(() {
          _isLoading = false;
          _errorMessage = 'No registras historial previo como cliente de la entidad. Por favor acércate a una de nuestras sedes.';
        });
      }
    } on DioException catch (e) {
      setState(() => _isLoading = false);
      String detailMsg = 'No registras historial previo como cliente de la entidad. Por favor acércate a una sede.';
      if (e.response != null && e.response?.data != null && e.response?.data['detail'] != null) {
        detailMsg = e.response?.data['detail'];
      }
      debugPrint('❌ [APK CLIENTE] DIO EXCEPTION EN VERIFICACIÓN: $detailMsg');
      setState(() {
        _errorMessage = detailMsg;
      });
    } catch (e) {
      debugPrint('💥 [APK CLIENTE] ERROR INESPERADO EN VERIFICACIÓN: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'No se pudo verificar el DNI. Intenta nuevamente.';
      });
    }
  }


  Future<void> _completarRegistroPaso2() async {
    if (!_formKeyPaso2.currentState!.validate()) return;

    if (_pinController.text != _confirmPinController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Los PINs de 6 dígitos no coinciden. Verifícalos e intenta de nuevo.'),
          backgroundColor: AppTheme.roseRed,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final dni = _dniController.text.trim();
    final celular = _celularController.text.trim();
    final pin = _pinController.text.trim();

    try {
      final deviceDetails = await DeviceUtils.getDeviceHardwareDetails();
      final deviceStr = deviceDetails['model'] ?? 'Dispositivo Móvil';
      final deviceId = deviceDetails['unique_id'] ?? '';

      debugPrint('====================================================');
      debugPrint('📱 [APK CLIENTE] REGISTRANDO SOCIO EN BACKEND');
      debugPrint('   - DNI: $dni');
      debugPrint('   - Celular: $celular');
      debugPrint('   - Dispositivo: $deviceStr (UUID: $deviceId)');
      debugPrint('====================================================');

      final api = ref.read(apiClientProvider);
      
      final response = await api.post('/auth/client-register', data: {
        'dni': dni,
        'celular': celular,
        'pin': pin,
        'dispositivo': deviceStr,
        'dispositivo_id': deviceId,
      });

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('🎉 [APK CLIENTE] SOCIO REGISTRADO Y VINCULADO CON ÉXITO!');
        final storage = ref.read(storageServiceProvider);
        await storage.saveSession(
          dni: dni,
          clientName: '$_clientNombres $_clientApellidos',
          token: response.data?['access_token']?.toString(),
          pin: pin,
        );

        ref.read(currentDniProvider.notifier).setDni(dni);

        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 ¡Registro exitoso! Tu equipo celular ha sido vinculado.'),
              backgroundColor: AppTheme.emeraldGreen,
              duration: Duration(seconds: 4),
            ),
          );

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ClientDashboardScreen()),
          );
        }
      }
    } on DioException catch (e) {
      setState(() => _isLoading = false);
      String detailMsg = 'Error al registrar la cuenta.';
      if (e.response != null && e.response?.data != null && e.response?.data['detail'] != null) {
        detailMsg = e.response?.data['detail'];
      }
      debugPrint('❌ [APK CLIENTE] DIO EXCEPTION EN REGISTRO: $detailMsg');
      setState(() {
        _errorMessage = detailMsg;
      });
    } catch (e) {
      debugPrint('💥 [APK CLIENTE] ERROR INESPERADO EN REGISTRO: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'No se pudo completar el registro. Intenta nuevamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_step == 1 ? 'Evaluación Previa DNI' : 'Completar Registro de Socio'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (_step == 2) {
              setState(() => _step = 1);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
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
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Logo de la Cooperativa
                  Image.asset(
                    'assets/logo-cb.png',
                    height: 60,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.account_balance_wallet_rounded, size: 48, color: AppTheme.primaryCyan),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'REGISTRO DE SOCIOS MÚLTIPLES CB',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                  ),

                  const SizedBox(height: 24),

                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.roseRed.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.roseRed),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.gpp_bad_rounded, color: AppTheme.roseRed, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_step == 1) _buildStep1Form() else _buildStep2Form(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── PASO 1: Evaluación por DNI (Jamuywasi API) ────────────────────────────
  Widget _buildStep1Form() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassBoxDecoration(borderRadius: 20),
      child: Form(
        key: _formKeyPaso1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.verified_user_outlined, color: AppTheme.primaryCyan, size: 20),
                SizedBox(width: 8),
                Text(
                  'Paso 1: Verificación de Cliente',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Ingresa tu DNI para verificar si registras evaluación o crédito previo en la entidad.',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),

            const SizedBox(height: 20),

            const Text('Número de DNI (8 dígitos)', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _dniController,
              keyboardType: TextInputType.number,
              maxLength: 8,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              decoration: InputDecoration(
                counterText: '',
                prefixIcon: const Icon(Icons.badge_outlined, color: AppTheme.primaryCyan),
                hintText: '47557002',
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (val) {
                if (val == null || val.length != 8) return 'Ingresa un DNI de 8 dígitos';
                return null;
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryCyan,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : _evaluarDniPaso1,
                icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.search_rounded, size: 20),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text('EVALUAR DNI PARA REGISTRO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PASO 2: Ingreso de Celular Actual y PIN 6 Dígitos ─────────────────────
  Widget _buildStep2Form() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassBoxDecoration(
        borderRadius: 20,
        borderColor: AppTheme.emeraldGreen.withValues(alpha: 0.4),
      ),
      child: Form(
        key: _formKeyPaso2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.emeraldGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppTheme.emeraldGreen, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$_clientNombres $_clientApellidos', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('DNI: ${_dniController.text} — Cliente Verificado', style: const TextStyle(color: AppTheme.emeraldGreen, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text('Celular Actual', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _celularController,
              keyboardType: TextInputType.phone,
              maxLength: 9,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                counterText: '',
                prefixIcon: const Icon(Icons.phone_iphone_rounded, color: AppTheme.primaryCyan),
                hintText: '961 824 512',
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (val) {
                if (val == null || val.length < 9) return 'Ingresa un número de celular válido';
                return null;
              },
            ),

            const SizedBox(height: 16),

            const Text('PIN de Seguridad de 6 dígitos', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _pinController,
              obscureText: _obscurePin,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 3),
              decoration: InputDecoration(
                counterText: '',
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.primaryCyan),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.white54),
                  onPressed: () => setState(() => _obscurePin = !_obscurePin),
                ),
                hintText: '••••••',
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (val) {
                if (val == null || val.length != 6) return 'El PIN debe ser de 6 dígitos numéricos';
                return null;
              },
            ),

            const SizedBox(height: 16),

            const Text('Volver a Ingresar PIN para Verificar', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmPinController,
              obscureText: _obscureConfirmPin,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 3),
              decoration: InputDecoration(
                counterText: '',
                prefixIcon: const Icon(Icons.lock_reset_rounded, color: AppTheme.primaryCyan),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPin ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.white54),
                  onPressed: () => setState(() => _obscureConfirmPin = !_obscureConfirmPin),
                ),
                hintText: '••••••',
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (val) {
                if (val == null || val.length != 6) return 'Confirma el PIN de 6 dígitos';
                if (val != _pinController.text) return 'Los PINs no coinciden';
                return null;
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.emeraldGreen,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : _completarRegistroPaso2,
                icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.check_circle_rounded, size: 20),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text('COMPLETAR Y VINCULAR MI CELULAR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
