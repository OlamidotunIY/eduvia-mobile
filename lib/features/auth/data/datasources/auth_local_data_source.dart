import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource(this._storage);

  final SecureStorageService _storage;

  Future<void> saveSession(AuthSession session) => _storage.writeSession(
    sessionId: session.sessionId,
    accessToken: session.accessToken,
    refreshToken: session.refreshToken,
    accessTokenExpiresAt: session.accessTokenExpiresAt,
    refreshTokenExpiresAt: session.refreshTokenExpiresAt,
  );

  Future<AuthSessionModel?> readSession() async {
    final sessionId = await _storage.readSessionId();
    final refreshToken = await _storage.readRefreshToken();
    if (sessionId == null ||
        sessionId.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      return null;
    }

    return AuthSessionModel(
      sessionId: sessionId,
      accessToken: '',
      accessTokenExpiresAt: DateTime.fromMillisecondsSinceEpoch(0),
      refreshToken: refreshToken,
      refreshTokenExpiresAt: DateTime.now(),
    );
  }

  Future<void> clear() => _storage.clearSession();
}
