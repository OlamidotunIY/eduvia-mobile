class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;
}
