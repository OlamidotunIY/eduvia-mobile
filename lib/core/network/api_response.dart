class ApiResponse<T> {
  const ApiResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  final bool status;
  final String message;
  final T? data;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromData,
  ) {
    final rawData = json['data'];
    return ApiResponse(
      status: json['status'] == true,
      message: json['message'] as String? ?? '',
      data: rawData == null ? null : fromData(rawData),
    );
  }
}
