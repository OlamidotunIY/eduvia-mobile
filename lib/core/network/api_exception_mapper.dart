import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';

ServerException mapDioException(DioException error) {
  final responseData = error.response?.data;
  if (responseData is Map) {
    final nestedError = responseData['error'];
    final nestedMap = nestedError is Map ? nestedError : null;
    final code =
        nestedMap?['code'] as String? ?? responseData['errorCode'] as String?;
    final rawMessage = nestedMap?['message'] ?? responseData['message'];
    final message = switch (rawMessage) {
      String() when rawMessage.isNotEmpty => rawMessage,
      List() => rawMessage.whereType<String>().join(', '),
      _ => null,
    };

    return ServerException(
      message != null && message.isNotEmpty
          ? message
          : 'The request could not be completed.',
      statusCode: error.response?.statusCode,
      code: code,
    );
  }

  return ServerException(
    error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.connectionTimeout
        ? 'Unable to connect to Eduvia. Check your internet connection.'
        : 'The request could not be completed.',
    statusCode: error.response?.statusCode,
  );
}
