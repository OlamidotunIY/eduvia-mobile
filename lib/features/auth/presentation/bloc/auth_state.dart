part of 'auth_bloc.dart';

enum AuthLoadingSource {
  sessionRestore,
  credentials,
  google,
  register,
  verifyDevice,
  logout,
}

@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {
  const AuthLoading({this.source = AuthLoadingSource.sessionRestore});

  final AuthLoadingSource source;
}

final class Unauthenticated extends AuthState {
  const Unauthenticated({this.message});
  final String? message;
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);
  final User user;
}

final class DeviceVerificationPending extends AuthState {
  const DeviceVerificationPending({required this.email, required this.message});
  final String email;
  final String message;
}

final class RegistrationVerificationPending extends AuthState {
  const RegistrationVerificationPending({
    required this.email,
    required this.message,
    this.registrationRequestId = '',
    this.registrationContinuation = '',
    this.isSubmitting = false,
  });

  final String email;
  final String message;
  final String registrationRequestId;
  final String registrationContinuation;
  final bool isSubmitting;
}

final class RegistrationProvisioningPending extends AuthState {
  const RegistrationProvisioningPending({
    required this.registrationRequestId,
    required this.registrationContinuation,
    this.stepIndex = 1,
    this.errorMessage,
  });

  final String registrationRequestId;
  final String registrationContinuation;

  /// 1 = provisioning Eduvia account, 2 = starting workspace session.
  final int stepIndex;
  final String? errorMessage;
}
