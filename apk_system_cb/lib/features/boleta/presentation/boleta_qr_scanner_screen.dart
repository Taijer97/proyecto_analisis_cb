import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/providers/providers.dart';
import '../../../core/services/share_intent_service.dart';
import '../../../core/widgets/custom_alert.dart';
import '../data/boleta_qr_service.dart';
import '../domain/boleta_qr_models.dart';
import '../providers/boleta_qr_provider.dart';
import '../providers/boleta_providers.dart';
import 'boleta_captcha_dialog.dart';
import 'boleta_upload_screen.dart';

/// Screen interactiva y ultra-profesional para escanear códigos QR de Boletas Minedu.
class BoletaQrScannerScreen extends ConsumerStatefulWidget {
  const BoletaQrScannerScreen({super.key, this.initialImagePath, this.initialPdfPath});

  /// Imagen recibida desde "Compartir" de otra app: se busca el QR en ella al abrir.
  final String? initialImagePath;

  /// PDF recibido desde "Compartir": se convierten sus páginas en imagen y se busca el QR
  /// (no se extraen los datos del texto del PDF; se usa la boleta oficial vía QR).
  final String? initialPdfPath;

  @override
  ConsumerState<BoletaQrScannerScreen> createState() =>
      _BoletaQrScannerScreenState();
}

