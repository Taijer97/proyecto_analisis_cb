import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../data/boleta_field_accumulator.dart';
import '../data/boleta_validator.dart';
import 'boleta_review_sheet.dart';
import 'widgets/boleta_grid_overlay.dart';

/// Pantalla de escaneo en vivo (Live OCR).
/// La cámara permanece activa y analiza frames continuamente mientras
/// el usuario pasa la boleta física por delante del lente.
/// Cada campo detectado se bloquea con ✅ y el progreso sube hasta 100%.
class BoletaLiveScannerScreen extends ConsumerStatefulWidget {
  const BoletaLiveScannerScreen({super.key});

  @override
  ConsumerState<BoletaLiveScannerScreen> createState() =>
      _BoletaLiveScannerScreenState();
}

class _BoletaLiveScannerScreenState
    extends ConsumerState<BoletaLiveScannerScreen>
    with WidgetsBindingObserver {
  // Cámara
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _flashOn = false;

  // Zoom
  double _currentZoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 4.0;
  double _baseScale = 1.0;

  // OCR
  final TextRecognizer _textRecognizer =
      TextRecognizer(script: TextRecognitionScript.latin);
  bool _isProcessingFrame = false;
  Timer? _frameTimer;
  final BoletaFieldAccumulator _accumulator = BoletaFieldAccumulator();

  // Estado UI
  bool _isScanning = false;
  bool _showGuide = true;
  String _statusMessage = 'Apunta a la boleta y presiona Iniciar';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopScanning();
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _stopScanning();
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  // ---------------------------------------------------------------------------
  // Cámara
  // ---------------------------------------------------------------------------

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _setStatus('No se encontró cámara disponible.');
        return;
      }
      final desc = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );
      await _startCameraWith(desc);
    } catch (e) {
      _setStatus('Error al inicializar cámara: $e');
    }
  }

  Future<void> _startCameraWith(CameraDescription desc) async {
    _cameraController?.dispose();
    final controller = CameraController(
      desc,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    _cameraController = controller;
    try {
      await controller.initialize();
      _minZoom = await controller.getMinZoomLevel();
      _maxZoom = await controller.getMaxZoomLevel();
      if (!mounted) return;
      setState(() {
        _isCameraInitialized = true;
        _currentZoom = _minZoom;
      });
    } catch (e) {
      _setStatus('No se pudo inicializar cámara: $e');
    }
  }

  Future<void> _setZoom(double zoom) async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final clamped = zoom.clamp(_minZoom, _maxZoom);
    await controller.setZoomLevel(clamped);
    setState(() => _currentZoom = clamped);
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() => _flashOn = !_flashOn);
    await controller.setFlashMode(
        _flashOn ? FlashMode.torch : FlashMode.off);
  }

  // ---------------------------------------------------------------------------
  // Stream OCR
  // ---------------------------------------------------------------------------

  void _startScanning() {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() {
      _isScanning = true;
      _showGuide = false;
      _statusMessage = 'Moviendo la boleta lentamente…';
    });

    // Timer cada 700ms — toma un frame y lo procesa
    _frameTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      _captureAndProcess();
    });
  }

  void _stopScanning() {
    _frameTimer?.cancel();
    _frameTimer = null;
    _isProcessingFrame = false;
    if (mounted) {
      setState(() {
        _isScanning = false;
        _statusMessage = _accumulator.progressPercent >= 100
            ? '✅ ¡Lectura completa!'
            : 'Escaneo pausado — ${_accumulator.progressPercent}% detectado';
      });
    }
  }

  Future<void> _captureAndProcess() async {
    if (_isProcessingFrame) return;
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    _isProcessingFrame = true;
    try {
      // Tomar foto rápida para OCR (más fiable que image stream en iOS y Android)
      final XFile xfile = await controller.takePicture();
      final inputImage = InputImage.fromFilePath(xfile.path);
      final result = await _textRecognizer.processImage(inputImage);

      // Borrar archivo temporal
      File(xfile.path).deleteSync();

      if (!mounted) return;

      // Merge en el acumulador
      _accumulator.merge(result);

      setState(() {
        if (_accumulator.progressPercent >= 100) {
          _statusMessage = '✅ ¡Todos los campos detectados!';
        } else {
          _statusMessage =
              '${_accumulator.detectedCount} de 6 campos — ${_accumulator.progressPercent}%';
        }
      });

      // Auto-parar al llegar al 100%
      if (_accumulator.isComplete) {
        _stopScanning();
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) _showReviewSheet();
      }
    } catch (e) {
      // Silencioso — el próximo frame intentará de nuevo
    } finally {
      _isProcessingFrame = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Revisión final
  // ---------------------------------------------------------------------------

  void _showReviewSheet() {
    final model = _accumulator.buildModel();
    final validation = BoletaValidator.validate(model);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BoletaReviewSheet(boleta: model, validation: validation),
    );
  }

  void _resetScanning() {
    _stopScanning();
    setState(() {
      _accumulator.reset();
      _showGuide = true;
      _statusMessage = 'Apunta a la boleta y presiona Iniciar';
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _setStatus(String msg) {
    if (mounted) setState(() => _statusMessage = msg);
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          'Escanear Boleta',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_isCameraInitialized)
            IconButton(
              icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off,
                  color: _flashOn ? Colors.amber : Theme.of(context).dividerColor),
              onPressed: _toggleFlash,
              tooltip: 'Flash',
            ),
        ],
      ),
      body: _isCameraInitialized
          ? _buildScannerBody()
          : const Center(
              child: CircularProgressIndicator(color: Color(0xFF1691D5)),
            ),
    );
  }

  Widget _buildScannerBody() {
    final progress = _accumulator.progressPercent / 100.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Cámara con soporte Pinch-to-Zoom ────────────────────────────────
        GestureDetector(
          onScaleStart: (details) => _baseScale = _currentZoom,
          onScaleUpdate: (details) => _setZoom(_baseScale * details.scale),
          child: CameraPreview(_cameraController!),
        ),

        // ── Cuadrícula AR interactiva sobre la boleta ─────────────────────────
        BoletaGridOverlay(
          accumulator: _accumulator,
          isScanning: _isScanning,
        ),

        // ── Selector rápido de Zoom (1x, 1.5x, 2x, 3x) ──────────────────────
        Positioned(
          top: 12,
          right: 16,
          child: _buildZoomControlBar(),
        ),

        // ── Guía inicial ────────────────────────────────────────────────────
        if (_showGuide) _buildGuideOverlay(),

        // ── Panel de progreso (inferior) ────────────────────────────────────
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildProgressPanel(progress),
        ),

        // ── Botón flotante central ────────────────────────────────────────
        Positioned(
          left: 0,
          right: 0,
          bottom: 260,
          child: _buildCentralButton(),
        ),
      ],
    );
  }

  Widget _buildZoomControlBar() {
    final levels = [1.0, 1.5, 2.0, 3.0];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: levels.map((lvl) {
          final isSelected = (_currentZoom - lvl).abs() < 0.25;
          return GestureDetector(
            onTap: () => _setZoom(lvl),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF1691D5) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${lvl.toStringAsFixed(lvl == lvl.toInt() ? 0 : 1)}x',
                style: TextStyle(
                  color: isSelected ? Colors.white : Theme.of(context).dividerColor,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Overlay guía inicial ──────────────────────────────────────────────────
  Widget _buildGuideOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 260,
              height: 360,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF1691D5), width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.picture_as_pdf_rounded,
                        color: Color(0xFF1691D5), size: 48),
                    SizedBox(height: 12),
                    Text(
                      'Centra la boleta\ndentro del marco',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Luego presiona INICIAR\ny muévela lentamente',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).dividerColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Botón Iniciar / Detener ───────────────────────────────────────────────
  Widget _buildCentralButton() {
    final int pct = _accumulator.progressPercent;

    if (_isScanning) {
      return Center(
        child: GestureDetector(
          onTap: _stopScanning,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Colors.redAccent.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 4)
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.stop_rounded, color: Colors.white, size: 28),
                Text('PARAR',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );
    }

    // Parado — mostrar botón segun estado
    if (pct > 0 && pct < 100) {
      // Partial — opción de continuar o revisar
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _actionButton(
            icon: Icons.replay_rounded,
            label: 'Reiniciar',
            color: Theme.of(context).dividerColor,
            onTap: _resetScanning,
          ),
          _actionButton(
            icon: Icons.play_arrow_rounded,
            label: 'Continuar',
            color: const Color(0xFF1691D5),
            size: 72,
            onTap: _startScanning,
          ),
          _actionButton(
            icon: Icons.check_rounded,
            label: 'Revisar',
            color: Colors.teal,
            onTap: _showReviewSheet,
          ),
        ],
      );
    }

    if (pct >= 100) {
      return Center(
        child: _actionButton(
          icon: Icons.check_circle_rounded,
          label: 'Ver datos',
          color: Colors.teal,
          size: 80,
          onTap: _showReviewSheet,
        ),
      );
    }

    // Inicial — solo Iniciar
    return Center(
      child: GestureDetector(
        onTap: _startScanning,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF1691D5),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF1691D5).withOpacity(0.5),
                  blurRadius: 24,
                  spreadRadius: 4)
            ],
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
              Text('INICIAR',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    double size = 56,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: size * 0.38),
            Text(label,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // ── Panel de progreso inferior ────────────────────────────────────────────
  Widget _buildProgressPanel(double progress) {
    final status = _accumulator.fieldStatus;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: Color(0xCC0F1420),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Status & porcentaje
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(_statusMessage,
                    style: TextStyle(color: Theme.of(context).dividerColor, fontSize: 11),
                    overflow: TextOverflow.ellipsis),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _progressColor(progress).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _progressColor(progress).withOpacity(0.5)),
                ),
                child: Text(
                  '${_accumulator.progressPercent}%',
                  style: TextStyle(
                    color: _progressColor(progress),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Barra de progreso
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Theme.of(context).dividerColor,
              valueColor: AlwaysStoppedAnimation(_progressColor(progress)),
            ),
          ),
          const SizedBox(height: 12),

          // Grid de campos
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: status.entries.map((e) {
              final done = e.value;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: done
                      ? Colors.teal.withOpacity(0.15)
                      : Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: done ? Colors.teal.withOpacity(0.5) : Theme.of(context).dividerColor,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: done ? Colors.teal : Theme.of(context).dividerColor,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      e.key,
                      style: TextStyle(
                        color: done ? Colors.white : Theme.of(context).dividerColor,
                        fontSize: 10,
                        fontWeight: done ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _progressColor(double p) {
    if (p >= 1.0) return Colors.teal;
    if (p >= 0.6) return const Color(0xFF1691D5);
    if (p >= 0.3) return Colors.amber;
    return Theme.of(context).dividerColor;
  }
}
