import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../domain/boleta_qr_models.dart';

class BoletaQrService {
  static const String endpoint = 'https://read-boletas.jamuywasi.com/api/boleta/auto';
  static const String bearerToken =
      'opq_2heEljZMlu2JZvAek2EXxXNVMRIxxbRzsaNlCec9lcg';

  /// Procesa la URL obtenida del QR de Minedu enviándola a la API de lectura de boletas
  static Future<BoletaQrResponse> processQrUrl(String qrUrl) async {
    try {
      debugPrint('BoletaQrService: Enviando URL de QR a la API Minedu: $qrUrl');

      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: {
              'accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $bearerToken',
              'User-Agent': 'SystemCreditApp/1.0',
            },
            body: json.encode({'url': qrUrl.trim()}),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> body = json.decode(response.body);
        final result = BoletaQrResponse.fromJson(body);
        if (result.success && result.datos != null) {
          debugPrint(
              'BoletaQrService: Boleta procesada con éxito para DNI ${result.datos!.dni} (${result.datos!.periodo})');
        } else {
          debugPrint('BoletaQrService: API retornó error: ${result.error}');
        }
        return result;
      } else {
        debugPrint(
            'BoletaQrService: Error HTTP ${response.statusCode} -> ${response.body}');
        return BoletaQrResponse(
          success: false,
          error:
              'Error en servidor de boletas (HTTP ${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('BoletaQrService: Excepción al consultar API boletas: $e');
      return BoletaQrResponse(
        success: false,
        error: 'No se pudo conectar con el servidor de boletas: $e',
      );
    }
  }
}
