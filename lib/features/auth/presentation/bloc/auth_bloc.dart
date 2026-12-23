import 'dart:async';

import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/get_registration_status.dart';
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
    GetRegistrationStatus? getRegistrationStatus,
    AuthRepository? authRepository,
    required SignInWithGoogle signInWithGoogle,
    required ProfileRepository profileRepository,
    required AppUserCubit appUserCubit,
    PushNotificationService? pushService,
  }) => AuthBloc._(
    restoreSession,
    login,
    verifyDevice,
    resendOtp,
    logout,
    registerEmail,
    getRegistrationStatus,
    authRepository,
    signInWithGoogle,
    profileRepository,
    appUserCubit,
    pushService,
  );

  AuthBloc._(
    this._restoreSession,
    this._login,
    this._verifyDevice,
    this._resendOtp,
    this._logout,
    this._registerEmail,
    this._getRegistrationStatus,
    this._authRepository,
    this._signInWithGoogle,
    this._profileRepository,
    this._appUserCubit,
    this._pushService,
  ) : super(AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<DeviceOtpSubmitted>(_onDeviceOtpSubmitted);
    on<DeviceOtpResendRequested>(_onDeviceOtpResendRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<RegistrationCompletionCheckRequested>(
      _onRegistrationCompletionCheckRequested,
    );
    on<RegistrationOtpSubmitted>(_onRegistrationOtpSubmitted);
    on<RegistrationOtpResendRequested>(_onRegistrationOtpResendRequested);
    on<RegistrationHandoffCancelled>(_onRegistrationHandoffCancelled);
    on<AuthUserUpdated>(_onAuthUserUpdated);
  }

  final RestoreSession _restoreSession;
  final Login _login;
  final VerifyDevice _verifyDevice;
  final ResendOtp _resendOtp;
  final Logout _logout;
  final RegisterEmail? _registerEmail;
  final GetRegistrationStatus? _getRegistrationStatus;
  final AuthRepository? _authRepository;
  final SignInWithGoogle _signInWithGoogle;
  final ProfileRepository _profileRepository;
  final AppUserCubit _appUserCubit;
  final PushNotificationService? _pushService;

  StreamSubscription<String>? _registrationReadySub;
  Timer? _registrationPollTimer;
  int _registrationPollCount = 0;
  bool _isCheckingRegistration = false;

  @override
  Future<void> close() async {
    _stopRegistrationHandoff();
    await super.close();
  }

  void _stopRegistrationHandoff() {
    _registrationReadySub?.cancel();
    _registrationReadySub = null;
    _registrationPollTimer?.cancel();
    _registrationPollTimer = null;
    _registrationPollCount = 0;
    _authRepository?.stopWatchingRegistrationReady();
  }

  void _beginRegistrationHandoff({
    required String registrationRequestId,
    required String registrationContinuation,
  }) {
    _stopRegistrationHandoff();
    final stream = _authRepository?.watchRegistrationReady(
      registrationRequestId: registrationRequestId,
      registrationContinuation: registrationContinuation,
    );
    _registrationReadySub = stream?.listen((readyId) {
      if (readyId == registrationRequestId && !isClosed) {
        add(
          RegistrationCompletionCheckRequested(
            registrationRequestId: registrationRequestId,
            registrationContinuation: registrationContinuation,
          ),
        );
      }
    });

    // Trigger an immediate check plus a 2s fallback poll in case socket delivery
    // lags behind provisioning completion on mobile connections.
    if (!isClosed) {
      add(
        RegistrationCompletionCheckRequested(
          registrationRequestId: registrationRequestId,
          registrationContinuation: registrationContinuation,
        ),
      );
    }
    _registrationPollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (isClosed) return;
      _registrationPollCount++;
      if (_registrationPollCount > 90) {
        _stopRegistrationHandoff();
        return;
      }
      add(
        RegistrationCompletionCheckRequested(
          registrationRequestId: registrationRequestId,
          registrationContinuation: registrationContinuation,
        ),
      );
    });
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading(source: AuthLoadingSource.sessionRestore));
    final result = await _restoreSession(NoParams());
    await result.fold(
      (failure) async => emit(Unauthenticated(message: failure.message)),
      (session) async {
        if (session != null) {
          await _loadCurrentUser(emit);
          return;
        }
        final pending = await _authRepository?.readPendingRegistration();
        if (pending == null) {
          emit(const Unauthenticated());
          return;
        }
        if (pending.isGoogle) {
          emit(
            RegistrationProvisioningPending(
              registrationRequestId: pending.registrationRequestId,
              registrationContinuation: pending.registrationContinuation,
            ),
          );
          _beginRegistrationHandoff(
            registrationRequestId: pending.registrationRequestId,
            registrationContinuation: pending.registrationContinuation,
          );
          return;
        }
        final pendingEmail = pending.email;
        if (pending.isCredentials &&
            pendingEmail != null &&
            pendingEmail.isNotEmpty) {
          emit(
            RegistrationVerificationPending(
              email: pendingEmail,
              registrationRequestId: pending.registrationRequestId,
              registrationContinuation: pending.registrationContinuation,
              message:
                  'Check $pendingEmail for your verification code to finish creating your account.',
            ),
          );
          return;
        }
        emit(const Unauthenticated());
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
        inviteToken: event.inviteToken,
        inviteKind: event.inviteKind,
      ),
    );
    result.fold(
      (failure) => emit(Unauthenticated(message: failure.message)),
      (registration) => emit(
        RegistrationVerificationPending(
          email: event.email,
          registrationRequestId: registration.registrationRequestId,
          registrationContinuation: registration.registrationContinuation,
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

  Future<void> _onRegistrationOtpSubmitted(
    RegistrationOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      RegistrationVerificationPending(
        email: event.email,
        registrationRequestId: event.registrationRequestId,
        registrationContinuation: event.registrationContinuation,
        message: 'Verifying your email code…',
        isSubmitting: true,
      ),
    );
    final verification = await _verifyDevice(
      VerifyDeviceParams(email: event.email, otp: event.otp),
    );
    await verification.fold(
      (failure) async => emit(
        RegistrationVerificationPending(
          email: event.email,
          registrationRequestId: event.registrationRequestId,
          registrationContinuation: event.registrationContinuation,
          message: failure.message,
        ),
      ),
      (_) async {
        await _loadCurrentUser(emit);
      },
    );
  }

  Future<void> _onRegistrationOtpResendRequested(
    RegistrationOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _resendOtp(event.email);
    result.fold(
      (failure) => emit(
        RegistrationVerificationPending(
          email: event.email,
          registrationRequestId: event.registrationRequestId,
          registrationContinuation: event.registrationContinuation,
          message: failure.message,
        ),
      ),
      (_) => emit(
        RegistrationVerificationPending(
          email: event.email,
          registrationRequestId: event.registrationRequestId,
          registrationContinuation: event.registrationContinuation,
          message: 'A new code has been sent to ${event.email}.',
        ),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _stopRegistrationHandoff();
    emit(const AuthLoading(source: AuthLoadingSource.logout));
    await _pushService?.unregisterCurrentDeviceToken();
    await _logout(NoParams());
    _appUserCubit.clear();
    emit(const Unauthenticated());
  }

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(source: AuthLoadingSource.google));
    final result = await _signInWithGoogle(
      SignInWithGoogleParams(
        intent: event.intent,
        inviteToken: event.inviteToken,
        inviteKind: event.inviteKind,
      ),
    );
    await result.fold(
      (failure) async => emit(Unauthenticated(message: failure.message)),
      (googleResult) async {
        switch (googleResult) {
          case GoogleLoginSucceeded():
            await _loadCurrentUser(emit);
          case GoogleLoginCancelled():
            emit(const Unauthenticated());
          case GoogleRegistrationPending(
            :final registrationRequestId,
            :final registrationContinuation,
          ):
            emit(
              RegistrationProvisioningPending(
                registrationRequestId: registrationRequestId,
                registrationContinuation: registrationContinuation,
              ),
            );
            _beginRegistrationHandoff(
              registrationRequestId: registrationRequestId,
              registrationContinuation: registrationContinuation,
            );
        }
      },
    );
  }

  Future<void> _onRegistrationCompletionCheckRequested(
    RegistrationCompletionCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final getStatus = _getRegistrationStatus;
    if (getStatus == null || _isCheckingRegistration) return;
    if (state is! RegistrationProvisioningPending) return;

    _isCheckingRegistration = true;
    try {
      final result = await getStatus(
        GetRegistrationStatusParams(
          registrationRequestId: event.registrationRequestId,
          registrationContinuation: event.registrationContinuation,
        ),
      );
      if (state is! RegistrationProvisioningPending) return;

      await result.fold(
        (failure) async {
          emit(
            RegistrationProvisioningPending(
              registrationRequestId: event.registrationRequestId,
              registrationContinuation: event.registrationContinuation,
              errorMessage: failure.message,
            ),
          );
        },
        (status) async {
          if (status.session != null) {
            _stopRegistrationHandoff();
            emit(
              RegistrationProvisioningPending(
                registrationRequestId: event.registrationRequestId,
                registrationContinuation: event.registrationContinuation,
                stepIndex: 2,
              ),
            );
            await _loadCurrentUser(emit);
            return;
          }
          if (status.nextAction == RegistrationNextAction.signIn) {
            _stopRegistrationHandoff();
            emit(
              const Unauthenticated(
                message:
                    'This Google sign-up session has already completed or expired. Sign in with Google to continue.',
              ),
            );
          }
        },
      );
    } finally {
      _isCheckingRegistration = false;
    }
  }

  Future<void> _onRegistrationHandoffCancelled(
    RegistrationHandoffCancelled event,
    Emitter<AuthState> emit,
  ) async {
    _stopRegistrationHandoff();
    await _authRepository?.clearPendingRegistration();
    emit(const Unauthenticated());
  }

  void _onAuthUserUpdated(AuthUserUpdated event, Emitter<AuthState> emit) {
    _appUserCubit.setUser(event.user);
    emit(Authenticated(event.user));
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
