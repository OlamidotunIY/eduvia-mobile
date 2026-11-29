import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:fpdart/fpdart.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<AppNotification>>> listNotifications({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      return right(
        await _remote.listNotifications(limit: limit, offset: offset),
      );
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      return right(await _remote.getUnreadCount());
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead({String? notificationId}) async {
    try {
      await _remote.markAsRead(notificationId: notificationId);
      return right(null);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }
}
