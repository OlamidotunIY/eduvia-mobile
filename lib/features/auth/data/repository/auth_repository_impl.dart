import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/google_auth_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/registration_realtime_data_source.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/pending_registration.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(
    this._remote,
    this._local,
    this._google, [
    this._registrationRealtime,
  ]);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final GoogleAuthDataSource _google;
  final RegistrationRealtimeDataSource? _registrationRealtime;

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
      await _local.clearPendingRegistration();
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
    } on ServerException catch (error) {
      // Only wipe stored tokens on explicit auth rejection (401/403).
      // Transient 502/503/504/530 or network errors while the server wakes up
      // must NOT log a returning authenticated user out.
      if (error.statusCode == 401 || error.statusCode == 403) {
        await _local.clear();
        return right(null);
      }
      return left(Failure(error.message));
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
    String? inviteToken,
    String? inviteKind,
  }) async {
    try {
      final idToken = await _google.requestIdToken();
      if (idToken == null) {
        return right(const GoogleLoginCancelled());
      }
      final result = await _remote.authenticateGoogleNative(
        idToken: idToken,
        intent: intent,
        inviteToken: inviteToken,
        inviteKind: inviteKind,
      );
      if (result case GoogleLoginSucceeded(:final session)) {
        await _local.saveSession(session);
        await _local.clearPendingRegistration();
      } else if (result case GoogleRegistrationPending(
        :final registrationRequestId,
        :final registrationContinuation,
      )) {
        await _local.savePendingRegistration(
          PendingRegistration(
            registrationRequestId: registrationRequestId,
            registrationContinuation: registrationContinuation,
            provider: 'google',
          ),
        );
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
    String? inviteToken,
    String? inviteKind,
  }) async {
    try {
      final result = await _remote.startEmailRegistration(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        timezone: timezone,
        inviteToken: inviteToken,
        inviteKind: inviteKind,
      );
      await _local.saveSignupOnboardingContext(role: role, country: country);
      await _local.savePendingRegistration(
        PendingRegistration(
          registrationRequestId: result.registrationRequestId,
          registrationContinuation: result.registrationContinuation,
          provider: 'credentials',
          email: email,
        ),
      );
      return right(result);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, RegistrationStatus>> getRegistrationStatus({
    required String registrationRequestId,
    required String registrationContinuation,
  }) async {
    try {
      final status = await _remote.getRegistrationStatus(
        registrationRequestId: registrationRequestId,
        registrationContinuation: registrationContinuation,
      );
      final session = status.session;
      if (session != null) {
        await _local.saveSession(session);
        await _local.clearPendingRegistration();
      } else if (status.nextAction == RegistrationNextAction.signIn) {
        await _local.clearPendingRegistration();
      }
      return right(status);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<PendingRegistration?> readPendingRegistration() =>
      _local.readPendingRegistration();

  @override
  Future<void> clearPendingRegistration() => _local.clearPendingRegistration();

  @override
  Stream<String> watchRegistrationReady({
    required String registrationRequestId,
    required String registrationContinuation,
  }) {
    final realtime = _registrationRealtime;
    if (realtime == null) return const Stream.empty();
    realtime.connect(
      registrationRequestId: registrationRequestId,
      registrationContinuation: registrationContinuation,
    );
    return realtime.readyStream;
  }

  @override
  void stopWatchingRegistrationReady() {
    _registrationRealtime?.disconnect();
  }
}
