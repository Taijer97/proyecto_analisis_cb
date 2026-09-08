import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/credit_cache_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/websocket_service.dart';
import '../../../../core/network/websocket_provider.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/credit_models.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final storageServiceProvider = Provider<SecureStorageService>((ref) => SecureStorageService());
final cacheServiceProvider = Provider<CreditCacheService>((ref) => CreditCacheService());

// ── DNI del usuario actual ──────────────────────────────────────────────────

class CurrentDniNotifier extends Notifier<String> {
  @override
  String build() => '47557002';

  void setDni(String newDni) => state = newDni;
}

final currentDniProvider = NotifierProvider<CurrentDniNotifier, String>(CurrentDniNotifier.new);

// ── Nombre del cliente ──────────────────────────────────────────────────────

class ClientNameNotifier extends Notifier<String> {
  @override
  String build() => 'ALEX ROBERT VASQUEZ SANCHEZ';

  void setName(String newName) => state = newName;
}

final clientNameProvider = NotifierProvider<ClientNameNotifier, String>(ClientNameNotifier.new);

// ── Crédito seleccionado ────────────────────────────────────────────────────

class SelectedCreditNotifier extends Notifier<CreditAccount?> {
  @override
  CreditAccount? build() => null;

  void select(CreditAccount? credit) => state = credit;
}

final selectedCreditProvider = NotifierProvider<SelectedCreditNotifier, CreditAccount?>(SelectedCreditNotifier.new);

// ── Indicador de origen de datos ────────────────────────────────────────────

enum DataSource { network, cache, cacheFresh, mock }

class DataSourceNotifier extends Notifier<DataSource> {
  @override
  DataSource build() => DataSource.network;

  void update(DataSource source) => state = source;
}

final dataSourceProvider = NotifierProvider<DataSourceNotifier, DataSource>(DataSourceNotifier.new);

// ── Provider principal de créditos: Cache-First + WS Invalidation ───────────

class ClientCreditsNotifier extends AsyncNotifier<List<CreditAccount>> {
  StreamSubscription<WsEvent>? _wsSub;

  @override
  Future<List<CreditAccount>> build() async {
    final dni = ref.watch(currentDniProvider);
    final cache = ref.read(cacheServiceProvider);
    final api = ref.read(apiClientProvider);

    // Escuchar eventos WebSocket para invalidación en tiempo real
    _listenWebSocket();

    // 1. Intentar leer caché
    final cached = await cache.loadCredits(dni);

    if (cached.hasData && !cached.isExpired) {
      // Caché fresca → mostrar inmediatamente sin request
      debugPrint('Cache HIT (fresh) para DNI $dni');
      ref.read(dataSourceProvider.notifier).update(DataSource.cacheFresh);
      return cached.data!;
    }

    // 2. Si hay caché pero expirada → mostrar caché, luego refrescar en background
    if (cached.hasData && cached.isExpired) {
      debugPrint('Cache HIT (stale) para DNI $dni — refrescando en background');
      ref.read(dataSourceProvider.notifier).update(DataSource.cache);
      // Refresh en background (no bloquea)
      _refreshInBackground(dni, api, cache);
      return cached.data!;
    }

    // 3. Sin caché → fetch de red
    return await _fetchFromNetwork(dni, api, cache);
  }

  void _listenWebSocket() {
    _wsSub?.cancel();
    final ws = ref.read(wsServiceProvider);
    _wsSub = ws.events.listen((event) {
      if (event.event == 'credit_update' || event.event == 'payment_confirmed') {
        debugPrint('WebSocket: Recibido ${event.event} → invalidando caché');
        invalidateAndRefresh();
      }
    });
    ref.onDispose(() => _wsSub?.cancel());
  }

  Future<List<CreditAccount>> _fetchFromNetwork(
      String dni, ApiClient api, CreditCacheService cache) async {
    try {
      final response = await api.get('/credits/$dni');
      if (response.statusCode == 200 && response.data is List) {
        final list = (response.data as List)
            .map((json) => CreditAccount.fromJson(json))
            .toList();
        if (list.isNotEmpty) {
          // Guardar en caché
          await cache.saveCredits(dni, list);
          ref.read(dataSourceProvider.notifier).update(DataSource.network);
          debugPrint('Network fetch OK para DNI $dni — ${list.length} créditos');
          return list;
        }
      }
    } catch (e) {
      debugPrint('Network fetch FAILED para DNI $dni: $e');
      // Si falla el network, retornar caché vieja si existe
      final staleCache = await cache.loadCredits(dni);
      if (staleCache.hasData) {
        ref.read(dataSourceProvider.notifier).update(DataSource.cache);
        return staleCache.data!;
      }
    }

    // Fallback mock
    ref.read(dataSourceProvider.notifier).update(DataSource.mock);
    return [CreditAccount.generateMock(dniInput: dni)];
  }

  Future<void> _refreshInBackground(
      String dni, ApiClient api, CreditCacheService cache) async {
    try {
      final response = await api.get('/credits/$dni');
      if (response.statusCode == 200 && response.data is List) {
        final list = (response.data as List)
            .map((json) => CreditAccount.fromJson(json))
            .toList();
        if (list.isNotEmpty) {
          await cache.saveCredits(dni, list);
          // Actualizar el state silenciosamente
          state = AsyncData(list);
          ref.read(dataSourceProvider.notifier).update(DataSource.network);
          debugPrint('Background refresh OK para DNI $dni');
        }
      }
    } catch (e) {
      debugPrint('Background refresh FAILED para DNI $dni: $e');
      // No cambiamos el state, seguimos con la caché
    }
  }

  /// Invalida la caché y fuerza re-fetch desde la red
  Future<void> invalidateAndRefresh() async {
    final dni = ref.read(currentDniProvider);
    final cache = ref.read(cacheServiceProvider);
    final api = ref.read(apiClientProvider);

    await cache.invalidateCredits(dni);
    state = const AsyncLoading();

    final credits = await _fetchFromNetwork(dni, api, cache);
    state = AsyncData(credits);
  }
}

final clientCreditsProvider =
    AsyncNotifierProvider<ClientCreditsNotifier, List<CreditAccount>>(
        ClientCreditsNotifier.new);
