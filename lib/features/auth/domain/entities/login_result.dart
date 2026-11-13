import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';

sealed class LoginResult {
  const LoginResult();
}

class LoginSucceeded extends LoginResult {
  const LoginSucceeded(this.session);
  final AuthSession session;
}

class DeviceVerificationRequired extends LoginResult {
  const DeviceVerificationRequired({
    required this.email,
    required this.message,
  });
  final String email;
  final String message;
}
