import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';

enum RegistrationNextAction {
  wait,
  verifyEmail,
  exchangeGoogleOauth,
  signIn,
}

/// Asynchronous registration status returned by `GET /auth/registrations/:id`.
class RegistrationStatus {
  const RegistrationStatus({
    required this.registrationRequestId,
    required this.status,
    required this.nextAction,
    this.session,
  });

  final String registrationRequestId;
  final String status;
  final RegistrationNextAction nextAction;
  final AuthSession? session;
}
