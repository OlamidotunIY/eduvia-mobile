/// Purpose:
///   Loads the compiled native Rust `libboard_ffi.so` (Android) / statically linked
///   process symbols (iOS) safely via `dart:ffi`.
///
/// Responsibilities:
///   - Attempt to open the native library once and cache the handle.
///   - Return `null` gracefully on unsupported platforms (e.g. desktop unit tests)
///     so callers can fall back to legacy Dart implementations cleanly.
///
/// Non-responsibilities:
///   - Does not bind individual symbols (see `board_engine_ffi.dart`).
import 'dart:ffi';
import 'dart:io';

abstract final class BoardFfiLibrary {
  static DynamicLibrary? _cached;
  static bool _attempted = false;

  /// Returns the cached native handle or `null` if the platform has no native library.
  static DynamicLibrary? load() {
    if (_attempted) return _cached; // Avoid repeating dlopen attempts once checked.
    _attempted = true; // Record that native library resolution has been tried.
    try {
      if (Platform.isAndroid) {
        _cached = DynamicLibrary.open('libboard_ffi.so'); // Load bundled Android .so from jniLibs.
      } else if (Platform.isIOS || Platform.isMacOS) {
        _cached = DynamicLibrary.process(); // Resolve statically linked symbols on Apple platforms.
      }
    } catch (_) {
      _cached = null; // Fall back cleanly when running in unit tests or missing binary.
    }
    return _cached; // Return resolved handle or null.
  }

  /// True when the native Rust engine library loaded successfully.
  static bool get isLoaded => load() != null;
}
