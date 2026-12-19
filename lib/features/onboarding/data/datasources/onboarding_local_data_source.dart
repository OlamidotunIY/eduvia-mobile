import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';

class OnboardingLocalDataSource {
  const OnboardingLocalDataSource(this._storage);

  final SecureStorageService _storage;

  Future<String?> consumePreferredRole() async {
    final role = await _storage.readPreferredOnboardingRole();
    await _storage.writePreferredOnboardingRole(null);
    return role == 'teacher' || role == 'parent' ? role : null;
  }

  Future<String?> readSignupCountry() async {
    final country = await _storage.readSignupCountry();
    final trimmed = country?.trim().toUpperCase();
    if (trimmed == null || trimmed.length != 2) return null;
    return trimmed;
  }
}
