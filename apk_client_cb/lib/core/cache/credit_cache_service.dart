import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/credits/domain/credit_models.dart';

/// Resultado de caché con metadata de expiración
class CachedResult<T> {
  final T? data;
  final bool isExpired;
  final bool exists;
  final DateTime? cachedAt;

  CachedResult({this.data, this.isExpired = true, this.exists = false, this.cachedAt});

  /// Datos disponibles (aunque estén expirados)
  bool get hasData => data != null && exists;
}

/// Servicio de caché local para créditos y contratos.
/// Usa SharedPreferences con JSON serializado + timestamp de expiración.
class CreditCacheService {
  static const String _creditsPrefix = 'cache_credits_';
  static const String _contractPrefix = 'cache_contract_';
  static const String _timestampSuffix = '_ts';

  /// TTL para créditos: 5 minutos
  static const Duration creditsTtl = Duration(minutes: 5);

  /// TTL para detalle de contrato: 1 hora
  static const Duration contractTtl = Duration(hours: 1);

  // ─── Créditos ──────────────────────────────────────────────

  /// Guarda la lista de créditos en caché local.
  Future<void> saveCredits(String dni, List<CreditAccount> credits) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = credits.map((c) => c.toJson()).toList();
    await prefs.setString('$_creditsPrefix$dni', jsonEncode(jsonList));
    await prefs.setInt(
        '$_creditsPrefix$dni$_timestampSuffix',
        DateTime.now().millisecondsSinceEpoch);
  }

  /// Lee créditos de la caché local.
  /// Retorna [CachedResult] con flag de expiración.
  Future<CachedResult<List<CreditAccount>>> loadCredits(String dni) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_creditsPrefix$dni');
    if (raw == null) {
      return CachedResult(isExpired: true, exists: false);
    }

    final ts = prefs.getInt('$_creditsPrefix$dni$_timestampSuffix') ?? 0;
    final cachedAt = DateTime.fromMillisecondsSinceEpoch(ts);
    final age = DateTime.now().difference(cachedAt);

    try {
      final jsonList = jsonDecode(raw) as List;
      final credits = jsonList
          .map((json) => CreditAccount.fromJson(json as Map<String, dynamic>))
          .toList();
      return CachedResult(
        data: credits,
        isExpired: age > creditsTtl,
        exists: true,
        cachedAt: cachedAt,
      );
    } catch (_) {
      // JSON corrupto — limpiar
      await invalidateCredits(dni);
      return CachedResult(isExpired: true, exists: false);
    }
  }

  /// Invalida la caché de créditos de un DNI específico.
  Future<void> invalidateCredits(String dni) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_creditsPrefix$dni');
    await prefs.remove('$_creditsPrefix$dni$_timestampSuffix');
  }

  // ─── Detalle de Contrato ──────────────────────────────────

  /// Guarda un detalle de contrato en caché.
  Future<void> saveContractDetail(
      String dni, String idCredito, Map<String, dynamic> detail) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_contractPrefix${dni}_$idCredito';
    await prefs.setString(key, jsonEncode(detail));
    await prefs.setInt(
        '$key$_timestampSuffix', DateTime.now().millisecondsSinceEpoch);
  }

  /// Lee un detalle de contrato de la caché.
  Future<CachedResult<Map<String, dynamic>>> loadContractDetail(
      String dni, String idCredito) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_contractPrefix${dni}_$idCredito';
    final raw = prefs.getString(key);
    if (raw == null) {
      return CachedResult(isExpired: true, exists: false);
    }

    final ts = prefs.getInt('$key$_timestampSuffix') ?? 0;
    final cachedAt = DateTime.fromMillisecondsSinceEpoch(ts);
    final age = DateTime.now().difference(cachedAt);

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return CachedResult(
        data: data,
        isExpired: age > contractTtl,
        exists: true,
        cachedAt: cachedAt,
      );
    } catch (_) {
      await prefs.remove(key);
      await prefs.remove('$key$_timestampSuffix');
      return CachedResult(isExpired: true, exists: false);
    }
  }

  // ─── Utilidades ────────────────────────────────────────────

  /// Limpia toda la caché del usuario.
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where(
        (k) => k.startsWith(_creditsPrefix) || k.startsWith(_contractPrefix));
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
