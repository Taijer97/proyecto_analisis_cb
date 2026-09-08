import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../database/local_database.dart';
import '../network/dio_client.dart';
import '../services/biometric_service.dart';
import '../services/notification_service.dart';
import '../services/websocket_client.dart';
import '../../features/sync/data/sync_engine.dart';
import 'package:flutter/material.dart';

// 1. Storage Provider
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

// Biometric Service Provider
final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

// Notification Service Provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

// Helper to resolve device model & a truly unique device ID per installation
Future<Map<String, String>> _getDeviceHardwareDetails() async {
  final deviceInfo = DeviceInfoPlugin();
  final storage = const FlutterSecureStorage();

  try {
    // Read or generate a persistent unique device ID per installation
    String? persistentId = await storage.read(key: 'app_device_uuid');
    if (persistentId == null || persistentId.isEmpty) {
      persistentId = const Uuid().v4();
      await storage.write(key: 'app_device_uuid', value: persistentId);
    }

    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      final model = '${android.brand.toUpperCase()} ${android.model} (Android ${android.version.release})';
      // Use the persistent UUID, NOT android.id (which is Build.ID and NOT unique per device)
      return {'model': model, 'unique_id': persistentId};
    } else if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      final model = '${ios.name} ${ios.model} (iOS ${ios.systemVersion})';
      return {'model': model, 'unique_id': ios.identifierForVendor ?? persistentId};
    } else if (Platform.isWindows) {
      final win = await deviceInfo.windowsInfo;
      return {'model': 'Windows PC (${win.computerName})', 'unique_id': win.deviceId};
    } else {
      return {'model': '${Platform.operatingSystem} Device', 'unique_id': persistentId};
    }
  } catch (_) {
    return {'model': '${Platform.operatingSystem} Device', 'unique_id': 'UNKNOWN_DEVICE_ID'};
  }
}

// 2. Local Database Provider (SQLite via Drift)
final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final db = LocalDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// 3. Dio Client Provider
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

// 4. Sync Engine Provider
final syncEngineProvider = Provider<SyncEngine>((ref) {
  final db = ref.watch(localDatabaseProvider);
  final dio = ref.watch(dioClientProvider);
  return SyncEngine(db, dio);
});

// 5. WebSocket Client Provider
final webSocketClientProvider = Provider<WebSocketClient>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  final ws = WebSocketClient(defaultHttpUrl: dioClient.dio.options.baseUrl);
  ref.onDispose(() => ws.disconnect());
  return ws;
});

// Helper to hash password for offline storage
String _hashPassword(String password) {
  final bytes = utf8.encode(password);
  return sha256.convert(bytes).toString();
}

// 6. Authentication State and Controller
class AuthState {
  final bool isAuthenticated;
  final String? username;
  final String? role;
  final String? error;
  final bool isLoading;
  final bool isOffline;

