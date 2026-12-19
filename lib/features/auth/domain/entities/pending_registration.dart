/// Persisted handoff context when asynchronous account provisioning is still
/// in progress across app reloads.
class PendingRegistration {
  const PendingRegistration({
    required this.registrationRequestId,
    required this.registrationContinuation,
    required this.provider,
    this.email,
  });

  final String registrationRequestId;
  final String registrationContinuation;
  final String provider;
  final String? email;

  bool get isGoogle => provider == 'google';

  bool get isCredentials => provider == 'credentials';
}
