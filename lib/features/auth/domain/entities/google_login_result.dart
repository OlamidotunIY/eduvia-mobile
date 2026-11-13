import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';

sealed class GoogleLoginResult {
  const GoogleLoginResult();
}

final class GoogleLoginSucceeded extends GoogleLoginResult {
  const GoogleLoginSucceeded(this.session);

  final AuthSession session;
}

final class GoogleRegistrationPending extends GoogleLoginResult {
  const GoogleRegistrationPending({
    required this.registrationRequestId,
    required this.registrationContinuation,
  });

  final String registrationRequestId;
  final String registrationContinuation;
}

final class GoogleLoginCancelled extends GoogleLoginResult {
  const GoogleLoginCancelled();
}
