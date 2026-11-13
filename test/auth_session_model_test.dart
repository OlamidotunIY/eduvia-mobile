import 'package:eduvia_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses numeric Unix-second token expiries from the API', () {
    final session = AuthSessionModel.fromJson({
      'sessionId': 'session-id-123',
      'accessToken': 'access-token',
      'accessTokenExpiresAt': 1792115695.6576443,
      'refreshToken': 'refresh-token',
      'refreshTokenExpiresAt': 1794706795.6574936,
    });

    expect(session.sessionId, 'session-id-123');
    expect(
      session.accessTokenExpiresAt,
      DateTime.fromMillisecondsSinceEpoch(1792115695658, isUtc: true),
    );
    expect(
      session.refreshTokenExpiresAt,
      DateTime.fromMillisecondsSinceEpoch(1794706795657, isUtc: true),
    );
  });
}
