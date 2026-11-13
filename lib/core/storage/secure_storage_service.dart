import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _sessionIdKey = 'auth.session_id';
  static const _accessTokenKey = 'auth.access_token';
  static const _refreshTokenKey = 'auth.refresh_token';
  static const _accessTokenExpiryKey = 'auth.access_token_expiry';
  static const _refreshTokenExpiryKey = 'auth.refresh_token_expiry';
  static const _deviceFingerprintKey = 'device.fingerprint';

  final FlutterSecureStorage _storage;

  const SecureStorageService(this._storage);

  Future<String?> readSessionId() => _storage.read(key: _sessionIdKey);

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<String?> readDeviceFingerprint() =>
      _storage.read(key: _deviceFingerprintKey);

  Future<void> writeSession({
    required String sessionId,
    required String accessToken,
    required String refreshToken,
    required DateTime accessTokenExpiresAt,
    required DateTime refreshTokenExpiresAt,
  }) async {
    await _storage.write(key: _sessionIdKey, value: sessionId);
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(
      key: _accessTokenExpiryKey,
      value: accessTokenExpiresAt.toIso8601String(),
    );
    await _storage.write(
      key: _refreshTokenExpiryKey,
      value: refreshTokenExpiresAt.toIso8601String(),
    );
  }

  Future<void> writeDeviceFingerprint(String fingerprint) =>
      _storage.write(key: _deviceFingerprintKey, value: fingerprint);

  Future<void> clearSession() async {
    await _storage.delete(key: _sessionIdKey);
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _accessTokenExpiryKey);
    await _storage.delete(key: _refreshTokenExpiryKey);
  }
}
