import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:drift/drift.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/database/local_database.dart';
import '../../../core/network/dio_client.dart';

class SyncEngine {
  final LocalDatabase _db;
  final DioClient _dioClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _isSyncing = false;

  SyncEngine(this._db, this._dioClient) {
    // 1. Listen to connectivity status changes
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.isNotEmpty && results.first != ConnectivityResult.none) {
        debugPrint('SyncEngine: Conexión a Internet detectada. Iniciando Sync...');
        triggerSync();
      }
    });

    // 2. Periodic timer to record GPS and sync every 30 seconds
    Timer.periodic(const Duration(seconds: 30), (timer) {
      debugPrint('SyncEngine: Sincronización periódica automática (GPS y Cola local)...');
      triggerSync();
    });
  }

  Future<void> recordGpsPosition() async {
    try {
      final userIdStr = await _storage.read(key: 'user_id');
      if (userIdStr == null) return;
      final userId = int.tryParse(userIdStr);
      if (userId == null) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        debugPrint('SyncEngine: Permisos de ubicación denegados ($permission).');
        return;
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      Position? position;
      if (serviceEnabled) {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 4),
          ),
        );
      } else {
        position = await Geolocator.getLastKnownPosition();
      }

      if (position != null) {
        final gpsJson = jsonEncode({
          'asesor_id': userId,
          'latitud': position.latitude,
          'longitud': position.longitude,
          'bateria': 85,
        });

        await _db.into(_db.syncQueues).insert(
          SyncQueuesCompanion.insert(
            tabla: 'gps',
            accion: 'INSERT',
            jsonData: gpsJson,
            estado: const Value('Pendiente'),
          ),
        );
        debugPrint('SyncEngine: Registro GPS guardado en la cola local para sincronización.');
      }
    } catch (e) {
      debugPrint('SyncEngine error al registrar GPS: $e');
    }
  }

  Future<void> triggerSync() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      debugPrint('SyncEngine: Iniciando ciclo de sincronización...');

      // Step 0: Record current GPS position into local sync queue
      await recordGpsPosition();
      
      // Step A: Upload local offline queue changes to backend
      await _uploadLocalQueue();

      // Step B: Download incremental delta changes from backend
      await _downloadDelta();

      debugPrint('SyncEngine: Ciclo de sincronización completado.');
    } catch (e) {
      debugPrint('SyncEngine Error: Falló el ciclo de sincronización: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _uploadLocalQueue() async {
    final pendingItems = await _db.getPendingSyncQueue();
    if (pendingItems.isEmpty) {
      debugPrint('SyncEngine: No hay cambios locales pendientes en la cola.');
      return;
    }

    debugPrint('SyncEngine: Subiendo ${pendingItems.length} registros pendientes al servidor...');
    
    final deviceModel = await _storage.read(key: 'device_model') ?? 'Tablet 001';
    
    // Map items to the format expected by SyncUploadRequest schema in FastAPI
    final elementosPayload = pendingItems.map((item) => {
      'tabla': item.tabla,
      'accion': item.accion,
      'json_data': item.jsonData,
      'fecha_registro': item.fechaRegistro.toIso8601String()
    }).toList();

    try {
      final response = await _dioClient.dio.post('/sync/upload', data: {
        'dispositivo': deviceModel,
        'elementos': elementosPayload
      });

      if (response.statusCode == 200 && response.data['status'] == 'ok') {
        debugPrint('SyncEngine: ${pendingItems.length} registros subidos exitosamente.');
        
        // Mark all processed items as 'Enviado' in Drift SQLite
        for (var item in pendingItems) {
          await _db.update(_db.syncQueues).write(
            SyncQueuesCompanion(
              estado: const Value('Enviado'),
              intentos: Value(item.intentos + 1)
            )
          );
        }
      }
    } catch (e) {
      debugPrint('SyncEngine: Falló la subida de la cola. Guardando reintentos. Error: $e');
      for (var item in pendingItems) {
        await _db.update(_db.syncQueues).write(
          SyncQueuesCompanion(
            estado: const Value('Error'),
            intentos: Value(item.intentos + 1),
            errorMensaje: Value(e.toString())
          )
        );
      }
    }
  }

  Future<void> _downloadDelta() async {
    final lastSync = await _storage.read(key: 'last_sync_timestamp') ?? '1970-01-01T00:00:00';
    debugPrint('SyncEngine: Solicitando cambios del servidor desde: $lastSync');

    try {
      final response = await _dioClient.dio.get(
        '/sync/delta', 
        queryParameters: {'since': lastSync}
      );

      if (response.statusCode == 200) {
        final data = response.data;
        
        final clients = data['clientes'] as List;
        final credits = data['creditos'] as List;
        final payments = data['pagos'] as List;
        final sedes = data['sedes'] != null ? (data['sedes'] as List) : [];

        debugPrint('SyncEngine: Descargadas ${sedes.length} sedes, ${clients.length} clientes, ${credits.length} créditos y ${payments.length} pagos.');

        // Batch write to SQLite using Drift
        await _db.transaction(() async {
          // Write Sedes
          for (var s in sedes) {
            await _db.into(_db.sedes).insertOnConflictUpdate(
              SedesCompanion(
                id: Value(s['id']),
                nombre: Value(s['nombre']),
                etiqueta: Value(s['etiqueta']),
                createdAt: Value(s['created_at'] != null ? DateTime.parse(s['created_at']) : DateTime.now()),
              )
            );
          }

          // Write Clientes
          for (var c in clients) {
            await _db.into(_db.clientes).insertOnConflictUpdate(
              ClientesCompanion(
                id: Value(c['id']),
                Dni: Value(c['dni']),
                nombres: Value(c['nombres']),
                apellidos: Value(c['apellidos']),
                email: Value(c['email']),
                version: Value(c['version']),
                updatedAt: Value(DateTime.parse(c['updated_at'])),
              )
            );
          }

          // Write Creditos
          for (var cr in credits) {
            await _db.into(_db.creditos).insertOnConflictUpdate(
              CreditosCompanion(
                id: Value(cr['id']),
                clienteId: Value(cr['cliente_id']),
                productoId: Value(1), // Default product id
                numeroContrato: Value(cr['numero_contrato']),
                montoPrestado: Value(cr['monto_prestado']),
                saldoPendiente: Value(cr['saldo_pendiente']),
                estado: Value(cr['estado']),
                tasaInteres: Value(18.5),
                cuotasTotales: Value(12),
                cuotasPagadas: Value(0),
                version: Value(cr['version']),
                updatedAt: Value(DateTime.parse(cr['updated_at'])),
              )
            );
          }

          // Write Pagos (already processed backend payments to sync records)
          for (var p in payments) {
            await _db.into(_db.pagos).insertOnConflictUpdate(
              PagosCompanion(
                id: Value(p['id']),
                creditoId: Value(p['credito_id']),
                asesorId: Value(p['asesor_id']),
                monto: Value(p['monto']),
                fechaPago: Value(DateTime.parse(p['fecha_pago'])),
              )
            );
          }
        });

        // Save current timestamp as last sync point in ISO format
        final nowString = DateTime.now().toIso8601String();
        await _storage.write(key: 'last_sync_timestamp', value: nowString);
        debugPrint('SyncEngine: Cambios locales de base de datos actualizados. Nuevo hito: $nowString');
      }
    } catch (e) {
      debugPrint('SyncEngine: Error descargando delta del servidor: $e');
    }
  }

  // Helper method to add offline logs to queue directly
  Future<void> queueOfflineAction(String table, String action, Map<String, dynamic> data) async {
    await _db.into(_db.syncQueues).insert(
      SyncQueuesCompanion.insert(
        tabla: table,
        accion: action,
        jsonData: jsonEncode(data)
      )
    );
    debugPrint('SyncEngine: Registro offline guardado en la cola local ($table/$action).');
    
    // Attempt sync if connected
    triggerSync();
  }
}
