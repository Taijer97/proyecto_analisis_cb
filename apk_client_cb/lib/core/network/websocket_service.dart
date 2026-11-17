import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import '../storage/secure_storage_service.dart';

/// Evento recibido por el WebSocket
class WsEvent {
  final String event;
  final dynamic data;
  final DateTime receivedAt;

  WsEvent({required this.event, this.data, DateTime? receivedAt})
      : receivedAt = receivedAt ?? DateTime.now();

  factory WsEvent.fromJson(Map<String, dynamic> json) {
    return WsEvent(
      event: json['event'] ?? 'unknown',
      data: json['data'],
    );
  }
}

/// Estado de la conexión WebSocket
enum WsConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

/// Servicio WebSocket singleton con reconexión automática y heartbeat.
class WebSocketService {
  WebSocketChannel? _channel;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  WsConnectionState _state = WsConnectionState.disconnected;
  int _reconnectAttempts = 0;
  String? _subscribedDni;
  String? _wsUrl;

  /// Stream de eventos entrantes
  final StreamController<WsEvent> _eventController =
      StreamController<WsEvent>.broadcast();

  /// Stream de cambios de estado de conexión
  final StreamController<WsConnectionState> _stateController =
      StreamController<WsConnectionState>.broadcast();

  Stream<WsEvent> get events => _eventController.stream;
  Stream<WsConnectionState> get stateChanges => _stateController.stream;
  WsConnectionState get state => _state;
  bool get isConnected => _state == WsConnectionState.connected;

  /// Conecta al WebSocket del backend.
  /// [baseUrl] debe ser la URL base HTTP (e.g. https://xxxx.ngrok-free.app/api/v1)
  /// Se convierte automáticamente a wss://
  Future<void> connect(String baseUrl, {String? dni}) async {
    _subscribedDni = dni;
    // El backend identifica al socio por el JWT, no por el DNI enviado en la URL.
    final token = await SecureStorageService().getToken();
    final tokenParam = (token != null && token.isNotEmpty)
        ? '&token=${Uri.encodeQueryComponent(token)}'
        : '';
    _reconnectAttempts = 0; // Resetear intentos al conectar intencionalmente

    // Convertir HTTP → WS
    String wsBase = baseUrl
        .replaceFirst('https://', 'wss://')
        .replaceFirst('http://', 'ws://');

    // Quitar /api/v1 del final si existe, luego agregar la ruta WS
    if (wsBase.endsWith('/api/v1')) {
      wsBase = wsBase.substring(0, wsBase.length - 7);
    }
    _wsUrl = '$wsBase/api/v1/ws?client_type=flutter_client&user_id=${dni ?? 'unknown'}$tokenParam';

    _doConnect();
  }

  void _doConnect() {
    if (_wsUrl == null) return;

    if (_reconnectAttempts >= 5) {
      debugPrint('WebSocket: Máximo número de reintentos (5) alcanzado. Pausando reconexión automática.');
      _updateState(WsConnectionState.disconnected);
      return;
    }

    _updateState(WsConnectionState.connecting);

    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl!));

      // Capturar errores de conexión en ready para evitar Unhandled Exception global
      _channel!.ready.then((_) {
        debugPrint('WebSocket: Conexión establecida exitosamente');
      }).catchError((dynamic error) {
        debugPrint('WebSocket: Error al establecer conexión: $error');
        // El fallo se gestionará también en _onError / _onDone del stream
      });

      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: false,
      );

      // Si llegamos aquí, la conexión está en proceso
      // El estado "connected" se confirma al recibir el primer "pong"
    } catch (e) {
      debugPrint('WebSocket: Error al conectar: $e');
      _scheduleReconnect();
    }
  }

  void _onMessage(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      final wsEvent = WsEvent.fromJson(json);

      // Confirmar conexión al recibir pong
      if (wsEvent.event == 'pong') {
        if (_state != WsConnectionState.connected) {
          _updateState(WsConnectionState.connected);
          _reconnectAttempts = 0;
          _startHeartbeat();

          // Suscribirse a push de créditos si hay DNI
          if (_subscribedDni != null) {
            _subscribeCredits(_subscribedDni!);
          }
        }
      }

      // Emitir a listeners
      if (!_eventController.isClosed) {
        _eventController.add(wsEvent);
      }
    } catch (e) {
      debugPrint('WebSocket: Error parsing message: $e');
    }
  }

  void _onError(dynamic error) {
    debugPrint('WebSocket: Error de stream: $error');
    _scheduleReconnect();
  }

  void _onDone() {
    debugPrint('WebSocket: Conexión cerrada');
    _stopHeartbeat();
    _scheduleReconnect();
  }

  /// Envía suscripción de créditos para recibir push
  void _subscribeCredits(String dni) {
    send({
      'event': 'subscribe_credits',
      'data': {'dni': dni},
    });
    debugPrint('WebSocket: Suscripción enviada para DNI $dni');
  }

  /// Heartbeat cada 30s para mantener la conexión viva
  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (isConnected) {
        send({'event': 'ping', 'data': null});
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Reconexión con backoff exponencial: 2s → 4s → 8s → 16s → 30s max
  void _scheduleReconnect() {
    _stopHeartbeat();
    _channel = null;

    if (_state == WsConnectionState.disconnected && _reconnectAttempts == 0) {
      // Fue desconexión intencional, no reconectar
      return;
    }

    _updateState(WsConnectionState.reconnecting);
    _reconnectAttempts++;

    final delay = min(2 * pow(2, _reconnectAttempts - 1).toInt(), 30);
    debugPrint('WebSocket: Reconectando en ${delay}s (intento #$_reconnectAttempts)');

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: delay), () {
      _doConnect();
    });
  }

  /// Envía un mensaje JSON al servidor
  void send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (e) {
      debugPrint('WebSocket: Error al enviar mensaje: $e');
    }
  }

  void _updateState(WsConnectionState newState) {
    _state = newState;
    if (!_stateController.isClosed) {
      _stateController.add(newState);
    }
  }

  /// Desconecta limpiamente
  void disconnect() {
    _reconnectAttempts = 0;
    _updateState(WsConnectionState.disconnected);
    _stopHeartbeat();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _channel?.sink.close();
    _channel = null;
  }

  /// Libera todos los recursos
  void dispose() {
    disconnect();
    _eventController.close();
    _stateController.close();
  }
}
