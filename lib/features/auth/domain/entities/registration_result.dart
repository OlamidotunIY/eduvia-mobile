/// Result returned by `POST /auth/register/email` when verification is pending.
class RegistrationResult {
  const RegistrationResult({
    required this.registrationRequestId,
    required this.registrationContinuation,
  });

  final String registrationRequestId;
  final String registrationContinuation;
}
