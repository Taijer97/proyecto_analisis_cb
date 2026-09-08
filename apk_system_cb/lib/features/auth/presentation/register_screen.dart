import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:geolocator/geolocator.dart';
import '../../../core/providers/providers.dart';
import '../../../core/database/local_database.dart';
import '../../../core/widgets/custom_alert.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _dniController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  List<Map<String, dynamic>> _sedesObjects = [
    {'id': 1, 'nombre': 'Pucallpa (Central)', 'etiqueta': 'UGELPC'},
    {'id': 2, 'nombre': 'Atalaya', 'etiqueta': 'UGELAT'},
    {'id': 3, 'nombre': 'Satipo', 'etiqueta': 'UGELST'},
    {'id': 4, 'nombre': 'Puerto Bermúdez', 'etiqueta': 'UGELPB'},
  ];
  int? _selectedSedeId = 1;

  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoadingSedes = false;
  bool _showPassword = false;
  String _pinValue = '';

  // Animation controllers
  late AnimationController _entryController;
  late AnimationController _bgController;
  late List<Animation<double>> _fieldFades;
  late List<Animation<Offset>> _fieldSlides;
  late Animation<double> _bgAnim;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSedes();
    });
  }

  void _setupAnimations() {
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);

    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);

    _headerFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
    ));

    // Staggered animations for 5 fields + button
    const fieldCount = 6;
    _fieldFades = List.generate(fieldCount, (i) {
      final start = 0.25 + i * 0.10;
      final end = (start + 0.35).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _entryController,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _fieldSlides = List.generate(fieldCount, (i) {
      final start = 0.25 + i * 0.10;
      final end = (start + 0.35).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(0, 0.25),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _entryController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ));
    });

    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _bgController.dispose();
    _fullNameController.dispose();
    _dniController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showServerConfigDialog() async {
    final storage = ref.read(secureStorageProvider);
    final currentUrl = await storage.read(key: 'custom_base_url') ??
        'https://backend-system-cb.premiosfacilito.com';
    final urlController = TextEditingController(text: currentUrl);

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Configurar URL del Servidor',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ingresa la dirección del servidor backend FastAPI:',
                style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF94A3B8)), fontSize: 12),
              ),
              SizedBox(height: 12),
              TextField(
                controller: urlController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'URL Base API',
                  labelStyle: const TextStyle(color: Color(0xFF1691D5)),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF1691D5)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1691D5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final newUrl = urlController.text.trim();
                if (newUrl.isNotEmpty) {
                  await storage.write(key: 'custom_base_url', value: newUrl);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _fetchSedes(isManual: true);
                }
              },
              child: Text('Guardar y Probar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchSedes({bool isManual = false}) async {
    if (_isLoadingSedes) return;
    setState(() => _isLoadingSedes = true);

    final storage = ref.read(secureStorageProvider);
    final activeBaseUrl = await storage.read(key: 'custom_base_url') ??
        'https://browser-withdrawal-discussed-anime.trycloudflare.com/api/v1';

    try {
      final dioClient = ref.read(dioClientProvider);
      final response = await dioClient.dio.get('/sedes');

      if (response.statusCode == 200 && response.data is List) {
        final List dynamicList = response.data;
        final List<Map<String, dynamic>> loadedSedes =
            dynamicList.map<Map<String, dynamic>>((e) => {
                  'id': e['id'],
                  'nombre': e['nombre'].toString(),
                  'etiqueta': e['etiqueta'].toString(),
                }).toList();

        if (loadedSedes.isNotEmpty && mounted) {
          setState(() {
            _sedesObjects = loadedSedes;
            if (!_sedesObjects.any((s) => s['id'] == _selectedSedeId)) {
              _selectedSedeId = _sedesObjects.first['id'] as int;
            }
          });

          final db = ref.read(localDatabaseProvider);
          for (var s in loadedSedes) {
            await db.into(db.sedes).insertOnConflictUpdate(
              SedesCompanion(
                id: Value(s['id'] as int),
                nombre: Value(s['nombre'] as String),
                etiqueta: Value(s['etiqueta'] as String),
                createdAt: Value(DateTime.now()),
              ),
            );
          }

          if (isManual && mounted) {
            CustomAlert.show(
              context,
              title: 'Sedes Sincronizadas',
              message: '¡Se sincronizaron ${loadedSedes.length} sedes desde el servidor!',
              type: AlertType.success,
              icon: Icons.cloud_done_rounded,
              duration: const Duration(seconds: 3),
            );
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('RegisterScreen Error al consultar /sedes: $e');

      try {
        final db = ref.read(localDatabaseProvider);
        final localSedes = await db.select(db.sedes).get();
        if (localSedes.isNotEmpty && mounted) {
          setState(() {
            _sedesObjects = localSedes
                .map((s) => {'id': s.id, 'nombre': s.nombre, 'etiqueta': s.etiqueta})
                .toList();
            if (!_sedesObjects.any((s) => s['id'] == _selectedSedeId)) {
              _selectedSedeId = _sedesObjects.first['id'] as int;
            }
          });
        }
      } catch (_) {}

      if (isManual && mounted) {
        CustomAlert.show(
          context,
          title: 'Error de Conexión',
          message: 'No se pudo conectar a $activeBaseUrl.',
          type: AlertType.error,
          icon: Icons.wifi_off_rounded,
          duration: const Duration(seconds: 6),
          actionLabel: 'CAMBIAR IP',
          onAction: _showServerConfigDialog,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingSedes = false);
    }
  }

  Future<Map<String, String>> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        return {
          'model': '${android.brand.toUpperCase()} ${android.model} (Android ${android.version.release})',
          'unique_id': android.id,
        };
      } else if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        return {
          'model': '${ios.name} ${ios.model} (iOS ${ios.systemVersion})',
          'unique_id': ios.identifierForVendor ?? ios.model,
        };
      } else if (Platform.isWindows) {
        final win = await deviceInfo.windowsInfo;
        return {'model': 'Windows PC (${win.computerName})', 'unique_id': win.deviceId};
      } else {
        return {'model': '${Platform.operatingSystem} Device', 'unique_id': Platform.localHostname};
      }
    } catch (_) {
      return {'model': '${Platform.operatingSystem} Device', 'unique_id': 'UNKNOWN_DEVICE_ID'};
    }
  }

  Future<Position?> _getGpsLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return await Geolocator.getLastKnownPosition();
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );
    } catch (_) {
      return await Geolocator.getLastKnownPosition();
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final deviceDetails = await _getDeviceInfo();
      final position = await _getGpsLocation();

      final dioClient = ref.read(dioClientProvider);
      final response = await dioClient.dio.post('/auth/register', data: {
        'nombre_completo': _fullNameController.text.trim(),
        'dni': _dniController.text.trim(),
        'username': _usernameController.text.trim(),
        'password': _passwordController.text.trim(),
        'sede_id': _selectedSedeId,
        'activo': true,
        'dispositivo': deviceDetails['model'],
        'dispositivo_id': deviceDetails['unique_id'],
        'latitud_registro': position?.latitude,
        'longitud_registro': position?.longitude,
      });

      if (mounted) {
        if (response.statusCode == 201 || response.statusCode == 200) {
          CustomAlert.show(
            context,
            title: '¡Cuenta Creada!',
            message: 'Tu cuenta de asesor fue creada con éxito. Inicia sesión para continuar.',
            type: AlertType.success,
            icon: Icons.person_add_alt_1_rounded,
          );
          Navigator.of(context).pop();
        } else {
          setState(() {
            _errorMessage = response.data['detail'] ?? 'Error al registrar el usuario.';
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de registro. El DNI o usuario ya pueden estar en uso.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _pinStrength(String pin) {
    if (pin.length < 4) return 0;
    if (pin.length < 5) return 1;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgAnim,
            builder: (context, child) => CustomPaint(
              size: Size(size.width, size.height),
              painter: _RegBgPainter(_bgAnim.value, Theme.of(context).scaffoldBackgroundColor),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Custom AppBar
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: _buildHeader(),
                  ),
                ),

                // Scrollable form
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Step indicator
                          FadeTransition(
                            opacity: _fieldFades[0],
                            child: _buildStepIndicator(),
                          ),
                          SizedBox(height: 24),

                          // Field 0: Full Name
                          FadeTransition(
                            opacity: _fieldFades[0],
                            child: SlideTransition(
                              position: _fieldSlides[0],
                              child: _buildSectionLabel('Datos Personales', Icons.person_outline_rounded),
                            ),
                          ),
                          SizedBox(height: 10),
                          FadeTransition(
                            opacity: _fieldFades[0],
                            child: SlideTransition(
                              position: _fieldSlides[0],
                              child: _buildField(
                                controller: _fullNameController,
                                label: 'Nombre Completo',
                                hint: 'Ej: Juan Pérez García',
                                icon: Icons.badge_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Ingresa tu nombre completo'
                                    : null,
                              ),
                            ),
                          ),
                          SizedBox(height: 12),

                          // Field 1: DNI
                          FadeTransition(
                            opacity: _fieldFades[1],
                            child: SlideTransition(
                              position: _fieldSlides[1],
                              child: _buildField(
                                controller: _dniController,
                                label: 'DNI / Documento',
                                hint: '8 dígitos',
                                icon: Icons.credit_card_rounded,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(8),
                                ],
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Ingresa tu DNI';
                                  if (v.trim().length < 8) return 'El DNI debe tener 8 dígitos';
                                  return null;
                                },
                              ),
                            ),
                          ),
                          SizedBox(height: 20),

                          // Field 2: Username
                          FadeTransition(
                            opacity: _fieldFades[2],
                            child: SlideTransition(
                              position: _fieldSlides[2],
                              child: _buildSectionLabel('Credenciales de Acceso', Icons.lock_outline_rounded),
                            ),
                          ),
                          SizedBox(height: 10),
                          FadeTransition(
                            opacity: _fieldFades[2],
                            child: SlideTransition(
                              position: _fieldSlides[2],
                              child: _buildField(
                                controller: _usernameController,
                                label: 'Nombre de Usuario',
                                hint: 'Ej: juan.perez',
                                icon: Icons.alternate_email_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Ingresa tu nombre de usuario'
                                    : null,
                              ),
                            ),
                          ),
                          SizedBox(height: 12),

                          // Field 3: Password / PIN
                          FadeTransition(
                            opacity: _fieldFades[3],
                            child: SlideTransition(
                              position: _fieldSlides[3],
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildField(
                                    controller: _passwordController,
                                    label: 'PIN de Seguridad',
                                    hint: '4 a 6 dígitos',
                                    icon: Icons.lock_rounded,
                                    obscureText: !_showPassword,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(6),
                                    ],
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _showPassword = !_showPassword),
                                      icon: Icon(
                                        _showPassword
                                            ? Icons.visibility_off_rounded
                                            : Icons.visibility_rounded,
                                        color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)),
                                        size: 20,
                                      ),
                                    ),
                                    onChanged: (v) => setState(() => _pinValue = v),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) return 'Ingresa un PIN';
                                      if (v.trim().length < 4) return 'El PIN debe tener al menos 4 dígitos';
                                      return null;
                                    },
                                  ),
                                  if (_pinValue.isNotEmpty) ...[
                                    SizedBox(height: 8),
                                    _buildPinStrengthBar(_pinStrength(_pinValue)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 20),

                          // Field 4: Sede Selector
                          FadeTransition(
                            opacity: _fieldFades[4],
                            child: SlideTransition(
                              position: _fieldSlides[4],
                              child: _buildSectionLabel('Sede Operativa', Icons.store_rounded),
                            ),
                          ),
                          SizedBox(height: 10),
                          FadeTransition(
                            opacity: _fieldFades[4],
                            child: SlideTransition(
                              position: _fieldSlides[4],
                              child: _buildSedeSelector(),
                            ),
                          ),
                          SizedBox(height: 28),

                          // Error
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.redAccent.withValues(alpha: 0.1),
                                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 18),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: TextStyle(color: Colors.redAccent, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16),
                          ],

                          // Field 5: Submit Button
                          FadeTransition(
                            opacity: _fieldFades[5],
                            child: SlideTransition(
                              position: _fieldSlides[5],
                              child: _buildSubmitButton(),
                            ),
                          ),
                          SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).colorScheme.onSurface, size: 16),
            ),
          ),
          SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Registro de Asesor',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Cooperativa CB — Nuevo acceso',
                style: TextStyle(
                  color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Config button
          IconButton(
            onPressed: _showServerConfigDialog,
            tooltip: 'Configurar IP del servidor',
            icon: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Icon(Icons.settings_ethernet_rounded, color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['Personal', 'Acceso', 'Sede', 'Registrar'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            return Expanded(
              child: Container(
                height: 1,
                color: const Color(0xFF1691D5).withValues(alpha: 0.3),
              ),
            );
          }
          final stepIndex = index ~/ 2;
          return Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1691D5).withValues(alpha: 0.9),
                      const Color(0xFF0E6FA8),
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    '${stepIndex + 1}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 4),
              Text(
                steps[stepIndex],
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1691D5), size: 16),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.07),
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    void Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(
          color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)).withValues(alpha: 0.6),
          fontSize: 12,
        ),
        labelStyle: TextStyle(
          color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)),
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF1691D5), size: 19),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Color(0xFF1691D5), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: TextStyle(color: Colors.redAccent, fontSize: 11),
      ),
      validator: validator,
    );
  }

  Widget _buildPinStrengthBar(int strength) {
    final colors = [Colors.redAccent, Colors.amber, const Color(0xFF10B981)];
    final labels = ['PIN débil', 'PIN moderado', 'PIN fuerte'];

    return Row(
      children: [
        ...List.generate(3, (i) {
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 3,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: i <= strength
                    ? colors[strength]
                    : Theme.of(context).dividerColor,
              ),
            ),
          );
        }),
        SizedBox(width: 8),
        Text(
          labels[strength],
          style: TextStyle(
            color: colors[strength],
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSedeSelector() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _selectedSedeId,
                isExpanded: true,
                dropdownColor: Theme.of(context).cardColor,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1691D5)),
                decoration: InputDecoration(
                  labelText: 'Seleccionar Sede',
                  labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 13),
                  prefixIcon: Icon(Icons.store_mall_directory_rounded, color: Color(0xFF1691D5), size: 19),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Color(0xFF1691D5), width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.redAccent),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
                  ),
                ),
                items: _sedesObjects.map((s) {
                  return DropdownMenuItem<int>(
                    value: s['id'] as int,
                    child: Text(
                      "${s['nombre']} (${s['etiqueta']})",
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  );
                }).toList(),
                onChanged: (int? newValue) {
                  if (newValue != null) setState(() => _selectedSedeId = newValue);
                },
              ),
            ),
            SizedBox(width: 8),
            Tooltip(
              message: 'Actualizar lista de sedes',
              child: GestureDetector(
                onTap: () => _fetchSedes(isManual: true),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: const Color(0xFF1691D5).withValues(alpha: 0.1),
                    border: Border.all(
                      color: const Color(0xFF1691D5).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Center(
                    child: _isLoadingSedes
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF1691D5),
                            ),
                          )
                        : Icon(Icons.refresh_rounded, color: Color(0xFF1691D5), size: 20),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xFF1691D5).withValues(alpha: 0.07),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: const Color(0xFF1691D5).withValues(alpha: 0.7), size: 14),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Selecciona la sede donde ejerces tu rol de asesor.',
                  style: TextStyle(
                    color: const Color(0xFF94A3B8).withValues(alpha: 0.8),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1691D5), Color(0xFF0E6FA8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1691D5).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _handleRegister,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 17),
            child: Center(
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'CREAR CUENTA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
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

// Animated background painter for RegisterScreen
class _RegBgPainter extends CustomPainter {
  final double t;
  final Color bgColor;
  _RegBgPainter(this.t, this.bgColor);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = bgColor,
    );

    // Top-left orb (blue)
    final orb1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1691D5).withValues(alpha: 0.14 + 0.06 * t),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.1, size.height * 0.08),
        radius: 200,
      ));
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.08), 200, orb1);

    // Bottom-right orb (green)
    final orb2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.09 + 0.04 * (1 - t)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.9, size.height * 0.9),
        radius: 160,
      ));
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.9), 160, orb2);

    // Subtle grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 0.5;
    const gridSpacing = 48.0;
    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(_RegBgPainter oldDelegate) => oldDelegate.t != t;
}
