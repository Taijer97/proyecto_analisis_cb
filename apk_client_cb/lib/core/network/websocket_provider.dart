import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';
import 'websocket_service.dart';

/// Provider singleton del servicio WebSocket
final wsServiceProvider = Provider<WebSocketService>((ref) {
  final service = WebSocketService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Provider del estado de conexión WebSocket (reactivo)
final wsConnectionStateProvider =
    StreamProvider<WsConnectionState>((ref) {
  final ws = ref.watch(wsServiceProvider);
  // Emitir el estado actual inmediatamente, luego los cambios
  return ws.stateChanges;
});

/// Provider del stream de eventos WebSocket
final wsEventsProvider = StreamProvider<WsEvent>((ref) {
  final ws = ref.watch(wsServiceProvider);
  return ws.events;
});

/// Conecta el WebSocket con el DNI del usuario actual
void connectWebSocket(WidgetRef ref, String dni) {
  final ws = ref.read(wsServiceProvider);
  if (!ws.isConnected) {
    ws.connect(ApiClient.baseUrl, dni: dni);
  }
}

/// Desconecta el WebSocket
void disconnectWebSocket(WidgetRef ref) {
  final ws = ref.read(wsServiceProvider);
  ws.disconnect();
}
