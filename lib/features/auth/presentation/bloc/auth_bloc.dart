import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/login.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/logout.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/register_email.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/resend_otp.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/restore_session.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/verify_device.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  factory AuthBloc({
    required RestoreSession restoreSession,
    required Login login,
    required VerifyDevice verifyDevice,
    required ResendOtp resendOtp,
    required Logout logout,
    RegisterEmail? registerEmail,
    required SignInWithGoogle signInWithGoogle,
    required ProfileRepository profileRepository,
    required AppUserCubit appUserCubit,
  }) => AuthBloc._(
    restoreSession,
    login,
    verifyDevice,
    resendOtp,
    logout,
    registerEmail,
    signInWithGoogle,
    profileRepository,
    appUserCubit,
  );

  AuthBloc._(
    this._restoreSession,
    this._login,
    this._verifyDevice,
    this._resendOtp,
    this._logout,
    this._registerEmail,
    this._signInWithGoogle,
    this._profileRepository,
    this._appUserCubit,
  ) : super(AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<DeviceOtpSubmitted>(_onDeviceOtpSubmitted);
    on<DeviceOtpResendRequested>(_onDeviceOtpResendRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
  }

  final RestoreSession _restoreSession;
  final Login _login;
  final VerifyDevice _verifyDevice;
  final ResendOtp _resendOtp;
  final Logout _logout;
  final RegisterEmail? _registerEmail;
  final SignInWithGoogle _signInWithGoogle;
  final ProfileRepository _profileRepository;
  final AppUserCubit _appUserCubit;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading(source: AuthLoadingSource.sessionRestore));
    final result = await _restoreSession(NoParams());
    await result.fold(
      (failure) async => emit(Unauthenticated(message: failure.message)),
      (session) async {
        if (session == null) {
          emit(const Unauthenticated());
          return;
        }
        await _loadCurrentUser(emit);
      },
    );
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(source: AuthLoadingSource.credentials));
    final result = await _login(
      LoginParams(email: event.email, password: event.password),
    );
    await result.fold(
      (failure) async => emit(Unauthenticated(message: failure.message)),
      (loginResult) async {
        switch (loginResult) {
          case LoginSucceeded():
            await _loadCurrentUser(emit);
          case DeviceVerificationRequired():
            emit(
              DeviceVerificationPending(
                email: loginResult.email,
                message: loginResult.message,
              ),
            );
        }
      },
    );
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final registerEmail = _registerEmail;
    if (registerEmail == null) {
      emit(const Unauthenticated(message: 'Registration is unavailable.'));
      return;
    }
    emit(const AuthLoading(source: AuthLoadingSource.register));
    final result = await registerEmail(
      RegisterEmailParams(
        firstName: event.firstName,
        lastName: event.lastName,
        email: event.email,
        password: event.password,
        timezone: event.timezone,
        country: event.country,
        role: event.role,
      ),
    );
    result.fold(
      (failure) => emit(Unauthenticated(message: failure.message)),
      (_) => emit(
        RegistrationVerificationPending(
          email: event.email,
          message:
              'Check ${event.email} for your verification code to finish creating your account.',
        ),
      ),
    );
  }

  Future<void> _onDeviceOtpSubmitted(
    DeviceOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(source: AuthLoadingSource.verifyDevice));
    final verification = await _verifyDevice(
      VerifyDeviceParams(email: event.email, otp: event.otp),
    );
    await verification.fold(
      (failure) async => emit(
        DeviceVerificationPending(email: event.email, message: failure.message),
      ),
      (_) async {
        await _loadCurrentUser(emit);
      },
    );
  }

  Future<void> _onDeviceOtpResendRequested(
    DeviceOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _resendOtp(event.email);
    result.fold(
      (failure) => emit(
        DeviceVerificationPending(
          email: event.email,
          message: failure.message,
        ),
      ),
      (_) => emit(
        DeviceVerificationPending(
          email: event.email,
          message: 'A new code has been sent to ${event.email}.',
        ),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(source: AuthLoadingSource.logout));
    await _logout(NoParams());
    _appUserCubit.clear();
    emit(const Unauthenticated());
  }

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(source: AuthLoadingSource.google));
    final result = await _signInWithGoogle(event.intent);
    await result.fold(
      (failure) async => emit(Unauthenticated(message: failure.message)),
      (googleResult) async {
        switch (googleResult) {
          case GoogleLoginSucceeded():
            await _loadCurrentUser(emit);
          case GoogleLoginCancelled():
            emit(const Unauthenticated());
          case GoogleRegistrationPending():
            emit(
              const Unauthenticated(
                message:
                    'Google account verified. Complete onboarding on web or once mobile onboarding is connected.',
              ),
            );
        }
      },
    );
  }

  Future<void> _loadCurrentUser(Emitter<AuthState> emit) async {
    final result = await _profileRepository.getCurrentUser();
    result.fold((failure) => emit(Unauthenticated(message: failure.message)), (
      User user,
    ) {
      _appUserCubit.setUser(user);
      emit(Authenticated(user));
    });
  }
}
