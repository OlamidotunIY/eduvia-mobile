import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/notifications/data/models/app_notification_model.dart';

class NotificationsRemoteDataSource {
  const NotificationsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<AppNotificationModel>> listNotifications({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/notifications',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      final items = response.data ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(AppNotificationModel.fromJson)
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/notifications/count',
      );
      final count = response.data?['unreadCount'];
      return count is num ? count.toInt() : 0;
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> markAsRead({String? notificationId}) async {
    try {
      await _client.dio.post<void>(
        '/notifications/mark-read',
        data: notificationId != null ? {'notificationId': notificationId} : {},
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
