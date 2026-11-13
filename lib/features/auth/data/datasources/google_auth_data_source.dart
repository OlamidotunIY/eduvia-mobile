import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Wraps native Google Sign-In (Android Credential Manager / iOS GIDSignIn).
class GoogleAuthDataSource {
  Future<void>? _initFuture;

  Future<void> _ensureInitialized() => _initFuture ??= GoogleSignIn.instance
      .initialize(serverClientId: AppConfig.googleWebClientId)
      .catchError((Object error) {
        _initFuture = null;
        throw error;
      });

  /// Shows the native Google account chooser and returns a Google `idToken`, or
  /// `null` if the user dismissed the sheet.
  Future<String?> requestIdToken() async {
    try {
      await _ensureInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const ServerException(
          'Google sign-in is not supported on this device.',
        );
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const ServerException(
          'Google sign-in did not return an identity token.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw ServerException(
        error.description ?? 'Google sign-in failed (${error.code.name}).',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Local logout should succeed even if the Google SDK wasn't initialized.
    }
  }
}
