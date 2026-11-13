/// Form validators mirroring the web `auth.schemas.ts` rules and messages.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    return _email.hasMatch(text) ? null : 'Enter a valid email address.';
  }

  /// Login only checks presence; the server decides whether it is correct.
  static String? requiredPassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password.' : null;

  static String? newPassword(String? value) =>
      (value ?? '').length >= 8 ? null : 'Use at least 8 characters.';

  static String? Function(String?) requiredText(String message) =>
      (value) => (value?.trim() ?? '').isEmpty ? message : null;
}
