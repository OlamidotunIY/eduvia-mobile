import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  ApiClient(SecureStorageService storage)
    : dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {'Content-Type': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          _logRequest(options);
          final token = await storage.readAccessToken();
          if (token != null &&
              token.isNotEmpty &&
              !options.headers.containsKey('Authorization')) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logResponse(response);
          handler.next(response);
        },
        onError: (error, handler) {
          _logError(error);
          handler.next(error);
        },
      ),
    );
  }

  final Dio dio;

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
      'Message: ${error.message}\n'
      'Response: ${_redact(response?.data)}',
    );
    final stackTrace = error.stackTrace;
    if (stackTrace != null) debugPrintStack(stackTrace: stackTrace);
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
