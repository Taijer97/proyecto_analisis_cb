import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketClient {
  WebSocketChannel? _channel;
  final String _defaultHttpUrl;
  bool _isConnected = false;
  Timer? _heartbeatTimer;
  bool _isExplicitlyDisconnected = false;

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

  WebSocketClient({String? defaultHttpUrl})
      : _defaultHttpUrl = defaultHttpUrl ?? 'https://browser-withdrawal-discussed-anime.trycloudflare.com/api/v1';

  Future<void> connect({Function(Map<String, dynamic>)? onMessageReceived}) async {
    if (_isConnected) return;
    _isExplicitlyDisconnected = false;

    final storage = const FlutterSecureStorage();
    final customUrl = await storage.read(key: 'custom_base_url');
    final userId = await storage.read(key: 'user_id') ?? 'unknown';

    // Fallback to defaultHttpUrl if customUrl is null/empty
    String baseUrl = _cleanUrl((customUrl != null && customUrl.isNotEmpty) ? customUrl : _defaultHttpUrl);
    
    // Replace http/https with ws/wss dynamically to support any backend host/IP
    String derived = baseUrl.replaceAll('https://', 'wss://').replaceAll('http://', 'ws://');
    final token = await storage.read(key: 'jwt_token');
    final tokenParam = (token != null && token.isNotEmpty)
        ? '&token=${Uri.encodeQueryComponent(token)}'
        : '';
    String activeUrl = '$derived/ws?client_type=flutter&user_id=$userId$tokenParam';

    try {
      // Connect using IOWebSocketChannel to pass headers needed to bypass ngrok landing pages
      _channel = IOWebSocketChannel.connect(
        Uri.parse(activeUrl),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'User-Agent': 'SystemCreditApp/1.0',
        },
      );
      _isConnected = true;
      debugPrint('Flutter WS: Conectando a $activeUrl');
      _startHeartbeat();

      _channel!.stream.listen(
        (message) {
          try {
            final payload = jsonDecode(message);
            if (onMessageReceived != null) {
              onMessageReceived(payload);
            }
          } catch (e) {
            debugPrint('Flutter WS: Error al parsear mensaje: $message');
          }
        },
        onDone: () {
          _isConnected = false;
          _stopHeartbeat();
          debugPrint('Flutter WS: Conexión cerrada por el servidor.');
          if (!_isExplicitlyDisconnected) {
            _reconnect(onMessageReceived);
          }
        },
        onError: (err) {
          _isConnected = false;
          _stopHeartbeat();
          debugPrint('Flutter WS: Error de red: $err');
          if (!_isExplicitlyDisconnected) {
            _reconnect(onMessageReceived);
          }
        },
      );
    } catch (e) {
      _isConnected = false;
      _stopHeartbeat();
      debugPrint('Flutter WS: Falló la conexión inicial: $e');
      if (!_isExplicitlyDisconnected) {
        _reconnect(onMessageReceived);
      }
    }
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (_channel != null && _isConnected) {
        send('ping', 'alive');
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _reconnect(Function(Map<String, dynamic>)? onMessageReceived) {
    Future.delayed(const Duration(seconds: 5), () {
      debugPrint('Flutter WS: Reintentando conectar...');
      connect(onMessageReceived: onMessageReceived);
    });
  }

  void send(String event, dynamic data) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(jsonEncode({'event': event, 'data': data}));
    } else {
      debugPrint('Flutter WS: Imposible enviar, socket desconectado.');
    }
  }

  void disconnect() {
    _isExplicitlyDisconnected = true;
    _stopHeartbeat();
    _channel?.sink.close();
    _isConnected = false;
  }
}
