part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {
  const AuthEvent();
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class LoginSubmitted extends AuthEvent {
  const LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

final class RegisterSubmitted extends AuthEvent {
  const RegisterSubmitted({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.timezone,
    required this.country,
    required this.role,
    this.inviteToken,
    this.inviteKind,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String timezone;
  final String country;
  final String role;
  final String? inviteToken;
  final String? inviteKind;
}

final class DeviceOtpSubmitted extends AuthEvent {
  const DeviceOtpSubmitted({required this.email, required this.otp});

  final String email;
  final String otp;
}

final class DeviceOtpResendRequested extends AuthEvent {
  const DeviceOtpResendRequested({required this.email});

  final String email;
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

final class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested({
    this.intent = 'login',
    this.inviteToken,
    this.inviteKind,
  });

  final String intent;
  final String? inviteToken;
  final String? inviteKind;
}

final class RegistrationCompletionCheckRequested extends AuthEvent {
  const RegistrationCompletionCheckRequested({
    required this.registrationRequestId,
    required this.registrationContinuation,
  });

  final String registrationRequestId;
  final String registrationContinuation;
}

final class RegistrationOtpSubmitted extends AuthEvent {
  const RegistrationOtpSubmitted({
    required this.email,
    required this.otp,
    this.registrationRequestId = '',
    this.registrationContinuation = '',
  });

  final String email;
  final String otp;
  final String registrationRequestId;
  final String registrationContinuation;
}

final class RegistrationOtpResendRequested extends AuthEvent {
  const RegistrationOtpResendRequested({
    required this.email,
    this.registrationRequestId = '',
    this.registrationContinuation = '',
  });

  final String email;
  final String registrationRequestId;
  final String registrationContinuation;
}

final class RegistrationHandoffCancelled extends AuthEvent {
  const RegistrationHandoffCancelled();
}

final class AuthUserUpdated extends AuthEvent {
  const AuthUserUpdated(this.user);

  final User user;
}
