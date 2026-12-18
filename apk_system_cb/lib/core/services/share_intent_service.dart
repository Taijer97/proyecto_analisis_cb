import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Archivo recibido desde el menú "Compartir" de otra app (copiado a la caché de la app).
class SharedFile {
  final String path;
  final String name;
  final String mimeType;

  const SharedFile({required this.path, required this.name, required this.mimeType});

  bool get isPdf => mimeType == 'application/pdf' || name.toLowerCase().endsWith('.pdf');
  bool get isImage => mimeType.startsWith('image/') ||
      RegExp(r'\.(jpe?g|png|webp|gif|bmp|heic)$', caseSensitive: false).hasMatch(name);

  static SharedFile? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final path = raw['path']?.toString();
    if (path == null || path.isEmpty) return null;
    return SharedFile(
      path: path,
      name: raw['name']?.toString() ?? 'compartido',
      mimeType: raw['mimeType']?.toString() ?? '',
    );
  }
}

/// Puente con el código nativo (MainActivity.kt, canal `cb/share`).
/// El archivo queda en [pending] hasta que una pantalla con sesión iniciada lo consume,
/// así se procesa aunque la app se haya abierto en el login.
class ShareIntentService {
  ShareIntentService._();
  static final ShareIntentService instance = ShareIntentService._();

  static const MethodChannel _channel = MethodChannel('cb/share');

  final ValueNotifier<SharedFile?> pending = ValueNotifier<SharedFile?>(null);
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || defaultTargetPlatform != TargetPlatform.android || kIsWeb) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedFile') {
        final file = SharedFile.fromMap(call.arguments);
        if (file != null) pending.value = file;
      }
      return null;
    });
    try {
      final file = SharedFile.fromMap(await _channel.invokeMethod('getInitialSharedFile'));
      if (file != null) pending.value = file;
    } catch (e) {
      debugPrint('ShareIntentService: no se pudo leer el archivo compartido: $e');
    }
  }

  /// Convierte las primeras páginas de un PDF en imágenes (para buscar el QR de la boleta).
  Future<List<String>> renderPdfPages(String pdfPath, {int maxPages = 3}) async {
    final res = await _channel.invokeMethod<List<dynamic>>(
      'renderPdfPages',
      {'path': pdfPath, 'maxPages': maxPages},
    );
    return (res ?? const []).map((e) => e.toString()).toList();
  }

  /// Guarda una copia del archivo en Descargas/BoletasCB del teléfono (sin abrirlo).
  /// Devuelve la ubicación para mostrarla al usuario.
  Future<String> saveToDownloads(String path, String name, {String mimeType = 'application/pdf'}) async {
    final res = await _channel.invokeMethod<String>(
      'saveToDownloads',
      {'path': path, 'name': name, 'mimeType': mimeType},
    );
    return res ?? name;
  }

  /// Entrega el archivo pendiente (si hay) y lo marca como atendido.
  SharedFile? take() {
    final file = pending.value;
    pending.value = null;
    return file;
  }
}
