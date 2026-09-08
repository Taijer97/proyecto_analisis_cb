import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/custom_alert.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pinFocusNode = FocusNode();

  bool _hasBiometricHardware = false;
  bool _canAutoLoginBiometric = false;
  bool _isBiometricChecking = false;
  String _biometricLabel = 'Huella Dactilar';
  IconData _biometricIcon = Icons.fingerprint_rounded;
  bool _showPassword = false;
  int _lastPinLength = 0;

  // Animation controllers
  late AnimationController _logoController;
  late AnimationController _formController;
  late AnimationController _bgController;
  late AnimationController _buttonPulseController;

  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _bgAnim;
  late Animation<double> _buttonPulse;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadSavedDni();
    _checkBiometricSupport();
  }

  void _setupAnimations() {
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _formController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _buttonPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeOut);
    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _titleFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    ));
    _formFade = CurvedAnimation(parent: _formController, curve: Curves.easeOut);
    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _formController, curve: Curves.easeOutCubic));
    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);
    _buttonPulse = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _buttonPulseController, curve: Curves.easeInOut),
    );

    _pinFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _logoController.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _formController.forward();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _formController.dispose();
    _bgController.dispose();
    _buttonPulseController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSavedDni() async {
    try {
      final storage = ref.read(secureStorageProvider);
      final savedDni = await storage.read(key: 'remembered_dni');
      if (savedDni != null && savedDni.isNotEmpty) {
        if (mounted) {
          setState(() {
            _usernameController.text = savedDni;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading saved DNI: $e');
    }
  }

  Future<void> _checkBiometricSupport() async {
    final biometricService = ref.read(biometricServiceProvider);
    final available = await biometricService.isBiometricAvailable();
    final enabled = await biometricService.isBiometricEnabled();
    final creds = await biometricService.getSavedCredentials();
    final displayInfo = await biometricService.getDisplayInfo();

    if (mounted) {
      setState(() {
        _hasBiometricHardware = available && enabled;
        _biometricLabel = displayInfo.label;
        _biometricIcon = displayInfo.icon;
        _canAutoLoginBiometric = _hasBiometricHardware && creds != null;
      });

      if (_canAutoLoginBiometric) {
        _handleBiometricLogin();
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    if (_isBiometricChecking) return;

    final biometricService = ref.read(biometricServiceProvider);
    final enabled = await biometricService.isBiometricEnabled();
    if (!enabled) {
      if (mounted) {
        CustomAlert.show(
          context,
          title: '$_biometricLabel Desactivada',
          message: 'Inicia sesión con tu Usuario y PIN, luego activa el acceso por $_biometricLabel desde Mi Perfil.',
          type: AlertType.warning,
          icon: _biometricIcon,
        );
      }
      return;
    }

    final creds = await biometricService.getSavedCredentials();

    if (creds == null || creds['username'] == null || creds['password'] == null) {
      if (mounted) {
        CustomAlert.show(
          context,
          title: '$_biometricLabel No Vinculada',
          message: 'Ingresa con tu Usuario y PIN, luego asocia tu $_biometricLabel desde la pestaña Mi Perfil.',
          type: AlertType.info,
          icon: _biometricIcon,
        );
      }
      return;
    }

    setState(() => _isBiometricChecking = true);

    try {
      final authenticated = await biometricService.authenticate(
        reason: 'Escanea tu $_biometricLabel para acceder a Sistema Créditos CB',
      );

      if (authenticated && mounted) {
        final success = await ref.read(authProvider.notifier).login(
          creds['username']!,
          creds['password']!,
        );

        if (mounted) {
          if (success) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          } else {
            final error = ref.read(authProvider).error;
            if (error != null) {
              _showLoginError(error);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error en login por $_biometricLabel: $e');
      if (mounted) {
        CustomAlert.show(
          context,
          title: 'Error Biométrico',
          message: 'Ocurrió un error al verificar la $_biometricLabel. Intenta de nuevo.',
          type: AlertType.error,
          icon: _biometricIcon,
        );
      }
    } finally {
      if (mounted) setState(() => _isBiometricChecking = false);
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final success = await ref.read(authProvider.notifier).login(username, password);

      if (mounted) {
        if (success) {
          final storage = ref.read(secureStorageProvider);
          await storage.write(key: 'remembered_dni', value: username);
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        } else {
          final error = ref.read(authProvider).error;
          if (error != null) {
            _showLoginError(error);
          } else {
            _showLoginError('Credenciales incorrectas o error en el inicio de sesión.');
          }
        }
      }
    } catch (e) {
      debugPrint('Error en _handleLogin: $e');
      if (mounted) {
        _showLoginError('Ocurrió un error inesperado al intentar iniciar sesión.');
      }
    }
  }

  void _showLoginError(String message) {
    AlertType type = AlertType.error;
    String title = 'Error de Acceso';
    IconData icon = Icons.lock_outline_rounded;

    if (message.contains('conexión') || message.contains('servidor')) {
      type = AlertType.warning;
      title = 'Sin Conexión';
      icon = Icons.wifi_off_rounded;
    } else if (message.contains('dispositivo') || message.contains('Acceso denegado') || message.contains('teléfono')) {
      type = AlertType.error;
      title = 'Dispositivo No Autorizado';
      message = 'El usuario ya está registrado en otro dispositivo. Si desea cambiar de dispositivo, comuníquese con el área de administración.';
      icon = Icons.phonelink_lock_rounded;
    } else if (message.contains('inactivo')) {
      type = AlertType.warning;
      title = 'Usuario Inactivo';
      icon = Icons.person_off_rounded;
    } else if (message.contains('offline') || message.contains('sin conexión')) {
      type = AlertType.warning;
      title = 'Modo Sin Conexión';
      icon = Icons.cloud_off_rounded;
    }

    CustomAlert.show(
      context,
      title: title,
      message: message,
      type: type,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedBuilder(
            animation: _bgAnim,
            builder: (context, child) {
              return CustomPaint(
                size: Size(size.width, size.height),
                painter: _BackgroundPainter(_bgAnim.value, Theme.of(context).scaffoldBackgroundColor),
              );
            },
          ),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo + Title Section
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: _buildLogoSection(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Animated title
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: _buildTitleSection(),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Glass Form Card
                      FadeTransition(
                        opacity: _formFade,
                        child: SlideTransition(
                          position: _formSlide,
                          child: _buildFormCard(authState),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Biometric + Register links
                      FadeTransition(
                        opacity: _formFade,
                        child: _buildBottomSection(authState),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Container(
      width: 220,
      height: 85,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A5F), Color(0xFF0F1E35)],
        ),
        border: Border.all(
          color: const Color(0xFF1691D5).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1691D5).withValues(alpha: 0.25),
            blurRadius: 30,
            spreadRadius: 4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          'assets/logo-cb.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.account_balance_wallet_rounded,
            size: 44,
            color: Color(0xFF1691D5),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF1691D5), Color(0xFF38BDF8), Color(0xFF1691D5)],
          ).createShader(bounds),
          child: const Text(
            'SISTEMA CRÉDITOS CB',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 1.8,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Portal de Acceso — Asesores de Campo',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            letterSpacing: 0.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFormCard(dynamic authState) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Theme.of(context).cardColor,
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Section label
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1691D5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Iniciar Sesión',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Username Field
              _buildTextField(
                controller: _usernameController,
                label: 'Usuario / DNI',
                hint: 'Ingresa tu número de documento',
                icon: Icons.person_outline_rounded,
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa tu usuario';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 6-Digit PIN Boxes Input
              _buildPinSection(),
              const SizedBox(height: 18),

              const SizedBox(height: 6),

              // Login button
              _buildLoginButton(authState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPinSection() {
    final text = _passwordController.text;
    final isFocused = _pinFocusNode.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: const Color(0xFF1691D5), size: 18),
                const SizedBox(width: 8),
                Text(
                  'PIN de Acceso',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: () => setState(() => _showPassword = !_showPassword),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      _showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: const Color(0xFF64748B),
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _showPassword ? 'Ocultar' : 'Mostrar',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 6 Interactive Digit Boxes with Stacked hidden TextFormField
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () => _pinFocusNode.requestFocus(),
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  final isFilled = index < text.length;
                  final isCurrent = isFocused &&
                      (index == text.length || (index == 5 && text.length == 6));

                  final char = isFilled
                      ? (_showPassword ? text[index] : '●')
                      : '';

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOut,
                    width: 46,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isFilled
                          ? const Color(0xFF1691D5).withValues(alpha: 0.1)
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCurrent
                            ? const Color(0xFF1691D5)
                            : (isFilled
                                ? const Color(0xFF1691D5).withValues(alpha: 0.5)
                                : Theme.of(context).dividerColor),
                        width: isCurrent ? 2.0 : 1.2,
                      ),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: const Color(0xFF1691D5).withValues(alpha: 0.35),
                                blurRadius: 10,
                                spreadRadius: 1,
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        char,
                        style: TextStyle(
                          color: isFilled
                              ? (_showPassword
                                  ? Theme.of(context).colorScheme.onSurface
                                  : const Color(0xFF1691D5))
                              : Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: _showPassword ? 20 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Invisible TextFormField for focusing, typing, backspace, pasted code & form validation
            Positioned.fill(
              child: Opacity(
                opacity: 0.0,
                child: TextFormField(
                  controller: _passwordController,
                  focusNode: _pinFocusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  onChanged: (val) {
                    if (val.length < _lastPinLength) {
                      // Se presionó borrar: se reinicia todo el PIN desde 0
                      _passwordController.clear();
                      _lastPinLength = 0;
                    } else {
                      _lastPinLength = _passwordController.text.length;
                      if (_passwordController.text.length == 6) {
                        // Al completar los 6 dígitos, oculta el teclado automáticamente
                        _pinFocusNode.unfocus();
                        FocusScope.of(context).unfocus();
                      }
                    }
                    setState(() {});
                  },
                  validator: (value) {
                    if (value == null || value.trim().length < 6) {
                      return 'Por favor ingresa tu PIN completo de 6 dígitos';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField({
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
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(
          color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)).withValues(alpha: 0.6),
          fontSize: 13,
        ),
        labelStyle: TextStyle(
          color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)),
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF1691D5), size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
      ),
      validator: validator,
    );
  }

  Widget _buildLoginButton(dynamic authState) {
    return AnimatedBuilder(
      animation: _buttonPulse,
      builder: (context, child) {
        return Transform.scale(
          scale: authState.isLoading ? 1.0 : _buttonPulse.value,
          child: child,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [Color(0xFF1691D5), Color(0xFF0E6FA8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1691D5).withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: authState.isLoading ? null : _handleLogin,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: authState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.login_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'INICIAR SESIÓN',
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
      ),
    );
  }

  Widget _buildBottomSection(dynamic authState) {
    return Column(
      children: [
        // Biometric button
        if (_hasBiometricHardware) ...[
          Row(
            children: [
              Expanded(child: Divider(color: Theme.of(context).dividerColor)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'o continúa con',
                  style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 12),
                ),
              ),
              Expanded(child: Divider(color: Theme.of(context).dividerColor)),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _isBiometricChecking ? null : _handleBiometricLogin,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _isBiometricChecking
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                          ),
                        )
                      : Icon(_biometricIcon, color: const Color(0xFF10B981), size: 24),
                  const SizedBox(width: 10),
                  Text(
                    _biometricLabel,
                    style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Register link
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (ctx, animation, extra) => const RegisterScreen(),
                transitionsBuilder: (ctx, animation, secondary, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    )),
                    child: child,
                  );
                },
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.transparent,
            ),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: '¿Nuevo asesor? ',
                style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 13),
                children: const [
                  TextSpan(
                    text: 'Registrar cuenta',
                    style: TextStyle(
                      color: Color(0xFF1691D5),
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor: Color(0xFF1691D5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Custom painter for animated background
class _BackgroundPainter extends CustomPainter {
  final double t;
  final Color bgColor;
  _BackgroundPainter(this.t, this.bgColor);

  @override
  void paint(Canvas canvas, Size size) {
    // Dynamic theme base
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = bgColor,
    );

    // Glowing orb — top right
    final orb1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1691D5).withValues(alpha: 0.18 + 0.06 * t),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.85, size.height * 0.12),
        radius: 220,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.12),
      220,
      orb1,
    );

    // Glowing orb — bottom left
    final orb2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.10 + 0.05 * (1 - t)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.1, size.height * 0.82),
        radius: 180,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.82),
      180,
      orb2,
    );

    // Subtle grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.025)
      ..strokeWidth = 0.5;
    const gridSpacing = 48.0;
    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Floating dots
    final dotPaint = Paint()..color = const Color(0xFF1691D5).withValues(alpha: 0.25);
    final rng = math.Random(42);
    for (int i = 0; i < 18; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final r = 1.0 + rng.nextDouble() * 2.5;
      canvas.drawCircle(Offset(dx, dy), r, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) => oldDelegate.t != t;
}
