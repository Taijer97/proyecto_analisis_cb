import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  static const String keyUserDni = 'client_user_dni';
  static const String keyUserPin = 'client_user_pin';
  static const String keyAuthToken = 'client_auth_token';
  static const String keyClientName = 'client_user_name';
  static const String keyBiometricEnabled = 'client_biometric_enabled';

  Future<void> saveSession({
    required String dni,
    required String clientName,
    String? token,
    String? pin,
  }) async {
    await _storage.write(key: keyUserDni, value: dni);
    await _storage.write(key: keyClientName, value: clientName);
    if (token != null) await _storage.write(key: keyAuthToken, value: token);
    if (pin != null) await _storage.write(key: keyUserPin, value: pin);
  }

  Future<String?> getDni() async => await _storage.read(key: keyUserDni);
  Future<String?> getClientName() async => await _storage.read(key: keyClientName);
  Future<String?> getToken() async => await _storage.read(key: keyAuthToken);
  Future<String?> getPin() async => await _storage.read(key: keyUserPin);

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: keyBiometricEnabled, value: enabled ? 'true' : 'false');
  }

  Future<bool> isBiometricEnabled() async {
    final val = await _storage.read(key: keyBiometricEnabled);
    return val == 'true';
  }

  Future<void> clearSession() async {
    await _storage.delete(key: keyUserDni);
    await _storage.delete(key: keyAuthToken);
    await _storage.delete(key: keyUserPin);
    await _storage.delete(key: keyClientName);
  }
}
