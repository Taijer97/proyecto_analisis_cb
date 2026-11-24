import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../domain/boleta_qr_models.dart';

/// Cliente de la API read-boletas (Minedu).
///
/// Flujo automático: POST /api/boleta/auto (la API resuelve el captcha sola).
/// Flujo manual (respaldo cuando el automático falla):
///   1. POST /api/boleta/iniciar  -> sesion_id + imagen del captcha
///   2. GET  /api/boleta/captcha/{sesion_id} -> imagen GIF del captcha (si hace falta recargarla)
///   3. POST /api/boleta/validar  -> PDF + datos (o un captcha nuevo si se ingresó mal)
class BoletaQrService {
  static const String baseUrl = 'https://read-boletas.jamuywasi.com/api/boleta';
  static const String endpoint = '$baseUrl/auto';
  static const String bearerToken =
      'opq_2heEljZMlu2JZvAek2EXxXNVMRIxxbRzsaNlCec9lcg';

  static Map<String, String> get _headers => {
        'accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
        'User-Agent': 'SystemCreditApp/1.0',
      };

  /// Extrae un mensaje de error legible de una respuesta de la API.
  static String _errorFrom(http.Response response) {
    try {
      final body = json.decode(response.body);
      if (body is Map) {
        final msg = body['error'] ?? body['detail'] ?? body['message'];
        if (msg != null) return msg.toString();
      }
    } catch (_) {}
    return 'Error en servidor de boletas (HTTP ${response.statusCode})';
  }

  /// Procesa la URL obtenida del QR de Minedu enviándola a la API de lectura automática.
  static Future<BoletaQrResponse> processQrUrl(String qrUrl) async {
    try {
      debugPrint('BoletaQrService: Enviando URL de QR a la API Minedu (auto)');

      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: _headers,
            body: json.encode({'url': qrUrl.trim()}),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> body = json.decode(response.body);
        final result = BoletaQrResponse.fromJson(body);
        if (result.success && result.datos != null) {
          debugPrint(
              'BoletaQrService: Boleta procesada con éxito (${result.datos!.periodo})');
        } else {
          debugPrint('BoletaQrService: API auto retornó error: ${result.error}');
        }
        return result;
      } else {
        debugPrint('BoletaQrService: Error HTTP ${response.statusCode} en auto');
        return BoletaQrResponse(success: false, error: _errorFrom(response));
      }
    } catch (e) {
      debugPrint('BoletaQrService: Excepción al consultar API boletas: $e');
      return BoletaQrResponse(
        success: false,
        error: 'No se pudo conectar con el servidor de boletas: $e',
      );
    }
  }

  /// Paso 1 del flujo manual: abre una sesión y obtiene la imagen del captcha.
  static Future<BoletaCaptchaSesion> iniciarManual(String qrUrl) async {
    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$baseUrl/iniciar'),
            headers: _headers,
            body: json.encode({'url': qrUrl.trim()}),
          )
          .timeout(const Duration(seconds: 45));
    } catch (e) {
      throw BoletaQrException('No se pudo conectar con el servidor de boletas: $e');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw BoletaQrException(_errorFrom(response));
    }

    final Map<String, dynamic> body = json.decode(response.body);
    final sesionId = body['sesion_id']?.toString() ?? '';
    if (sesionId.isEmpty) {
      throw BoletaQrException(
          body['error']?.toString() ?? 'El servidor no devolvió una sesión válida.');
    }

    Uint8List? imagen;
    final b64 = body['captcha_img_base64']?.toString();
    if (b64 != null && b64.isNotEmpty) {
      imagen = base64Decode(b64);
    } else {
      imagen = await obtenerCaptcha(sesionId);
    }

    final expira = body['expira_en_seg'];
    return BoletaCaptchaSesion(
      sesionId: sesionId,
      imagen: imagen,
      expiraEnSeg: expira is num ? expira.toInt() : 600,
    );
  }

  /// Paso 2 del flujo manual: descarga la imagen (GIF) del captcha de una sesión.
  static Future<Uint8List> obtenerCaptcha(String sesionId) async {
    final http.Response response;
    try {
      response = await http.get(
        Uri.parse('$baseUrl/captcha/$sesionId'),
        headers: {
          'Authorization': 'Bearer $bearerToken',
          'User-Agent': 'SystemCreditApp/1.0',
        },
      ).timeout(const Duration(seconds: 30));
    } catch (e) {
      throw BoletaQrException('No se pudo descargar el captcha: $e');
    }

    if (response.statusCode != 200) {
      throw BoletaQrException(_errorFrom(response));
    }

    // La API responde la imagen directamente; por compatibilidad también aceptamos JSON con base64.
    final contentType = response.headers['content-type'] ?? '';
    if (contentType.contains('application/json')) {
      final body = json.decode(response.body);
      final b64 = (body is Map) ? body['captcha_img_base64']?.toString() : null;
      if (b64 == null || b64.isEmpty) {
        throw BoletaQrException('El servidor no devolvió la imagen del captcha.');
      }
      return base64Decode(b64);
    }
    return response.bodyBytes;
  }

  /// Paso 3 del flujo manual: envía el captcha escrito por el asesor.
  /// Si el captcha es incorrecto la respuesta trae [BoletaQrResponse.nuevoCaptchaBase64]
  /// para reintentar en la misma sesión.
  static Future<BoletaQrResponse> validarManual(String sesionId, String captcha) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/validar'),
            headers: _headers,
            body: json.encode({'sesion_id': sesionId, 'captcha': captcha.trim()}),
          )
          .timeout(const Duration(seconds: 60));

      try {
        final body = json.decode(response.body);
        if (body is Map<String, dynamic>) {
          final result = BoletaQrResponse.fromJson(body);
          if (result.success || result.error != null || result.nuevoCaptchaBase64 != null) {
            return result;
          }
        }
      } catch (_) {}

      return BoletaQrResponse(success: false, error: _errorFrom(response));
    } catch (e) {
      return BoletaQrResponse(
        success: false,
        error: 'No se pudo conectar con el servidor de boletas: $e',
      );
    }
  }

  /// Guarda el PDF de la boleta en el almacenamiento de la app y devuelve el archivo.
  static Future<File> guardarPdf(String pdfBase64, BoletaDatos? datos) async {
    final bytes = base64Decode(pdfBase64);

    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= await getApplicationDocumentsDirectory();

    final folder = Directory('${dir.path}${Platform.pathSeparator}boletas');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    String sanitize(String s) =>
        s.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_').replaceAll(RegExp(r'_+$'), '');
    final dni = sanitize(datos?.dni ?? '');
    final periodo = sanitize(datos?.periodo ?? '');
    final partes = ['boleta', if (dni.isNotEmpty) dni, if (periodo.isNotEmpty) periodo];
    final nombre = partes.length > 1
        ? '${partes.join('_')}.pdf'
        : 'boleta_${DateTime.now().millisecondsSinceEpoch}.pdf';

    final file = File('${folder.path}${Platform.pathSeparator}$nombre');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
