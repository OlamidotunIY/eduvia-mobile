import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/google_auth_data_source.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._local, this._google);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final GoogleAuthDataSource _google;

  @override
  Future<Either<Failure, LoginResult>> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remote.login(
        email: email,
        password: password,
      );
      await _local.saveSession(session);
      return right(LoginSucceeded(session));
    } on ServerException catch (error) {
      if (error.code == 'AccountPendingVerificationError') {
        return right(
          DeviceVerificationRequired(
            email: email,
            message: error.message,
          ),
        );
      }
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final session = await _remote.verifyOtp(
        email: email,
        code: otp,
      );
      await _local.saveSession(session);
      return right(unit);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> resendOtp({
    required String email,
  }) async {
    try {
      await _remote.resendOtp(email: email);
      return right(unit);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, AuthSession?>> restoreSession() async {
    try {
      final stored = await _local.readSession();
      if (stored == null) return right(null);
      final session = await _remote.refresh(
        sessionId: stored.sessionId,
        refreshToken: stored.refreshToken,
      );
      await _local.saveSession(session);
      return right(session);
    } on ServerException catch (_) {
      await _local.clear();
      return right(null);
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remote.logout();
    } on ServerException {
      // Local sign-out must still work if the server session already expired.
    } finally {
      await _local.clear();
      await _google.signOut();
    }
    return right(unit);
  }

  @override
  Future<Either<Failure, GoogleLoginResult>> signInWithGoogle({
    required String intent,
  }) async {
    try {
      final idToken = await _google.requestIdToken();
      if (idToken == null) {
        return right(const GoogleLoginCancelled());
      }
      final result = await _remote.authenticateGoogleNative(
        idToken: idToken,
        intent: intent,
      );
      if (result case GoogleLoginSucceeded(:final session)) {
        await _local.saveSession(session);
      }
      return right(result);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, RegistrationResult>> registerEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String timezone,
    required String country,
    required String role,
  }) async {
    try {
      final result = await _remote.startEmailRegistration(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        timezone: timezone,
      );
      return right(result);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }
}
