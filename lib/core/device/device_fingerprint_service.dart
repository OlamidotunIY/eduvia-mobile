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
    final ua = sanitizeHeaderValue('EduviaMobile/1.0.0 ($os; $deviceName)');
    _cachedUserAgent = ua;
    return ua;
  }

  /// Ensures HTTP header values contain only printable 7-bit US-ASCII (`0x20..0x7E`)
  /// so `dart:io` [HttpClient] never throws `FormatException` on Unicode symbols
  /// (e.g. smart apostrophes in iOS device names).
  static String sanitizeHeaderValue(String raw) {
    final normalized = raw
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u00B7', '-');
    final buffer = StringBuffer();
    for (final code in normalized.runes) {
      if (code >= 0x20 && code <= 0x7E) {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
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
        final raw = label.isNotEmpty ? '$label ($version)' : version;
        return sanitizeHeaderValue(raw);
      }
      if (Platform.isIOS) {
        final info = await plugin.iosInfo;
        final name = info.name.trim();
        final version = info.systemVersion.trim();
        final iosLabel = version.isNotEmpty ? 'iOS $version' : 'iOS';
        final raw = name.isNotEmpty ? '$name ($iosLabel)' : iosLabel;
        return sanitizeHeaderValue(raw);
      }
      if (Platform.isWindows) return 'Windows desktop';
      if (Platform.isMacOS) return 'macOS desktop';
      if (Platform.isLinux) return 'Linux desktop';
    } on Object {
      // Fall back to basic OS label if platform query fails.
    }
    return sanitizeHeaderValue(Platform.operatingSystem);
  }
}
