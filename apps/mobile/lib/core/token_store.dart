import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

const _kAccessTokenKey = 'rv_access_token';
const _kRefreshTokenKey = 'rv_refresh_token';
const _kDeviceIdKey = 'rv_device_id';
const _kActiveBusinessIdKey = 'rv_active_business_id';
const _kIntroSeenKey = 'rv_intro_seen';

/// Minimal key-value interface so tests can inject an in-memory store without platform channels.
abstract interface class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Secure storage for JWT tokens, persistent device_id UUID, active business, and intro-seen flag.
/// Never logs tokens or PII.
class TokenStore {
  TokenStore([SecureKeyValueStore? store]) : _store = store ?? FlutterSecureKeyValueStore();

  final SecureKeyValueStore _store;

  Future<String?> readAccessToken() => _store.read(_kAccessTokenKey);
  Future<String?> readRefreshToken() => _store.read(_kRefreshTokenKey);
  Future<String?> readActiveBusinessId() => _store.read(_kActiveBusinessIdKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _store.write(_kAccessTokenKey, accessToken);
    await _store.write(_kRefreshTokenKey, refreshToken);
  }

  Future<void> saveActiveBusinessId(String businessId) async {
    await _store.write(_kActiveBusinessIdKey, businessId);
  }

  Future<void> clearTokens() async {
    await _store.delete(_kAccessTokenKey);
    await _store.delete(_kRefreshTokenKey);
    await _store.delete(_kActiveBusinessIdKey);
  }

  /// Creates a persistent UUIDv4 device_id on first run and reuses it across logins.
  Future<String> getOrCreateDeviceId() async {
    final existing = await _store.read(_kDeviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = const Uuid().v4();
    await _store.write(_kDeviceIdKey, generated);
    return generated;
  }

  Future<bool> hasSeenIntro() async {
    final raw = await _store.read(_kIntroSeenKey);
    return raw == '1';
  }

  Future<void> markIntroSeen() => _store.write(_kIntroSeenKey, '1');
}
