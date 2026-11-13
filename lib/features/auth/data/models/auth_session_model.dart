import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.sessionId,
    required super.accessToken,
    required super.accessTokenExpiresAt,
    required super.refreshToken,
    required super.refreshTokenExpiresAt,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      sessionId: _requiredString(json, 'sessionId'),
      accessToken: _requiredString(json, 'accessToken'),
      accessTokenExpiresAt: _parseExpiry(json['accessTokenExpiresAt']),
      refreshToken: _requiredString(json, 'refreshToken'),
      refreshTokenExpiresAt: _parseExpiry(json['refreshTokenExpiresAt']),
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException(
      'Missing or invalid $key in authentication response.',
    );
  }

  /// The API returns ISO-8601 strings or Unix epoch numbers. Accept both at
  /// this boundary.
  static DateTime _parseExpiry(Object? value) {
    if (value is String) {
      final date = DateTime.tryParse(value);
      if (date != null) return date.toUtc();
      final epoch = num.tryParse(value);
      if (epoch != null) return _fromUnixEpoch(epoch);
    }
    if (value is num) return _fromUnixEpoch(value);
    throw const FormatException(
      'Invalid token expiry in authentication response.',
    );
  }

  static DateTime _fromUnixEpoch(num value) {
    final milliseconds = value.abs() >= 100000000000
        ? value.round()
        : (value * Duration.millisecondsPerSecond).round();
    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }
}
