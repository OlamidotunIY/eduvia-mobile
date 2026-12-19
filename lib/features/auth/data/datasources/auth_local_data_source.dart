import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/pending_registration.dart';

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

  Future<void> savePendingRegistration(PendingRegistration pending) =>
      _storage.writePendingRegistration(
        registrationRequestId: pending.registrationRequestId,
        registrationContinuation: pending.registrationContinuation,
        provider: pending.provider,
        email: pending.email,
      );

  Future<PendingRegistration?> readPendingRegistration() async {
    final requestId = await _storage.readPendingRegistrationId();
    final continuation = await _storage.readPendingRegistrationContinuation();
    final provider = await _storage.readPendingRegistrationProvider();
    if (requestId == null ||
        requestId.isEmpty ||
        continuation == null ||
        continuation.isEmpty ||
        provider == null ||
        provider.isEmpty) {
      return null;
    }
    final email = await _storage.readPendingRegistrationEmail();
    return PendingRegistration(
      registrationRequestId: requestId,
      registrationContinuation: continuation,
      provider: provider,
      email: email,
    );
  }

  Future<void> saveSignupOnboardingContext({
    required String role,
    required String country,
  }) async {
    await _storage.writePreferredOnboardingRole(role);
    await _storage.writeSignupCountry(country);
  }

  Future<void> clearPendingRegistration() => _storage.clearPendingRegistration();

  Future<void> clear() async {
    await _storage.clearSession();
    await _storage.clearPendingRegistration();
    await _storage.clearOnboardingContext();
  }
}
