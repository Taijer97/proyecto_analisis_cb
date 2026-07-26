import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/boleta_ocr_service.dart';
import '../../data/boleta_parser.dart';
import '../../data/boleta_preprocessor.dart';
import '../../data/boleta_validator.dart';
import '../../providers/boleta_providers.dart';
import '../boleta_review_sheet.dart';
import 'camera_frame_overlay.dart';

/// Pantalla principal del escáner de boletas de pago MINEDU.
/// Muestra la vista previa de la cámara con guía de encuadre,
/// captura la foto, la procesa con OCR y muestra los resultados.
class BoletaScannerScreen extends ConsumerStatefulWidget {
  const BoletaScannerScreen({super.key});

  @override
  ConsumerState<BoletaScannerScreen> createState() => _BoletaScannerScreenState();
}

class _BoletaScannerScreenState extends ConsumerState<BoletaScannerScreen> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _cameraReady = false;
  bool _flashOn = false;
  XFile? _capturedPhoto;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _cameraError = 'No se encontraron cámaras disponibles.');
        return;
      }
      final backCamera = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );
      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.max,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _cameraReady = true);
    } catch (e) {
      if (mounted) setState(() => _cameraError = 'Error al inicializar cámara: $e');
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null) return;
    setState(() => _flashOn = !_flashOn);
    await _cameraController!.setFlashMode(
      _flashOn ? FlashMode.torch : FlashMode.off,
    );
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraReady) return;
    try {
      final photo = await _cameraController!.takePicture();
      setState(() => _capturedPhoto = photo);
    } catch (e) {
      _showError('Error al capturar foto: $e');
    }
  }

  Future<void> _processPhoto() async {
    if (_capturedPhoto == null) return;
    ref.read(boletaScanStateProvider.notifier).setProcessing(true);

    try {
      // 1. Preprocesar imagen
      final processedFile = await BoletaPreprocessor.process(_capturedPhoto!.path);

      // 2. OCR
      final recognizedText = await BoletaOcrService.extractText(processedFile);

      // 3. Parsear
      final boleta = BoletaParser.parse(recognizedText);

      // 4. Validar
      final validation = BoletaValidator.validate(boleta);

      ref.read(boletaScanStateProvider.notifier).setResult(boleta, validation);

      // 5. Mostrar hoja de revisión
      if (mounted) {
        await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => BoletaReviewSheet(boleta: boleta, validation: validation),
        );
      }
    } catch (e) {
      ref.read(boletaScanStateProvider.notifier).setError('Error al procesar boleta: $e');
      _showError('Error al procesar la boleta. Intente nuevamente.');
    }
  }

  void _retakePhoto() {
    setState(() => _capturedPhoto = null);
    ref.read(boletaScanStateProvider.notifier).reset();
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    BoletaPreprocessor.cleanTemp();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(boletaScanStateProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          'Escanear Boleta de Pago',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_capturedPhoto == null && _cameraReady)
            IconButton(
              icon: Icon(
                _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                color: _flashOn ? const Color(0xFF1691D5) : Colors.white54,
              ),
              onPressed: _toggleFlash,
              tooltip: 'Flash',
            ),
        ],
      ),
      body: _buildBody(scanState),
    );
  }

  Widget _buildBody(BoletaScanState scanState) {
    // Error de cámara
    if (_cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt_outlined, size: 64, color: Colors.white30),
              const SizedBox(height: 16),
              Text(_cameraError!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    // Pantalla de foto capturada
    if (_capturedPhoto != null) {
      return _buildPreviewScreen(scanState);
    }

    // Vista de cámara
    return _buildCameraView();
  }

  Widget _buildCameraView() {
    if (!_cameraReady || _cameraController == null) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1691D5)));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Preview de cámara
        CameraPreview(_cameraController!),

        // Overlay con guía
        CustomPaint(painter: CameraFrameOverlay()),

        // Instrucciones
        Positioned(
          top: 20,
          left: 0, right: 0,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '📄 Centra la boleta dentro del recuadro\nBuena iluminación = mayor precisión',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),

        // Botón de captura
        Positioned(
          bottom: 40,
          left: 0, right: 0,
          child: Center(
            child: GestureDetector(
              onTap: _capturePhoto,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFF1691D5), width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1691D5).withOpacity(0.4),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF0F1420), size: 34),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewScreen(BoletaScanState scanState) {
    return Column(
      children: [
        // Vista previa de la imagen capturada
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(File(_capturedPhoto!.path), fit: BoxFit.contain),
              if (scanState.isProcessing)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF1691D5)),
                        SizedBox(height: 16),
                        Text(
                          'Procesando boleta con OCR...',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Esto puede tardar unos segundos',
                          style: TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Botones de acción
        if (!scanState.isProcessing)
          Container(
            color: const Color(0xFF0F1420),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: const Text('Retomar'),
                    onPressed: _retakePhoto,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1691D5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.document_scanner_rounded, size: 20),
                    label: const Text('Procesar OCR', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: _processPhoto,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
