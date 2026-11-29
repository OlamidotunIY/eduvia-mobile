import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class NotificationsRepository {
  Future<Either<Failure, List<AppNotification>>> listNotifications({
    int limit = 20,
    int offset = 0,
  });

  Future<Either<Failure, int>> getUnreadCount();

  Future<Either<Failure, void>> markAsRead({String? notificationId});
}
