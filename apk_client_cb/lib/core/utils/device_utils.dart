import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class DeviceUtils {
  static const _storage = FlutterSecureStorage();

  /// Resolves device model and a truly unique, persistent hardware UUID per installation
  static Future<Map<String, String>> getDeviceHardwareDetails() async {
    try {
      // Read or generate a persistent unique device ID per installation
      String? persistentId = await _storage.read(key: 'app_device_uuid');
      if (persistentId == null || persistentId.isEmpty) {
        persistentId = const Uuid().v4();
        await _storage.write(key: 'app_device_uuid', value: persistentId);
      }

      final deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        final model = '${android.brand.toUpperCase()} ${android.model} (Android ${android.version.release})';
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
}
