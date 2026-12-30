import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/pending_registration.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements AuthRepository {
  String? lastIntent;
  Either<Failure, GoogleLoginResult>? result;

  @override
  Future<Either<Failure, GoogleLoginResult>> signInWithGoogle({
    required String intent,
    String? inviteToken,
    String? inviteKind,
  }) async {
    lastIntent = intent;
    return result!;
  }

  @override
  Future<Either<Failure, LoginResult>> login({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> logout() => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AuthSession?>> restoreSession() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> verifyOtp({
    required String email,
    required String otp,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, RegistrationStatus>> getRegistrationStatus({
    required String registrationRequestId,
    required String registrationContinuation,
  }) => throw UnimplementedError();

  @override
  Future<PendingRegistration?> readPendingRegistration() async => null;

  @override
  Future<void> clearPendingRegistration() async {}

  @override
  Stream<String> watchRegistrationReady({
    required String registrationRequestId,
    required String registrationContinuation,
  }) => const Stream.empty();

  @override
  void stopWatchingRegistrationReady() {}
}

void main() {
  test('SignInWithGoogle delegates intent to repository and returns session', () async {
    final repo = _FakeAuthRepository();
    final useCase = SignInWithGoogle(repo);
    final session = AuthSession(
      sessionId: 'session-123',
      accessToken: 'access-token-abc',
      accessTokenExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      refreshToken: 'refresh-token-xyz',
      refreshTokenExpiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
    );
    repo.result = right(GoogleLoginSucceeded(session));

    final res = await useCase(const SignInWithGoogleParams(intent: 'login'));

    expect(repo.lastIntent, 'login');
    res.fold(
      (failure) => fail('expected success'),
      (val) {
        expect(val, isA<GoogleLoginSucceeded>());
        expect((val as GoogleLoginSucceeded).session.sessionId, 'session-123');
      },
    );
  });

  test('SignInWithGoogle passes through cancellation cleanly', () async {
    final repo = _FakeAuthRepository();
    final useCase = SignInWithGoogle(repo);
    repo.result = right(const GoogleLoginCancelled());

    final res = await useCase(const SignInWithGoogleParams(intent: 'signup'));

    expect(repo.lastIntent, 'signup');
    res.fold(
      (failure) => fail('expected cancellation result'),
      (val) => expect(val, isA<GoogleLoginCancelled>()),
    );
  });
}
