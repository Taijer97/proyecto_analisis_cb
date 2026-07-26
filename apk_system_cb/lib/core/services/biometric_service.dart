import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _savedUsernameKey = 'biometric_saved_username';
  static const String _savedPasswordKey = 'biometric_saved_password';

  // Check if device hardware supports biometrics
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool isSupported = await _auth.isDeviceSupported();
      if (canAuthenticateWithBiometrics || isSupported) return true;

      final List<BiometricType> availableBiometrics = await _auth.getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      debugPrint('Error verificando hardware biométrico: $e');
      return true;
    }
  }

  // Check if biometric login preference is enabled by the user
  Future<bool> isBiometricEnabled() async {
    final val = await _storage.read(key: _biometricEnabledKey);
    return val == 'true';
  }

  // Toggle biometric login preference and optionally store user credentials securely
  Future<void> setBiometricEnabled(bool enabled, {String? username, String? password}) async {
    await _storage.write(key: _biometricEnabledKey, value: enabled ? 'true' : 'false');
    if (enabled && username != null && password != null) {
      await _storage.write(key: _savedUsernameKey, value: username);
      await _storage.write(key: _savedPasswordKey, value: password);
    } else if (!enabled) {
      await _storage.delete(key: _savedPasswordKey);
    }
  }

  // Get stored credentials for biometric login
  Future<Map<String, String>?> getSavedCredentials() async {
    final username = await _storage.read(key: _savedUsernameKey);
    final password = await _storage.read(key: _savedPasswordKey);

    if (username != null && password != null && username.isNotEmpty && password.isNotEmpty) {
      return {'username': username, 'password': password};
    }
    return null;
  }

  // Authenticate user with native fingerprint / Face ID prompt
  Future<bool> authenticate({String reason = 'Escanea tu huella dactilar para ingresar'}) async {
    try {
      final bool isAvailable = await isBiometricAvailable();
      if (!isAvailable) return false;

      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
          useErrorDialogs: true,
        ),
      );
    } on PlatformException catch (e) {
      debugPrint('Excepción al autenticar biométricamente: ${e.code} - ${e.message}');
      if (e.code == auth_error.notAvailable || e.code == auth_error.notEnrolled) {
        debugPrint('Biometría no disponible o no configurada en el dispositivo.');
      }
      return false;
    } catch (e) {
      debugPrint('Error inesperado durante autenticación biométrica: $e');
      return false;
    }
  }

  // Get list of available biometric hardware types
  Future<List<BiometricType>> getAvailableBiometricTypes() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('Error obteniendo tipos biométricos: $e');
      return [];
    }
  }

  // Get dynamic display info based on available biometric hardware
  Future<BiometricDisplayInfo> getDisplayInfo() async {
    try {
      final types = await getAvailableBiometricTypes();
      if (types.contains(BiometricType.fingerprint)) {
        return BiometricDisplayInfo(
          label: 'Huella Dactilar',
          icon: Icons.fingerprint_rounded,
          type: 'fingerprint',
        );
      } else if (types.contains(BiometricType.face)) {
        return BiometricDisplayInfo(
          label: 'Reconocimiento Facial',
          icon: Icons.face_retouching_natural_rounded,
          type: 'face',
        );
      } else if (types.contains(BiometricType.iris)) {
        return BiometricDisplayInfo(
          label: 'Reconocimiento de Iris',
          icon: Icons.remove_red_eye_rounded,
          type: 'iris',
        );
      }
      
      final available = await isBiometricAvailable();
      if (available) {
        return BiometricDisplayInfo(
          label: 'Autenticación Biométrica',
          icon: Icons.fingerprint_rounded,
          type: 'generic',
        );
      }
    } catch (e) {
      debugPrint('Error obteniendo información de visualización biométrica: $e');
    }
    
    return BiometricDisplayInfo(
      label: 'Sin Biometría',
      icon: Icons.block_rounded,
      type: 'none',
    );
  }
}

class BiometricDisplayInfo {
  final String label;
  final IconData icon;
  final String type;

  BiometricDisplayInfo({
    required this.label,
    required this.icon,
    required this.type,
  });
}
