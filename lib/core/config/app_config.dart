abstract final class AppConfig {
  static const appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.eduvia.name.ng',
  );

  /// Web OAuth 2.0 Client ID from Google Cloud Console (matches backend
  /// `GOOGLE_OAUTH_CLIENT_ID`). Required by `google_sign_in` on Android as
  /// `serverClientId` so Google Play Services issues a backend-verifiable
  /// `idToken`.
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '648812928641-434njirpiufp058512o0hbcc55qpc793.apps.googleusercontent.com',
  );

  /// Stripe publishable key supplied at build/run time via
  /// `--dart-define=STRIPE_PUBLISHABLE_KEY=pk_...`.
  static const stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: '',
  );

  static String? _runtimeStripePublishableKey;

  static String get effectiveStripePublishableKey {
    final compileTime = stripePublishableKey.trim();
    if (compileTime.isNotEmpty) return compileTime;
    return _runtimeStripePublishableKey?.trim() ?? '';
  }

  static void setRuntimeStripePublishableKey(String? value) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      _runtimeStripePublishableKey = trimmed;
    }
  }
}
