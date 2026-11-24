import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/boleta_qr_service.dart';
import '../domain/boleta_qr_models.dart';

/// Diálogo del flujo manual: muestra el captcha de Minedu, el asesor lo escribe
/// y se valida contra la API. Devuelve un [BoletaQrResponse] exitoso o null si se cancela.
class BoletaCaptchaDialog extends StatefulWidget {
  final String qrUrl;

  /// Motivo por el que se llegó al modo manual (error de la lectura automática).
  final String? motivo;

  const BoletaCaptchaDialog({super.key, required this.qrUrl, this.motivo});

  static Future<BoletaQrResponse?> show(BuildContext context,
      {required String qrUrl, String? motivo}) {
    return showDialog<BoletaQrResponse>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BoletaCaptchaDialog(qrUrl: qrUrl, motivo: motivo),
    );
  }

  @override
  State<BoletaCaptchaDialog> createState() => _BoletaCaptchaDialogState();
}

class _BoletaCaptchaDialogState extends State<BoletaCaptchaDialog> {
  static const _accent = Color(0xFF1691D5);
  static const _bg = Color(0xFF0F172A);
  static const _muted = Color(0xFF94A3B8);

  final TextEditingController _captchaController = TextEditingController();
  final FocusNode _captchaFocus = FocusNode();

  BoletaCaptchaSesion? _sesion;
  Uint8List? _imagen;
  bool _cargandoCaptcha = true;
  bool _validando = false;
  String? _error;
  DateTime? _expiraEn;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _iniciarSesion();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _expiraEn != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _captchaController.dispose();
    _captchaFocus.dispose();
    super.dispose();
  }

  int get _segundosRestantes {
    if (_expiraEn == null) return 0;
    final s = _expiraEn!.difference(DateTime.now()).inSeconds;
    return s < 0 ? 0 : s;
  }

  bool get _expirada => _sesion != null && _segundosRestantes == 0;

  /// Abre una sesión nueva (también sirve para pedir otro captcha).
  Future<void> _iniciarSesion() async {
    setState(() {
      _cargandoCaptcha = true;
      _error = null;
      _captchaController.clear();
    });
    try {
      final sesion = await BoletaQrService.iniciarManual(widget.qrUrl);
      if (!mounted) return;
      setState(() {
        _sesion = sesion;
        _imagen = sesion.imagen;
        _expiraEn = DateTime.now().add(Duration(seconds: sesion.expiraEnSeg));
        _cargandoCaptcha = false;
      });
      _captchaFocus.requestFocus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargandoCaptcha = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _validar() async {
    final sesion = _sesion;
    final captcha = _captchaController.text.trim();
    if (sesion == null || _validando) return;
    if (captcha.isEmpty) {
      setState(() => _error = 'Escribe los caracteres que ves en la imagen.');
      return;
    }
    if (_expirada) {
      setState(() => _error = 'El captcha expiró. Se cargó uno nuevo.');
      await _iniciarSesion();
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _validando = true;
      _error = null;
    });

    final result = await BoletaQrService.validarManual(sesion.sesionId, captcha);
    if (!mounted) return;

    if (result.success && result.datos != null) {
      Navigator.of(context).pop(result);
      return;
    }

    setState(() {
      _validando = false;
      _error = result.error ?? 'No se pudo validar el captcha. Intenta nuevamente.';
      _captchaController.clear();
      if (result.nuevoCaptchaBase64 != null && result.nuevoCaptchaBase64!.isNotEmpty) {
        try {
          _imagen = base64Decode(result.nuevoCaptchaBase64!);
        } catch (_) {}
      }
    });

    // Sin captcha nuevo en la respuesta: la sesión ya no sirve, se abre otra.
    if (result.nuevoCaptchaBase64 == null || result.nuevoCaptchaBase64!.isEmpty) {
      await _iniciarSesion();
      if (mounted) setState(() => _error = result.error ?? _error);
    } else {
      _captchaFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_segundosRestantes ~/ 60).toString().padLeft(2, '0');
    final ss = (_segundosRestantes % 60).toString().padLeft(2, '0');

    return PopScope(
      canPop: !_validando,
      child: Dialog(
        backgroundColor: _bg,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: _accent.withValues(alpha: 0.3)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.keyboard_rounded, color: _accent, size: 24),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Lectura manual de boleta',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.motivo != null
                    ? 'La lectura automática no funcionó. Escribe el código de seguridad de Minedu para obtener la boleta.'
                    : 'Escribe el código de seguridad de Minedu para obtener la boleta.',
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
              ),
              const SizedBox(height: 16),

              // Imagen del captcha
              Container(
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _accent.withValues(alpha: 0.4)),
                ),
                alignment: Alignment.center,
                child: _cargandoCaptcha
                    ? const SizedBox(
                        width: 26, height: 26,
                        child: CircularProgressIndicator(color: _accent, strokeWidth: 3),
                      )
                    : _imagen != null
                        ? Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.memory(
                              _imagen!,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.none,
                              gaplessPlayback: true,
                              errorBuilder: (context, error, stack) =>const Text('No se pudo mostrar el captcha',
                                  style: TextStyle(color: Colors.black54, fontSize: 12)),
                            ),
                          )
                        : const Icon(Icons.image_not_supported_rounded, color: Colors.black38, size: 32),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (_sesion != null && !_cargandoCaptcha)
                    Text(
                      _expirada ? 'Captcha expirado' : 'Expira en $mm:$ss',
                      style: TextStyle(
                        color: _expirada || _segundosRestantes < 60 ? Colors.amberAccent : _muted,
                        fontSize: 11,
                      ),
                    ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _cargandoCaptcha || _validando ? null : _iniciarSesion,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Otro captcha', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: _accent),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              TextField(
                controller: _captchaController,
                focusNode: _captchaFocus,
                enabled: !_cargandoCaptcha && !_validando && _sesion != null,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                enableSuggestions: false,
                textAlign: TextAlign.center,
                maxLength: 10,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  TextInputFormatter.withFunction(
                    (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
                  ),
                ],
                style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 6,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'CÓDIGO',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.25), letterSpacing: 4),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _accent, width: 1.5),
                  ),
                ),
                onSubmitted: (_) => _validar(),
              ),

              if (_error != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                  ),
                  child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ),
              ],

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _validando ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar', style: TextStyle(color: _muted)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _cargandoCaptcha || _validando || _sesion == null ? null : _validar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _accent.withValues(alpha: 0.3),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: _validando
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: Text(_validando ? 'Validando…' : 'Validar',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
