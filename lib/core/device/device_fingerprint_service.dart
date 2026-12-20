import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

/// Stable per-installation identifier and human-readable device label used to
/// track and deduplicate sessions on the same physical device.
class DeviceFingerprintService {
  DeviceFingerprintService(this._storage, this._uuid);

  final SecureStorageService _storage;
  final Uuid _uuid;
  String? _cachedDeviceName;
  String? _cachedUserAgent;

  Future<String> getOrCreate() async {
    final existing = await _storage.readDeviceFingerprint();
    if (existing != null && existing.isNotEmpty) return existing;

    final fingerprint = _uuid.v4();
    await _storage.writeDeviceFingerprint(fingerprint);
    return fingerprint;
  }

  Future<String> getDeviceName() async {
    final cached = _cachedDeviceName;
    if (cached != null && cached.isNotEmpty) return cached;

    final resolved = await _resolveDeviceName();
    _cachedDeviceName = resolved;
    return resolved;
  }

  Future<String> getUserAgent() async {
    final cached = _cachedUserAgent;
    if (cached != null && cached.isNotEmpty) return cached;

    final deviceName = await getDeviceName();
    final os = kIsWeb ? 'Web' : Platform.operatingSystem;
    final ua = 'EduviaMobile/1.0.0 ($os; $deviceName)';
    _cachedUserAgent = ua;
    return ua;
  }

  Future<String> _resolveDeviceName() async {
    if (kIsWeb) return 'Web browser';
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final info = await plugin.androidInfo;
        final brand = info.brand.trim();
        final model = info.model.trim();
        final release = info.version.release.trim();
        final titleBrand = brand.isEmpty
            ? ''
            : '${brand[0].toUpperCase()}${brand.substring(1)}';
        final label = [
          if (titleBrand.isNotEmpty &&
              !model.toLowerCase().startsWith(titleBrand.toLowerCase()))
            titleBrand,
          if (model.isNotEmpty) model,
        ].join(' ');
        final version = release.isNotEmpty ? 'Android $release' : 'Android';
        return label.isNotEmpty ? '$label · $version' : version;
      }
      if (Platform.isIOS) {
        final info = await plugin.iosInfo;
        final name = info.name.trim();
        final version = info.systemVersion.trim();
        final iosLabel = version.isNotEmpty ? 'iOS $version' : 'iOS';
        return name.isNotEmpty ? '$name · $iosLabel' : iosLabel;
      }
      if (Platform.isWindows) return 'Windows desktop';
      if (Platform.isMacOS) return 'macOS desktop';
      if (Platform.isLinux) return 'Linux desktop';
    } on Object {
      // Fall back to basic OS label if platform query fails.
    }
    return Platform.operatingSystem;
  }
}
