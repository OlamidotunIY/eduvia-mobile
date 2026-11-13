import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:uuid/uuid.dart';

/// A random installation identifier, deliberately not a hardware identifier.
class DeviceFingerprintService {
  final SecureStorageService _storage;
  final Uuid _uuid;

  const DeviceFingerprintService(this._storage, this._uuid);

  Future<String> getOrCreate() async {
    final existing = await _storage.readDeviceFingerprint();
    if (existing != null && existing.isNotEmpty) return existing;

    final fingerprint = _uuid.v4();
    await _storage.writeDeviceFingerprint(fingerprint);
    return fingerprint;
  }
}
