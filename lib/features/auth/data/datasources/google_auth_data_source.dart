import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:flutter/foundation.dart';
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
      debugPrint(
        '[GoogleAuth] GoogleSignInException(code=${error.code.name}, description=${error.description})',
      );
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw ServerException(
        error.description ?? 'Google sign-in failed (${error.code.name}).',
      );
    } catch (error) {
      debugPrint('[GoogleAuth] Unexpected error: $error');
      throw ServerException('Google sign-in failed: $error');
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
