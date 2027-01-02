import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _sessionIdKey = 'auth.session_id';
  static const _accessTokenKey = 'auth.access_token';
  static const _refreshTokenKey = 'auth.refresh_token';
  static const _accessTokenExpiryKey = 'auth.access_token_expiry';
  static const _refreshTokenExpiryKey = 'auth.refresh_token_expiry';
  static const _deviceFingerprintKey = 'device.fingerprint';
  static const _pendingRegistrationIdKey = 'auth.pending_registration_id';
  static const _pendingRegistrationContinuationKey =
      'auth.pending_registration_continuation';
  static const _pendingRegistrationProviderKey =
      'auth.pending_registration_provider';
  static const _pendingRegistrationEmailKey =
      'auth.pending_registration_email';
  static const _preferredOnboardingRoleKey = 'onboarding.preferred_role';
  static const _signupCountryKey = 'onboarding.signup_country';
  static const _themeModeKey = 'app.theme_mode';
  static const _compactModeKey = 'app.compact_mode';
  static const _reducedMotionKey = 'app.reduced_motion';
  static const _highContrastKey = 'app.high_contrast';
  static const _regionCountryKey = 'profile.region_country';
  static const _regionStateKey = 'profile.region_state';
  static const _pushTokenKey = 'notifications.push_token';
  static const _pushUserIdKey = 'notifications.push_user_id';
  static const _pushPromptedKey = 'notifications.push_prompted';
  static const _handledInvitesKey = 'deep_links.handled_invites';
  static const _workspaceModePrefix = 'app.workspace_mode.';

  final FlutterSecureStorage _storage;

  const SecureStorageService(this._storage);

  Future<String?> readThemeMode() => _storage.read(key: _themeModeKey);

  Future<void> writeThemeMode(String mode) =>
      _storage.write(key: _themeModeKey, value: mode);

  Future<bool?> readCompactMode() async =>
      _parseBool(await _storage.read(key: _compactModeKey));

  Future<bool?> readReducedMotion() async =>
      _parseBool(await _storage.read(key: _reducedMotionKey));

  Future<bool?> readHighContrast() async =>
      _parseBool(await _storage.read(key: _highContrastKey));

  Future<void> writeAccessibility({
    required bool compactMode,
    required bool reducedMotion,
    required bool highContrast,
  }) async {
    await _storage.write(
      key: _compactModeKey,
      value: compactMode ? '1' : '0',
    );
    await _storage.write(
      key: _reducedMotionKey,
      value: reducedMotion ? '1' : '0',
    );
    await _storage.write(
      key: _highContrastKey,
      value: highContrast ? '1' : '0',
    );
  }

  Future<String?> readPushToken() => _storage.read(key: _pushTokenKey);

  Future<String?> readPushUserId() => _storage.read(key: _pushUserIdKey);

  Future<bool> readPushPrompted() async =>
      await _storage.read(key: _pushPromptedKey) == '1';

  Future<void> writePushRegistration({
    required String token,
    required String userId,
  }) async {
    await _storage.write(key: _pushTokenKey, value: token);
    await _storage.write(key: _pushUserIdKey, value: userId);
  }

  Future<void> markPushPrompted() =>
      _storage.write(key: _pushPromptedKey, value: '1');

  Future<void> clearPushRegistration() async {
    await _storage.delete(key: _pushTokenKey);
    await _storage.delete(key: _pushUserIdKey);
  }

  Future<String?> readWorkspaceMode(String userId) =>
      _storage.read(key: '$_workspaceModePrefix$userId');

  Future<void> writeWorkspaceMode(String userId, String mode) =>
      _storage.write(key: '$_workspaceModePrefix$userId', value: mode);

  Future<String?> readHandledInvitesRaw() =>
      _storage.read(key: _handledInvitesKey);

  Future<void> writeHandledInvitesRaw(String encoded) =>
      _storage.write(key: _handledInvitesKey, value: encoded);

  static bool? _parseBool(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return raw == '1' || raw == 'true';
  }

  Future<String?> readRegionCountry() => _storage.read(key: _regionCountryKey);

  Future<String?> readRegionState() => _storage.read(key: _regionStateKey);

  Future<void> writeRegionLocation({
    required String countryCode,
    String? stateName,
  }) async {
    await _storage.write(key: _regionCountryKey, value: countryCode);
    if (stateName != null && stateName.isNotEmpty) {
      await _storage.write(key: _regionStateKey, value: stateName);
    } else {
      await _storage.delete(key: _regionStateKey);
    }
  }

  Future<String?> readSessionId() => _storage.read(key: _sessionIdKey);

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<DateTime?> readAccessTokenExpiry() async {
    final raw = await _storage.read(key: _accessTokenExpiryKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<DateTime?> readRefreshTokenExpiry() async {
    final raw = await _storage.read(key: _refreshTokenExpiryKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<String?> readDeviceFingerprint() =>
      _storage.read(key: _deviceFingerprintKey);

  Future<String?> readPendingRegistrationId() =>
      _storage.read(key: _pendingRegistrationIdKey);

  Future<String?> readPendingRegistrationContinuation() =>
      _storage.read(key: _pendingRegistrationContinuationKey);

  Future<String?> readPendingRegistrationProvider() =>
      _storage.read(key: _pendingRegistrationProviderKey);

  Future<String?> readPendingRegistrationEmail() =>
      _storage.read(key: _pendingRegistrationEmailKey);

  Future<String?> readPreferredOnboardingRole() =>
      _storage.read(key: _preferredOnboardingRoleKey);

  Future<String?> readSignupCountry() => _storage.read(key: _signupCountryKey);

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

  Future<void> writePendingRegistration({
    required String registrationRequestId,
    required String registrationContinuation,
    required String provider,
    String? email,
  }) async {
    await _storage.write(
      key: _pendingRegistrationIdKey,
      value: registrationRequestId,
    );
    await _storage.write(
      key: _pendingRegistrationContinuationKey,
      value: registrationContinuation,
    );
    await _storage.write(
      key: _pendingRegistrationProviderKey,
      value: provider,
    );
    if (email != null && email.isNotEmpty) {
      await _storage.write(key: _pendingRegistrationEmailKey, value: email);
    } else {
      await _storage.delete(key: _pendingRegistrationEmailKey);
    }
  }

  Future<void> writePreferredOnboardingRole(String? role) async {
    if (role == 'teacher' || role == 'parent') {
      await _storage.write(key: _preferredOnboardingRoleKey, value: role);
    } else {
      await _storage.delete(key: _preferredOnboardingRoleKey);
    }
  }

  Future<void> writeSignupCountry(String? country) async {
    final normalized = country?.trim().toUpperCase();
    if (normalized != null && normalized.length == 2) {
      await _storage.write(key: _signupCountryKey, value: normalized);
    } else {
      await _storage.delete(key: _signupCountryKey);
    }
  }

  Future<void> clearPendingRegistration() async {
    await _storage.delete(key: _pendingRegistrationIdKey);
    await _storage.delete(key: _pendingRegistrationContinuationKey);
    await _storage.delete(key: _pendingRegistrationProviderKey);
    await _storage.delete(key: _pendingRegistrationEmailKey);
  }

  Future<void> clearOnboardingContext() async {
    await _storage.delete(key: _preferredOnboardingRoleKey);
    await _storage.delete(key: _signupCountryKey);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _sessionIdKey);
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _accessTokenExpiryKey);
    await _storage.delete(key: _refreshTokenExpiryKey);
  }
}