  AuthState({
    this.isAuthenticated = false,
    this.username,
    this.role,
    this.error,
    this.isLoading = false,
    this.isOffline = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? username,
    String? role,
    String? error,
    bool? isLoading,
    bool? isOffline,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      username: username ?? this.username,
      role: role ?? this.role,
      error: error, // Can set to null
      isLoading: isLoading ?? this.isLoading,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _checkStoredSession();
    return AuthState();
  }

  Future<void> _checkStoredSession() async {
    final storage = ref.read(secureStorageProvider);
    final token = await storage.read(key: 'jwt_token');
    final username = await storage.read(key: 'username');
    final role = await storage.read(key: 'user_role');

    if (token != null && username != null && role != null) {
      state = AuthState(isAuthenticated: true, username: username, role: role);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final dioClient = ref.read(dioClientProvider);
    final storage = ref.read(secureStorageProvider);

    try {
      final deviceDetails = await _getDeviceHardwareDetails();

      final response = await dioClient.dio.post('/auth/login', data: {
        'username': username,
        'password': password,
        'dispositivo': deviceDetails['model'],
        'dispositivo_id': deviceDetails['unique_id'],
      });

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['access_token'];
        final role = data['role'];
        final sede = data['sede'] ?? data['region'] ?? 'Sede Pucallpa (Central)';

        // Write to secure storage
        await storage.write(key: 'jwt_token', value: token);
        await storage.write(key: 'username', value: data['username'] ?? username);
        await storage.write(key: 'offline_username', value: data['username'] ?? username);
        await storage.write(key: 'user_role', value: role);
        await storage.write(key: 'offline_user_role', value: role);
        await storage.write(key: 'user_sede', value: sede);
        if (data['user_id'] != null) {
          await storage.write(key: 'user_id', value: data['user_id'].toString());
        }

        // Save password hash for offline login fallback
        await storage.write(key: 'offline_password_hash', value: _hashPassword(password));

        // Save authorized device ID for offline device validation
        final deviceDetails = await _getDeviceHardwareDetails();
        await storage.write(key: 'authorized_device_id', value: deviceDetails['unique_id'] ?? '');

        state = AuthState(
          isAuthenticated: true,
          username: data['username'] ?? username,
          role: role,
        );
        return true;
      } else {
        state = state.copyWith(error: 'Credenciales inválidas');
        return false;
      }
    } catch (e) {
      // Check if it's a connection error (offline scenario)
      if (e is DioException && _isConnectionError(e)) {
        // Try offline login fallback
        return await _tryOfflineLogin(username, password);
      }

      if (e is DioException && e.response != null) {
        String detail = 'Error de autenticación.';
        if (e.response?.statusCode == 403) {
          detail = 'El usuario ya está registrado en otro dispositivo. Si desea cambiar de dispositivo, comuníquese con el área de administración.';
        } else {
          try {
            final responseData = e.response?.data;
            if (responseData is Map) {
              detail = responseData['detail']?.toString() ?? detail;
            } else if (responseData is String) {
              detail = responseData;
            }
          } catch (_) {}
        }
        state = state.copyWith(error: detail);
      } else {
        state = state.copyWith(error: 'Error de conexión: No se pudo conectar con el servidor.');
      }
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  bool _isConnectionError(DioException e) {
    if (e.response == null) return true;
    final errStr = e.error?.toString().toLowerCase() ?? '';
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        (e.error is SocketException) ||
        errStr.contains('socketexception') ||
        errStr.contains('clientexception') ||
        errStr.contains('failed host lookup') ||
        errStr.contains('connection refused');
  }

  Future<bool> _tryOfflineLogin(String username, String password) async {
    final storage = ref.read(secureStorageProvider);

    // Read stored credentials
    final storedUsername = await storage.read(key: 'offline_username');
    final storedPasswordHash = await storage.read(key: 'offline_password_hash');
    final storedRole = await storage.read(key: 'offline_user_role');
    final storedDeviceId = await storage.read(key: 'authorized_device_id');

    if (storedUsername == null || storedPasswordHash == null) {
      state = state.copyWith(
        error: 'Sin conexión. Debes iniciar sesión con internet al menos una vez.',
      );
      return false;
    }

    // Validate device ID matches the authorized device
    if (storedDeviceId != null && storedDeviceId.isNotEmpty) {
      final currentDevice = await _getDeviceHardwareDetails();
      final currentDeviceId = currentDevice['unique_id'] ?? '';
      if (currentDeviceId != storedDeviceId) {
        state = state.copyWith(
          error: 'Acceso denegado: Este dispositivo no está autorizado. Contacta al administrador.',
        );
        return false;
      }
    }

    // Validate credentials locally
    final inputHash = _hashPassword(password);
    if (storedUsername == username && storedPasswordHash == inputHash) {
      state = AuthState(
        isAuthenticated: true,
        username: storedUsername,
        role: storedRole ?? 'analista',
        isOffline: true,
      );
      return true;
    } else {
      state = state.copyWith(error: 'Credenciales incorrectas (modo sin conexión).');
      return false;
    }
  }

  Future<void> logout() async {
    final storage = ref.read(secureStorageProvider);
    await storage.delete(key: 'jwt_token');
    await storage.delete(key: 'username');
    await storage.delete(key: 'user_role');
    state = AuthState(isAuthenticated: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

// 7. Theme Mode Provider
class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadTheme();
    // Default to dark while loading
    return ThemeMode.dark;
  }

  Future<void> _loadTheme() async {
    final storage = ref.read(secureStorageProvider);
    final themeStr = await storage.read(key: 'app_theme_mode');
    if (themeStr != null) {
      state = themeStr == 'light' ? ThemeMode.light : ThemeMode.dark;
    } else {
      state = ThemeMode.dark; // default
    }
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    final storage = ref.read(secureStorageProvider);
    await storage.write(key: 'app_theme_mode', value: newMode == ThemeMode.light ? 'light' : 'dark');
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);
