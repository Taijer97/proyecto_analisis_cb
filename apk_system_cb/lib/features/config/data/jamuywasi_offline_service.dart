import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class JamuywasiOfflineService {
  static const String baseUrl = 'https://gnsis-api.jamuywasi.com/api/creditos/masivos';

  // Map to track the currently active taskId for each convenio
  static final Map<String, String> _activeTaskIds = {};

  static void cancelDownload(String convenio) {
    _activeTaskIds.remove(convenio);
  }

  // Get directory for storing cached JSON files
  static Future<Directory> _getCacheDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final cacheDir = Directory(p.join(docs.path, 'jamuywasi_cache'));
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  // Get metadata file
  static Future<File> _getMetadataFile() async {
    final dir = await _getCacheDirectory();
    return File(p.join(dir.path, 'metadata.json'));
  }

  // Get metadata map
  static Future<Map<String, dynamic>> getMetadata() async {
    try {
      final file = await _getMetadataFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        return json.decode(content) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Error leyendo metadata de caché: $e');
    }
    return {};
  }

  // Save metadata entry
  static Future<void> _saveMetadataEntry(String convenio, int totalCreditos, {int ugelTotal = 0}) async {
    try {
      final meta = await getMetadata();
      meta[convenio] = {
        'total': totalCreditos,
        'ugel_total': ugelTotal,
        'fecha': DateTime.now().toIso8601String(),
      };
      final file = await _getMetadataFile();
      await file.writeAsString(json.encode(meta));
    } catch (e) {
      debugPrint('Error guardando metadata de caché: $e');
    }
  }

  // Download all credits for a given convenio (sede) with progress callback
  static Future<Map<String, dynamic>> downloadSedeCreditos({
    required String convenio,
    required String taskId,
    required void Function({
      required double progress,
      required String message,
      required int procesados,
      required int total,
    }) onProgress,
    String? existingJobId,
    void Function(String jobId)? onJobStarted,
  }) async {
    try {
      _activeTaskIds[convenio] = taskId;
      String jobId;

      if (existingJobId != null && existingJobId.isNotEmpty) {
        jobId = existingJobId;
        debugPrint('Reanudando job existente para $convenio con ID: $jobId');
        onProgress(progress: 0.05, message: 'Reconectando con descarga previa...', procesados: 0, total: 0);
      } else {
        // 1. Post to initiate search
        onProgress(progress: 0.05, message: 'Iniciando búsqueda en Cooperativa CB ($convenio)...', procesados: 0, total: 0);

        final startResponse = await http.post(
          Uri.parse(baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'accept': 'application/json',
            'x-api-key': '8598a641a090cf8cb71b2e5a918e9adf',
            'User-Agent': 'SystemCreditApp/1.0',
          },
          body: json.encode({
            'dnis': [''],
            'convenio': convenio,
            'nivel': '',
          }),
        );

        if (startResponse.statusCode != 200 && startResponse.statusCode != 202) {
          throw Exception('HTTP Error ${startResponse.statusCode}: ${startResponse.body}');
        }

        final startData = json.decode(startResponse.body) as Map<String, dynamic>;
        if (startData['success'] != true || startData['job_id'] == null) {
          throw Exception(startData['mensaje'] ?? 'Error al iniciar job de descarga.');
        }

        jobId = startData['job_id'].toString();
        debugPrint('Job iniciado para $convenio con ID: $jobId');
        
        // Persist the job ID through the callback
        if (onJobStarted != null) {
          onJobStarted(jobId);
        }
      }

      onProgress(progress: 0.1, message: 'Servidor procesando convenio...', procesados: 0, total: 0);

      // 2. Poll for job completion
      bool isCompleted = false;
      Map<String, dynamic>? finalResponseData;
      int consecutiveErrors = 0;
      int networkLossCount = 0;
      final DateTime startTime = DateTime.now();

      // Local trackers to persist state during signal drops
      int lastProcesados = 0;
      int lastTotal = 0;
      double lastProgress = 0.1;

      while (!isCompleted) {
        // Check if download was aborted by the user or overtaken by a newer task
        if (_activeTaskIds[convenio] != taskId) {
          throw Exception('Descarga detenida por el usuario.');
        }

        // Allow up to 25 minutes total download window to tolerate long offline periods in the field
        if (DateTime.now().difference(startTime).inMinutes > 25) {
          throw Exception('Timeout de descarga excedido (25 minutos).');
        }

        // Increased delay to 3.5 seconds to avoid choking slow cellular networks
        await Future.delayed(const Duration(milliseconds: 3500));

        // Double check cancellation after the delay
        if (_activeTaskIds[convenio] != taskId) {
          throw Exception('Descarga detenida por el usuario.');
        }

        try {
          final pollResponse = await http.get(
            Uri.parse('$baseUrl/$jobId'),
            headers: {
              'accept': 'application/json',
              'x-api-key': '8598a641a090cf8cb71b2e5a918e9adf',
              'User-Agent': 'Mozilla/5.0',
            },
          ).timeout(const Duration(seconds: 45)); // Increased timeout to 45s for large payloads

          if (pollResponse.statusCode == 200) {
            consecutiveErrors = 0;
            networkLossCount = 0;
            
            final pollData = json.decode(pollResponse.body) as Map<String, dynamic>;
            final jobInfo = pollData['job'] as Map<String, dynamic>? ?? {};
            
            List creditosList = [];
            final dataBlock = pollData['data'];
            if (dataBlock is Map && dataBlock['data'] is List) {
              creditosList = dataBlock['data'] as List;
            } else if (dataBlock is List) {
              creditosList = dataBlock;
            } else if (pollData['creditos'] is List) {
              creditosList = pollData['creditos'] as List;
            }
            
            final int total = (pollData['total'] as num?)?.toInt() ?? (jobInfo['total'] as num?)?.toInt() ?? 0;
            int procesados = (pollData['procesados'] as num?)?.toInt() ?? (jobInfo['procesados'] as num?)?.toInt() ?? 0;
            if (procesados == 0 && creditosList.isNotEmpty) {
              procesados = creditosList.length;
            }

            final String estado = pollData['estado']?.toString() ?? jobInfo['status']?.toString() ?? '';
            final bool completado = estado == 'COMPLETADO' ||
                jobInfo['completado'] == true ||
                (total > 0 && procesados >= total);
            
            final double progressFraction = total > 0
                ? (procesados / total).clamp(0.0, 1.0)
                : (((jobInfo['progreso'] as num?)?.toDouble() ?? 0.0) / 100.0).clamp(0.0, 1.0);
            
            final String msg = completado
                ? 'Finalizando descarga de créditos ($procesados/$total)...'
                : (jobInfo['mensaje']?.toString() ?? 'Procesando créditos ($procesados/$total)...');

            lastProcesados = procesados;
            lastTotal = total;
            lastProgress = completado ? 1.0 : progressFraction.clamp(0.05, 0.98);

            onProgress(
              progress: lastProgress,
              message: msg,
              procesados: lastProcesados,
              total: lastTotal,
            );

            if (completado) {
              isCompleted = true;
              finalResponseData = pollData;
            }
          } else if (pollResponse.statusCode == 502 || pollResponse.statusCode == 503 || pollResponse.statusCode == 504) {
            networkLossCount++;
            debugPrint('Advertencia: Servidor temporalmente no disponible (HTTP ${pollResponse.statusCode}) ($networkLossCount/120)');
            
            onProgress(
              progress: lastProgress,
              message: 'Servidor reconectando... ($networkLossCount/120)',
              procesados: lastProcesados,
              total: lastTotal,
            );
            
            // Wait 8 seconds checking for user cancellation every second
            for (int i = 0; i < 8; i++) {
              await Future.delayed(const Duration(seconds: 1));
              if (_activeTaskIds[convenio] != taskId) {
                throw Exception('Descarga detenida por el usuario.');
              }
            }
            
            if (networkLossCount >= 120) {
              throw Exception('Servidor no disponible tras varios intentos. Descarga cancelada.');
            }
          } else {
            consecutiveErrors++;
            debugPrint('Advertencia: Reintento de red por respuesta HTTP ${pollResponse.statusCode} ($consecutiveErrors/15)');
            if (consecutiveErrors >= 15) {
              throw Exception('Error continuo en servidor HTTP ${pollResponse.statusCode}');
            }
          }
        } catch (err) {
          final errStr = err.toString();
          if (errStr.contains('detenida por el usuario')) {
            rethrow;
          }

          final bool isNetworkError = errStr.contains('SocketException') || 
                                     errStr.contains('Failed host lookup') || 
                                     errStr.contains('Network is unreachable') || 
                                     errStr.contains('Connection timed out') ||
                                     errStr.contains('ClientException') ||
                                     errStr.contains('Software caused connection abort');

          if (isNetworkError) {
            networkLossCount++;
            debugPrint('Advertencia: Conexión de red perdida ($networkLossCount/120): $err');
            
            onProgress(
              progress: lastProgress,
              message: 'Señal inestable. Reconectando... ($networkLossCount/120)',
              procesados: lastProcesados,
              total: lastTotal,
            );

            // Wait 8 seconds checking for user cancellation every second
            for (int i = 0; i < 8; i++) {
              await Future.delayed(const Duration(seconds: 1));
              if (_activeTaskIds[convenio] != taskId) {
                throw Exception('Descarga detenida por el usuario.');
              }
            }
            
            if (networkLossCount >= 120) { // ~16 minutes of signal loss
              throw Exception('Se agotaron los intentos de reconexión (16 min sin señal). Descarga cancelada.');
            }
          } else {
            consecutiveErrors++;
            debugPrint('Advertencia: Reintento por error de API ($consecutiveErrors/15): $err');
            if (consecutiveErrors >= 15) {
              rethrow;
            }
          }
        }
      }

      if (finalResponseData == null) {
        throw Exception('No se obtuvo respuesta final del servidor.');
      }

      // 3. Save creditos to local file
      List creditosList = [];
      final dataBlock = finalResponseData['data'];
      if (dataBlock is Map && dataBlock['data'] is List) {
        creditosList = dataBlock['data'] as List;
      } else if (dataBlock is List) {
        creditosList = dataBlock;
      } else if (finalResponseData['creditos'] is List) {
        creditosList = finalResponseData['creditos'] as List;
      }

      // Filter valid credito items: the real Jamuywasi API returns items with keys:
      // { consulta, credito, resumen_cuotas, historial_cuotas }
      // There is NO 'success' field at item level — validate by presence of 'credito' map.
      final validCreditos = creditosList.where((c) {
        if (c is! Map) return false;
        if (c['credito'] is Map) return true;        // Real structure: {credito: {...}}
        if (c['success'] == true) return true;        // Legacy fallback
        if (c['id'] != null && c['dni'] != null) return true; // Flat structure fallback
        return false;
      }).toList();

      onProgress(
        progress: 0.95,
        message: 'Guardando ${validCreditos.length} créditos en memoria...',
        procesados: validCreditos.length,
        total: validCreditos.length,
      );

      final cacheDir = await _getCacheDirectory();
      final cacheFile = File(p.join(cacheDir.path, 'cache_$convenio.json'));
      await cacheFile.writeAsString(json.encode(validCreditos));

      // 3.5 Descargar Data Ugel desde el Backend de CB
      onProgress(
        progress: 0.96,
        message: 'Descargando base de plazas UGEL local...',
        procesados: 0,
        total: 0,
      );

      final List ugelDataList = await _downloadUgelData(convenio, taskId);

      onProgress(
        progress: 0.98,
        message: 'Guardando ${ugelDataList.length} plazas en memoria...',
        procesados: ugelDataList.length,
        total: ugelDataList.length,
      );

      final cacheFileUgel = File(p.join(cacheDir.path, 'cache_ugel_$convenio.json'));
      await cacheFileUgel.writeAsString(json.encode(ugelDataList));

      // 4. Save metadata
      await _saveMetadataEntry(convenio, validCreditos.length, ugelTotal: ugelDataList.length);

      onProgress(
        progress: 1.0,
        message: '¡Guardado con éxito! Créditos y plazas listos para consulta offline.',
        procesados: validCreditos.length,
        total: validCreditos.length,
      );

      return {
        'success': true,
        'count': validCreditos.length,
        'convenio': convenio,
      };
    } catch (e) {
      debugPrint('Error en downloadSedeCreditos ($convenio): $e');
      rethrow;
    }
  }

  // Descarga selectiva de base de plazas por convenio
  static Future<List<dynamic>> _downloadUgelData(String convenio, String taskId) async {
    final storage = const FlutterSecureStorage();
    String? customUrl = await storage.read(key: 'custom_base_url');
    // Normalize URL: handle null/empty and ensure /api/v1 prefix is present
    if (customUrl == null || customUrl.isEmpty) {
      customUrl = 'https://browser-withdrawal-discussed-anime.trycloudflare.com';
    }
    if (customUrl.endsWith('/')) {
      customUrl = customUrl.substring(0, customUrl.length - 1);
    }
    if (!customUrl.endsWith('/api/v1')) {
      customUrl = '$customUrl/api/v1';
    }

    final String url = '$customUrl/data-ugel?convenio=$convenio&limit=0';
    debugPrint('Descargando Data Ugel desde: $url');

    int networkLossCount = 0;
    int consecutiveErrors = 0;

    while (true) {
      // Check if download was aborted by the user
      if (_activeTaskIds[convenio] != taskId) {
        throw Exception('Descarga detenida por el usuario.');
      }

      try {
        final response = await http.get(
          Uri.parse(url),
          headers: {
            'User-Agent': 'SystemCreditApp/1.0',
            'ngrok-skip-browser-warning': 'true',
          },
        ).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          final List list = json.decode(response.body) as List;
          return list;
        } else if (response.statusCode == 502 || response.statusCode == 503 || response.statusCode == 504) {
          networkLossCount++;
          debugPrint('Advertencia: Servidor de plazas temporalmente no disponible (HTTP ${response.statusCode}) ($networkLossCount/120)');
          
          // Wait 8 seconds checking for user cancellation every second
          for (int i = 0; i < 8; i++) {
            await Future.delayed(const Duration(seconds: 1));
            if (_activeTaskIds[convenio] != taskId) {
              throw Exception('Descarga detenida por el usuario.');
            }
          }
          
          if (networkLossCount >= 120) {
            throw Exception('Servidor de plazas no disponible tras varios intentos. Descarga de plazas cancelada.');
          }
        } else {
          consecutiveErrors++;
          debugPrint('Advertencia: Reintento de red para plazas por respuesta HTTP ${response.statusCode} ($consecutiveErrors/15)');
          if (consecutiveErrors >= 15) {
            throw Exception('Error continuo en servidor de plazas HTTP ${response.statusCode}');
          }
        }
      } catch (err) {
        final errStr = err.toString();
        if (errStr.contains('detenida por el usuario')) {
          rethrow;
        }

        final bool isNetworkError = errStr.contains('SocketException') || 
                                   errStr.contains('Failed host lookup') || 
                                   errStr.contains('Network is unreachable') || 
                                   errStr.contains('Connection timed out') ||
                                   errStr.contains('ClientException') ||
                                   errStr.contains('Software caused connection abort');

        if (isNetworkError) {
          networkLossCount++;
          debugPrint('Advertencia: Conexión de red de plazas perdida ($networkLossCount/120): $err');
          
          // Wait 8 seconds checking for user cancellation every second
          for (int i = 0; i < 8; i++) {
            await Future.delayed(const Duration(seconds: 1));
            if (_activeTaskIds[convenio] != taskId) {
              throw Exception('Descarga detenida por el usuario.');
            }
          }
          
          if (networkLossCount >= 120) {
            throw Exception('Se agotaron los intentos de reconexión para plazas. Descarga cancelada.');
          }
        } else {
          consecutiveErrors++;
          debugPrint('Advertencia: Reintento por error de API de plazas ($consecutiveErrors/15): $err');
          if (consecutiveErrors >= 15) {
            rethrow;
          }
        }
      }
    }
  }

  // Offline search by DNI across both credits cache files and Ugel data cache files
  /// Busca en la caché offline TODOS los créditos del DNI (un socio puede tener
  /// más de un contrato) y los devuelve normalizados, cada uno con su `ugel_data`.
  /// Si no hay créditos pero sí datos UGEL, devuelve un único registro sin crédito (id 0).
  static Future<List<Map<String, dynamic>>> searchOfflineByDni(String dni) async {
    final String dniBuscado = dni.trim();
    try {
      final cacheDir = await _getCacheDirectory();
      if (!await cacheDir.exists()) return [];

      final List<Map<String, dynamic>> creditMatches = [];
      final Set<String> idsVistos = {};
      Map<String, dynamic>? ugelMatch;

      // 1. Search in credits cache files (todas las coincidencias, sin cortar en la primera)
      final creditFiles = cacheDir.listSync()
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith('cache_') && !p.basename(f.path).startsWith('cache_ugel_'));

      for (var file in creditFiles) {
        try {
          final content = await file.readAsString();
          final List list = json.decode(content) as List;
          for (var item in list) {
            // Real Jamuywasi structure: { consulta, credito:{dni,...}, resumen_cuotas, historial_cuotas }
            // Legacy fallback: { success, dni, ... }
            final String? itemDni = (item is Map)
                ? (item['credito']?['dni']?.toString().trim()    // real structure
                    ?? item['dni']?.toString().trim())           // legacy flat structure
                : null;
            final bool isValidItem = item is Map && (
                item['credito'] is Map ||                         // real structure
                item['success'] == true ||                        // legacy
                (item['id'] != null && item['dni'] != null)       // flat
            );
            if (isValidItem && itemDni == dniBuscado) {
              final match = Map<String, dynamic>.from(item);
              final String clave = (match['credito']?['id'] ?? match['id'] ?? match['numero_contrato'] ?? '${creditMatches.length}').toString();
              if (idsVistos.add(clave)) creditMatches.add(match);
            }
          }
        } catch (e) {
          debugPrint('Error leyendo archivo de caché de créditos ${file.path}: $e');
        }
      }

      // 2. Search in Ugel data cache files
      final ugelFiles = cacheDir.listSync()
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith('cache_ugel_'));

      for (var file in ugelFiles) {
        try {
          final content = await file.readAsString();
          final List list = json.decode(content) as List;
          for (var item in list) {
            if (item is Map && item['dni']?.toString().trim() == dniBuscado) {
              final rawUgel = Map<String, dynamic>.from(item);
              ugelMatch = {
                'nombres': rawUgel['nombres'],
                'apellido_paterno': rawUgel['paterno'],
                'apellido_materno': rawUgel['materno'],
                'bruto': rawUgel['bruto'],
                'liquido': rawUgel['liquidez'],
                'iiee': rawUgel['ii_ee'],
                'codigo_plaza': rawUgel['cargo'],
                'fecha_cese': rawUgel['fecha_termino'],
                'codigo_unidad': rawUgel['convenio'],
                'tipser': rawUgel['tipser'],
              };
              break;
            }
          }
        } catch (e) {
          debugPrint('Error leyendo archivo de caché de ugel ${file.path}: $e');
        }
        if (ugelMatch != null) break;
      }

      if (creditMatches.isEmpty && ugelMatch == null) return [];

      // Sin créditos: un único registro con los datos UGEL
      if (creditMatches.isEmpty) {
        final ugel = ugelMatch!;
        return [
          {
            'ugel_data': ugel,
            'dni': ugel['dni'] ?? dniBuscado,
            'cliente_nombre': '${ugel['nombres'] ?? ""} ${ugel['apellido_paterno'] ?? ""} ${ugel['apellido_materno'] ?? ""}'.trim(),
            'apellidos': '${ugel['apellido_paterno'] ?? ""} ${ugel['apellido_materno'] ?? ""}'.trim(),
            'nombres': ugel['nombres'],
            'convenio': ugel['codigo_unidad'] ?? 'OFFLINE',
            'id': 0, // No credit
            'success': true,
          }
        ];
      }

      return creditMatches.map((creditMatch) {
        final Map<String, dynamic> result = {}..addAll(creditMatch);

        // Real Jamuywasi structure: item = { consulta, credito:{...}, resumen_cuotas, historial_cuotas }
        final creditoInner = creditMatch['credito'] as Map<String, dynamic>? ?? {};
        final resumenCuotas = creditMatch['resumen_cuotas'] as Map<String, dynamic>? ?? {};

        // Normalize DNI: in the real structure it lives inside 'credito'
        result['dni'] = result['dni']
            ?? creditoInner['dni']?.toString()
            ?? creditMatch['consulta']?['dni']?.toString()
            ?? '';

        // Core credit fields
        result['id'] = result['id'] ?? creditoInner['id'] ?? 0;
        result['monto_total'] = result['monto_total'] ?? creditoInner['monto_total'] ?? 0.0;
        result['deuda_total'] = result['deuda_total'] ?? creditoInner['deuda_total'] ?? creditoInner['monto_total'] ?? 0.0;
        result['monto_pagado'] = result['monto_pagado'] ?? creditoInner['monto_pagado'] ?? 0.0;
        result['numero_contrato'] = result['numero_contrato'] ?? creditoInner['id']?.toString() ?? 'C-OFFLINE';
        result['estado'] = result['estado'] ?? creditoInner['estado'] ?? 'VIGENTE';
        result['convenio'] = result['convenio'] ?? creditoInner['convenio'] ?? 'OFFLINE';
        result['numero_cuotas'] = result['numero_cuotas'] ?? creditoInner['numero_cuotas'] ?? resumenCuotas['total_cuotas'] ?? 12;

        // Client name: 'cliente' is a full-name string in real structure
        result['cliente_nombre'] = result['cliente_nombre']
            ?? creditoInner['cliente']?.toString()
            ?? 'Cliente Offline';

        // resumen_cuotas: already at top-level in creditMatch, also expose flat
        if (resumenCuotas.isNotEmpty) {
          result['resumen_cuotas'] = resumenCuotas;
        }

        // historial_cuotas: at item top-level in real structure
        result['historial_cuotas'] = result['historial_cuotas']
            ?? creditMatch['historial_cuotas']         // real structure (top-level)
            ?? creditoInner['historial_cuotas']        // legacy fallback
            ?? creditMatch['data']?['historial_cuotas'] // older fallback
            ?? [];

        if (ugelMatch != null) result['ugel_data'] = ugelMatch;
        return result;
      }).toList();
    } catch (e) {
      debugPrint('Error en searchOfflineByDni: $e');
    }
    return [];
  }
}
