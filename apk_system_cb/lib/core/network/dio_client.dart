import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DioClient {
  final Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String defaultUrl = 'https://browser-withdrawal-discussed-anime.trycloudflare.com/api/v1';

  static String _cleanUrl(String url) {
    var cleaned = url.trim();
    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    if (!cleaned.endsWith('/api/v1')) {
      cleaned = '$cleaned/api/v1';
    }
    return cleaned;
  }

  DioClient({String? baseUrl}) : dio = Dio() {
    dio.options.baseUrl = _cleanUrl(baseUrl ?? defaultUrl);
    dio.options.connectTimeout = const Duration(seconds: 60);
    dio.options.receiveTimeout = const Duration(seconds: 60);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final customUrl = await _storage.read(key: 'custom_base_url');
          if (customUrl != null && customUrl.isNotEmpty) {
            options.baseUrl = _cleanUrl(customUrl);
          }
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept'] = 'application/json';
          options.headers['ngrok-skip-browser-warning'] = 'true';
          options.headers['User-Agent'] = 'SystemCreditApp/1.0';
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            // JWT token expired or invalid, clear local credentials
            await _storage.delete(key: 'jwt_token');
            await _storage.delete(key: 'user_role');
            await _storage.delete(key: 'username');
          }
          return handler.next(e);
        },
      ),
    );
  }
}
