import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/pending_registration.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, LoginResult>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> verifyOtp({
    required String email,
    required String otp,
  });

  Future<Either<Failure, Unit>> resendOtp({
    required String email,
  });

  Future<Either<Failure, AuthSession?>> restoreSession();

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, GoogleLoginResult>> signInWithGoogle({
    required String intent,
    String? inviteToken,
    String? inviteKind,
  });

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
  });

  Future<Either<Failure, RegistrationStatus>> getRegistrationStatus({
    required String registrationRequestId,
    required String registrationContinuation,
  });

  Future<PendingRegistration?> readPendingRegistration();

  Future<void> clearPendingRegistration();

  Stream<String> watchRegistrationReady({
    required String registrationRequestId,
    required String registrationContinuation,
  });

  void stopWatchingRegistrationReady();
}
