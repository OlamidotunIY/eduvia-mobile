abstract final class AppConfig {
  static const apiBaseUrl = 'https://api.eduvia.name.ng';

  /// Web OAuth 2.0 Client ID from Google Cloud Console (matches backend
  /// `GOOGLE_OAUTH_CLIENT_ID`). Required by `google_sign_in` on Android as
  /// `serverClientId` so Google Play Services issues a backend-verifiable
  /// `idToken`.
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '648812928641-434njirpiufp058512o0hbcc55qpc793.apps.googleusercontent.com',
  );
}