class _BoletaQrScannerScreenState extends ConsumerState<BoletaQrScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _laserAnimationController;
  late Animation<double> _laserAnimation;

  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _laserAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _laserAnimation = CurvedAnimation(
      parent: _laserAnimationController,
      curve: Curves.easeInOut,
    );
    _laserAnimationController.repeat(reverse: true);

    final initialImage = widget.initialImagePath;
    final initialPdf = widget.initialPdfPath;
    if (initialImage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _processImageFile(initialImage));
    } else if (initialPdf != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _processPdfFile(initialPdf));
    }
  }

  @override
  void dispose() {
    _laserAnimationController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final String? rawValue = barcode.rawValue;
      if (rawValue != null && rawValue.trim().isNotEmpty) {
        final url = rawValue.trim();
        if (url.startsWith('http://') || url.startsWith('https://')) {
          HapticFeedback.heavyImpact();
          await _processUrl(url);
          break;
        }
      }
    }
  }

  Future<void> _processUrl(String url) async {
    setState(() {
      _isProcessing = true;
    });

    bool loadingShown = false;
    try {
      _scannerController.stop();

      // Ajustes → "Lectura Automática de QR Boleta" apagada: ir directo al captcha manual.
      final autoPref = await ref.read(secureStorageProvider).read(key: kBoletaQrAutomaticaKey);
      if (autoPref == 'false') {
        if (!mounted) return;
        final manual = await BoletaCaptchaDialog.show(context, qrUrl: url);
        if (manual == null || !manual.success || manual.datos == null) {
          _restartScanner();
          return;
        }
        await _aplicarBoleta(manual);
        return;
      }

      if (mounted) {
        loadingShown = true;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => PopScope(
            canPop: false,
            child: Dialog(
              backgroundColor: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: const Color(0xFF1691D5).withValues(alpha: 0.3)),
              ),
              child: const Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: Color(0xFF1691D5),
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Consultando boleta Minedu...',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Obteniendo datos de ingresos y descuentos desde el servidor oficial.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      BoletaQrResponse response = await BoletaQrService.processQrUrl(url);

      if (mounted && loadingShown) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      loadingShown = false;

      // Respaldo: si la lectura automática falla, el asesor ingresa el captcha a mano.
      if (!(response.success && response.datos != null)) {
        if (!mounted) return;
        final manual = await BoletaCaptchaDialog.show(
          context,
          qrUrl: url,
          motivo: response.error ?? 'La lectura automática no devolvió datos.',
        );
        if (manual == null || !manual.success || manual.datos == null) {
          _restartScanner();
          return;
        }
        response = manual;
      }

      await _aplicarBoleta(response);
    } catch (e) {
      if (mounted) {
        if (loadingShown) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        CustomAlert.show(
          context,
          title: 'Error Inesperado',
          message: 'Ocurrió un error al procesar el código QR: $e',
          type: AlertType.error,
        );
      }
      _restartScanner();
    }
  }

  /// Confirma la boleta leída (con opción de descargar el PDF) y la carga en la evaluación.
  Future<void> _aplicarBoleta(BoletaQrResponse response) async {
    final datos = response.datos!;

    if (datos.esAntigua && mounted) {
      final bool? continuar = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: Colors.amberAccent, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Alerta: Boleta Antigua',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'La boleta escaneada corresponde al periodo "${datos.periodo}", la cual tiene 2 meses o más de antigüedad.',
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amberAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.amberAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: const Text(
                  '⚠️ Se recomienda solicitar al docente la boleta del mes actual o anterior para una evaluación válida.',
                  style: TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: const Color(0xFF0F172A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Usar de todos modos',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );

      if (continuar != true) {
        _restartScanner();
        return;
      }
    }

    if (!mounted) return;
    final bool? usar = await _mostrarResultado(response);
    if (usar != true) {
      _restartScanner();
      return;
    }

    ref.read(boletaQrProvider.notifier).setBoleta(datos);
    ref.read(boletaScaneadaProvider.notifier).set(datos.toBoletaModel());

    if (mounted) {
      CustomAlert.show(
        context,
        title: 'Boleta Procesada',
        message:
            'Boleta de ${datos.nombreCompleto} (${datos.periodo}) cargada exitosamente.',
        type: AlertType.success,
        icon: Icons.check_circle_rounded,
        duration: const Duration(seconds: 3),
      );
      Navigator.pop(context, true);
    }
  }

  /// Resumen de la boleta leída con botón opcional para descargar el PDF.
  /// Devuelve true si el asesor decide usar la boleta en la evaluación.
  Future<bool?> _mostrarResultado(BoletaQrResponse response) {
    final datos = response.datos!;
    bool descargando = false;

    Widget fila(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                child: Text(label,
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              ),
              Expanded(
                child: Text(value.isEmpty ? '—' : value,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.greenAccent.withValues(alpha: 0.3)),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 26),
              SizedBox(width: 10),
              Expanded(
                child: Text('Boleta obtenida',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fila('Titular', datos.nombreCompleto),
              fila('DNI', datos.dni),
              fila('Periodo', datos.periodo),
              fila('UGEL', datos.ugel),
              if (response.tienePdf) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: descargando
                        ? null
                        : () async {
                            setDialogState(() => descargando = true);
                            await _descargarPdf(response);
                            if (ctx.mounted) setDialogState(() => descargando = false);
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.amberAccent.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: descargando
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(color: Colors.amberAccent, strokeWidth: 2),
                          )
                        : const Icon(Icons.download_rounded, color: Colors.amberAccent, size: 18),
                    label: const Text('Descargar PDF',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Escanear otra', style: TextStyle(color: Color(0xFF94A3B8))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1691D5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Usar boleta', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  /// Descarga el PDF de la boleta a Descargas/BoletasCB del teléfono, sin abrirlo.
  Future<void> _descargarPdf(BoletaQrResponse response) async {
    try {
      final file = await BoletaQrService.guardarPdf(response.pdfBase64!, response.datos);
      final nombre = file.uri.pathSegments.last;
      String ubicacion = file.path;
      if (Platform.isAndroid) {
        ubicacion = await ShareIntentService.instance.saveToDownloads(file.path, nombre);
      }
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      CustomAlert.show(
        context,
        title: 'PDF descargado',
        message: 'Se guardó en $ubicacion',
        type: AlertType.success,
        icon: Icons.download_done_rounded,
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      if (!mounted) return;
      CustomAlert.show(
        context,
        title: 'No se pudo guardar el PDF',
        message: '$e',
        type: AlertType.error,
      );
    }
  }

  void _restartScanner() {
    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
      _scannerController.start();
    }
  }

  Future<void> _scanQrFromGallery() async {
    if (_isProcessing) return;

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      await _processImageFile(image.path);
    } catch (e) {
      if (mounted) {
        CustomAlert.show(
          context,
          title: 'Error al Leer Imagen',
          message: 'Ocurrió un error al abrir la galería: $e',
          type: AlertType.error,
        );
      }
    }
  }

  /// Busca el QR de la boleta en una imagen (galería o compartida desde otra app).
  Future<void> _processImageFile(String imagePath) =>
      _processImageFiles([imagePath], origen: 'la imagen');

  Future<void> _processPdfFile(String pdfPath) async {
    List<String> paginas;
    try {
      paginas = await ShareIntentService.instance.renderPdfPages(pdfPath);
    } catch (e) {
      if (mounted) {
        CustomAlert.show(
          context,
          title: 'No se pudo abrir el PDF',
          message: 'El archivo PDF está dañado o protegido: $e',
          type: AlertType.error,
        );
      }
      return;
    }
    await _processImageFiles(paginas, origen: 'el PDF');
  }

  /// Busca el QR de la boleta en varias imágenes (p. ej. las páginas de un PDF) y,
  /// con el primero que tenga la URL de la boleta, sigue el flujo normal del QR.
  Future<void> _processImageFiles(List<String> imagePaths, {String origen = 'la imagen'}) async {
    if (_isProcessing || !mounted) return;

    try {
      setState(() {
        _isProcessing = true;
      });

      String? foundUrl;
      bool huboQrSinUrl = false;
      for (final path in imagePaths) {
        final BarcodeCapture? capture = await _scannerController.analyzeImage(path);
        if (capture == null) continue;
        for (final barcode in capture.barcodes) {
          final url = barcode.rawValue?.trim() ?? '';
          if (url.startsWith('http://') || url.startsWith('https://')) {
            foundUrl = url;
            break;
          }
          if (url.isNotEmpty) huboQrSinUrl = true;
        }
        if (foundUrl != null) break;
      }

      if (foundUrl != null) {
        HapticFeedback.heavyImpact();
        await _processUrl(foundUrl);
        return;
      }
      if (mounted) {
        CustomAlert.show(
          context,
          title: huboQrSinUrl ? 'QR no válido' : 'Sin código QR',
          message: huboQrSinUrl
              ? 'El código QR de $origen no contiene una URL de Boleta Minedu válida.'
              : 'No se detectó ningún código QR en $origen. Intenta con otro archivo o escanea con la cámara.',
          type: AlertType.warning,
          icon: huboQrSinUrl ? Icons.warning_amber_rounded : Icons.qr_code_scanner_rounded,
        );
      }
    } catch (e) {
      if (mounted) {
        CustomAlert.show(
          context,
          title: 'Error al Leer Imagen',
          message: 'Ocurrió un error al procesar $origen: $e',
          type: AlertType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double scanAreaSize = MediaQuery.of(context).size.width * 0.70;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Visor de Cámara de alta velocidad
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error, child) {
              return Container(
                color: const Color(0xFF0F172A),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_rounded,
                        color: Colors.amberAccent, size: 64),
                    const SizedBox(height: 16),
                    const Text(
                      'Permiso de Cámara Requerido',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Para escanear el código QR de la boleta Minedu se requiere conceder acceso a la cámara.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1691D5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar Permiso'),
                      onPressed: () => _scannerController.start(),
                    ),
                  ],
                ),
              );
            },
          ),

          // 2. Máscara de sombreado profesional + Animación Láser de Escaneo
          AnimatedBuilder(
            animation: _laserAnimation,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: _ScannerOverlayPainter(
                  scanAreaSize: scanAreaSize,
                  scanLineProgress: _laserAnimation.value,
                  scanLineColor: const Color(0xFF1691D5),
                ),
              );
            },
          ),

          // 3. Header flotante estilo Glassmorphism
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Escanear QR Boleta Minedu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'CÁMARA EN VIVO',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Linterna (Flash)
                  ValueListenableBuilder(
                    valueListenable: _scannerController,
                    builder: (context, state, child) {
                      final isTorchOn = state.torchState == TorchState.on;
                      return IconButton(
                        icon: Icon(
                          isTorchOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          color: isTorchOn ? Colors.amberAccent : Colors.white,
                          size: 22,
                        ),
                        tooltip: 'Linterna',
                        onPressed: () => _scannerController.toggleTorch(),
                      );
                    },
                  ),
                  // Cambiar cámara
                  ValueListenableBuilder(
                    valueListenable: _scannerController,
                    builder: (context, state, child) {
                      return IconButton(
                        icon: const Icon(Icons.flip_camera_ios_rounded,
                            color: Colors.white, size: 22),
                        tooltip: 'Cambiar Cámara',
                        onPressed: () => _scannerController.switchCamera(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // 4. Chip flotante de instrucción arriba del recuadro
          Positioned(
            top: MediaQuery.of(context).size.height / 2 - (scanAreaSize / 2) - 65,
            left: 24,
            right: 24,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF1691D5).withValues(alpha: 0.4),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.qr_code_scanner_rounded,
                        color: Color(0xFF1691D5), size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Enfoca el código QR de la boleta de pago',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 5. Panel inferior de acciones rápidas
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.document_scanner_rounded,
                            color: Color(0xFF1691D5), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '¿Tienes la boleta en formato digital?',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Importa una imagen con el QR o carga la boleta PDF.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      // Subir Imagen QR desde Galería
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _scanQrFromGallery,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1691D5),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.photo_library_rounded, size: 16),
                          label: const Text(
                            'Imagen QR',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Subir PDF directamente
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final bool? result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const BoletaUploadScreen()),
                            );
                            if (result == true && context.mounted) {
                              Navigator.pop(context, true);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.06),
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.picture_as_pdf_rounded,
                              color: Colors.amberAccent, size: 16),
                          label: const Text(
                            'Subir PDF',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter para dibujar la máscara oscura semitransparente,
/// el recuadro redondeado de enfoque, corchetes en las 4 esquinas
/// y la línea láser con resplandor en movimiento continuo.
class _ScannerOverlayPainter extends CustomPainter {
  final double scanAreaSize;
  final double scanLineProgress;
  final Color scanLineColor;

  _ScannerOverlayPainter({
    required this.scanAreaSize,
    required this.scanLineProgress,
    this.scanLineColor = const Color(0xFF1691D5),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 25),
      width: scanAreaSize,
      height: scanAreaSize,
    );
    const cornerRadius = 24.0;
    final rrect = RRect.fromRectAndRadius(scanRect, const Radius.circular(cornerRadius));

    // 1. Máscara oscura semitransparente fuera del visor
    final backgroundPath = Path()..addRect(rect);
    final cutoutPath = Path()..addRRect(rrect);
    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    canvas.drawPath(overlayPath, overlayPaint);

    // 2. Borde sutil del marco recuadro
    final borderPaint = Paint()
      ..color = scanLineColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(rrect, borderPaint);

    // 3. Resplandor inferior de la línea láser
    final lineY = scanRect.top + (scanRect.height * scanLineProgress);

    final lineGlowPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          scanLineColor.withValues(alpha: 0.0),
          scanLineColor.withValues(alpha: 0.35),
          scanLineColor.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromLTWH(scanRect.left, lineY - 10, scanRect.width, 20),
      )
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTRB(scanRect.left + 16, lineY - 8, scanRect.right - 16, lineY + 8),
      lineGlowPaint,
    );

    // 4. Línea Láser principal con degradado
    final lineGradient = LinearGradient(
      colors: [
        scanLineColor.withValues(alpha: 0.0),
        scanLineColor.withValues(alpha: 0.85),
        scanLineColor,
        scanLineColor.withValues(alpha: 0.85),
        scanLineColor.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
    );

    final linePaint = Paint()
      ..shader = lineGradient.createShader(
        Rect.fromLTWH(scanRect.left, lineY - 1.5, scanRect.width, 3),
      )
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(scanRect.left + 16, lineY),
      Offset(scanRect.right - 16, lineY),
      linePaint,
    );

    // 5. Corchetes blancos estilizados en las 4 esquinas
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    const cornerLength = 26.0;
    final left = scanRect.left;
    final right = scanRect.right;
    final top = scanRect.top;
    final bottom = scanRect.bottom;

    // Esquina Superior Izquierda
    canvas.drawPath(
      Path()
        ..moveTo(left, top + cornerLength)
        ..lineTo(left, top + cornerRadius)
        ..arcToPoint(Offset(left + cornerRadius, top),
            radius: const Radius.circular(cornerRadius))
        ..lineTo(left + cornerLength, top),
      cornerPaint,
    );

    // Esquina Superior Derecha
    canvas.drawPath(
      Path()
        ..moveTo(right - cornerLength, top)
        ..lineTo(right - cornerRadius, top)
        ..arcToPoint(Offset(right, top + cornerRadius),
            radius: const Radius.circular(cornerRadius))
        ..lineTo(right, top + cornerLength),
      cornerPaint,
    );

    // Esquina Inferior Izquierda
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - cornerLength)
        ..lineTo(left, bottom - cornerRadius)
        ..arcToPoint(Offset(left + cornerRadius, bottom),
            radius: const Radius.circular(cornerRadius))
        ..lineTo(left + cornerLength, bottom),
      cornerPaint,
    );

    // Esquina Inferior Derecha
    canvas.drawPath(
      Path()
        ..moveTo(right - cornerLength, bottom)
        ..lineTo(right - cornerRadius, bottom)
        ..arcToPoint(Offset(right, bottom - cornerRadius),
            radius: const Radius.circular(cornerRadius))
        ..lineTo(right, bottom - cornerLength),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return oldDelegate.scanLineProgress != scanLineProgress ||
        oldDelegate.scanAreaSize != scanAreaSize;
  }
}
