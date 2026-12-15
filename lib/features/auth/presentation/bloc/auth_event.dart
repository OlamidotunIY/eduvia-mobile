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
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String timezone;
  final String country;
  final String role;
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
  const GoogleSignInRequested({this.intent = 'login'});

  final String intent;
}
