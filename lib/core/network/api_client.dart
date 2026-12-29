import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/device/device_fingerprint_service.dart';
import 'package:eduvia_mobile/core/network/server_wake_coordinator.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  ApiClient(
    this._storage, {
    DeviceFingerprintService? deviceFingerprint,
    ServerWakeCoordinator? serverWakeCoordinator,
  }) : _deviceFingerprint = deviceFingerprint,
       _serverWakeCoordinator = serverWakeCoordinator,
       dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {'Content-Type': 'application/json'},
        ),
      ),
      _refreshDio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {'Content-Type': 'application/json'},
        ),
      ) {
    _refreshDio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          final wake = _serverWakeCoordinator;
          final payload = wake?.extractWakingPayload(error);
          if (wake != null &&
              payload != null &&
              error.requestOptions.extra['_wakeRetried'] != true) {
            error.requestOptions.extra['_wakeRetried'] = true;
            final ready = await wake.waitForServerReady(payload);
            if (ready) {
              try {
                final retryResponse = await _refreshDio.fetch<dynamic>(
                  error.requestOptions,
                );
                return handler.resolve(retryResponse);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await _attachDeviceHeaders(options.headers);
          _logRequest(options);
          if (!_isAuthBypassPath(options.path) &&
              !options.headers.containsKey('Authorization')) {
            final token = await _resolveValidAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logResponse(response);
          handler.next(response);
        },
        onError: (error, handler) async {
          _logError(error);
          final wake = _serverWakeCoordinator;
          final wakePayload = wake?.extractWakingPayload(error);
          if (wake != null &&
              wakePayload != null &&
              error.requestOptions.extra['_wakeRetried'] != true) {
            error.requestOptions.extra['_wakeRetried'] = true;
            final ready = await wake.waitForServerReady(wakePayload);
            if (ready) {
              try {
                final retryResponse = await dio.fetch<dynamic>(
                  error.requestOptions,
                );
                return handler.resolve(retryResponse);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          if (_shouldRetryUnauthorized(error)) {
            final refreshedToken = await _refreshAccessToken();
            if (refreshedToken != null && refreshedToken.isNotEmpty) {
              final request = error.requestOptions;
              request.headers['Authorization'] = 'Bearer $refreshedToken';
              request.extra['_authRetried'] = true;
              try {
                final retryResponse = await dio.fetch<dynamic>(request);
                return handler.resolve(retryResponse);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final SecureStorageService _storage;
  final DeviceFingerprintService? _deviceFingerprint;
  final ServerWakeCoordinator? _serverWakeCoordinator;
  final Dio dio;
  final Dio _refreshDio;
  Future<String?>? _refreshInFlight;

  Future<void> _attachDeviceHeaders(Map<String, dynamic> headers) async {
    final fp = _deviceFingerprint;
    if (fp == null) return;
    try {
      final deviceId = await fp.getOrCreate();
      final deviceName = await fp.getDeviceName();
      final userAgent = await fp.getUserAgent();
      headers['X-Device-Id'] = deviceId;
      headers['X-Device-Name'] = deviceName;
      headers['User-Agent'] = userAgent;
    } on Object {
      // Non-fatal: continue request without device metadata.
    }
  }

  static const _refreshLeeway = Duration(seconds: 60);

  static const _authBypassPrefixes = [
    '/auth/login',
    '/auth/refresh',
    '/auth/verify-otp',
    '/auth/resend-otp',
    '/auth/register/',
    '/auth/registrations/',
    '/auth/request-password-reset',
    '/auth/change-password',
    '/auth/google/',
  ];

  bool _isAuthBypassPath(String path) {
    return _authBypassPrefixes.any((prefix) => path.startsWith(prefix));
  }

  bool _shouldRetryUnauthorized(DioException error) {
    if (error.response?.statusCode != 401) return false;
    final options = error.requestOptions;
    if (_isAuthBypassPath(options.path)) return false;
    if (options.extra['_authRetried'] == true) return false;
    return true;
  }

  Future<String?> _resolveValidAccessToken() async {
    final token = await _storage.readAccessToken();
    final expiry = await _storage.readAccessTokenExpiry();
    final nowWithLeeway = DateTime.now().toUtc().add(_refreshLeeway);

    final needsRefresh =
        token == null ||
        token.isEmpty ||
        expiry == null ||
        expiry.isBefore(nowWithLeeway);

    if (!needsRefresh) return token;

    final sessionId = await _storage.readSessionId();
    final refreshToken = await _storage.readRefreshToken();
    if (sessionId == null ||
        sessionId.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      return token;
    }

    final refreshed = await _refreshAccessToken();
    return refreshed ?? token;
  }

  Future<String?> _refreshAccessToken() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final future = _performRefresh();
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
  }

  Future<String?> _performRefresh() async {
    final sessionId = await _storage.readSessionId();
    final refreshToken = await _storage.readRefreshToken();
    if (sessionId == null ||
        sessionId.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      return null;
    }

    try {
      final refreshHeaders = <String, dynamic>{};
      await _attachDeviceHeaders(refreshHeaders);
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {
          'sessionId': sessionId,
          'refreshToken': refreshToken,
        },
        options: Options(headers: refreshHeaders),
      );
      final data = response.data;
      if (data == null) return null;

      final nextSessionId = data['sessionId'] as String?;
      final nextAccessToken = data['accessToken'] as String?;
      final nextRefreshToken = data['refreshToken'] as String?;
      final accessExpiry = _parseExpiry(data['accessTokenExpiresAt']);
      final refreshExpiry = _parseExpiry(data['refreshTokenExpiresAt']);

      if (nextSessionId == null ||
          nextSessionId.isEmpty ||
          nextAccessToken == null ||
          nextAccessToken.isEmpty ||
          nextRefreshToken == null ||
          nextRefreshToken.isEmpty ||
          accessExpiry == null ||
          refreshExpiry == null) {
        return null;
      }

      await _storage.writeSession(
        sessionId: nextSessionId,
        accessToken: nextAccessToken,
        refreshToken: nextRefreshToken,
        accessTokenExpiresAt: accessExpiry,
        refreshTokenExpiresAt: refreshExpiry,
      );
      return nextAccessToken;
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 401 || code == 403) {
        await _storage.clearSession();
      }
      return null;
    } on Object {
      return null;
    }
  }

  static DateTime? _parseExpiry(Object? value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed.toUtc();
      final numVal = num.tryParse(value);
      if (numVal != null) return _fromUnixEpoch(numVal);
    }
    if (value is num) return _fromUnixEpoch(value);
    return null;
  }

  static DateTime _fromUnixEpoch(num value) {
    final milliseconds = value.abs() >= 100000000000
        ? value.round()
        : (value * Duration.millisecondsPerSecond).round();
    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }

  static const _sensitiveKeys = {
    'accesstoken',
    'refreshtoken',
    'password',
    'authorization',
  };

  static void _logRequest(RequestOptions request) {
    if (!kDebugMode) return;

    debugPrint(
      '[API REQUEST] ${request.method} ${request.uri}\n'
      'Payload: ${_redact(request.data)}',
    );
  }

  static void _logResponse(Response<dynamic> response) {
    if (!kDebugMode) return;

    final request = response.requestOptions;
    debugPrint(
      '[API] ${request.method} ${request.uri} '
      '→ ${response.statusCode}\n'
      'Response: ${_redact(response.data)}',
    );
  }

  static void _logError(DioException error) {
    if (!kDebugMode) return;

    final request = error.requestOptions;
    final response = error.response;
    debugPrint(
      '[API ERROR] ${request.method} ${request.uri} '
      '→ ${response?.statusCode ?? 'No response'}\n'
      'Type: ${error.type}\n'
      'Error: ${error.error}\n'
      'Message: ${error.message}\n'
      'Response: ${_redact(response?.data)}',
    );
    debugPrintStack(stackTrace: error.stackTrace);
  }

  static Object? _redact(Object? value) {
    if (value is Map) {
      return Map.fromEntries(
        value.entries.map((entry) {
          final key = entry.key.toString();
          return MapEntry(
            key,
            _sensitiveKeys.contains(key.toLowerCase())
                ? '[REDACTED]'
                : _redact(entry.value),
          );
        }),
      );
    }
    if (value is List) return value.map(_redact).toList();
    return value;
  }
}
