import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.type,
    required super.title,
    super.body,
    super.status,
    super.readAt,
    required super.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final readAtRaw = json['readAt'] as String?;
    final createdAtRaw = json['createdAt'] as String?;

    return AppNotificationModel(
      id: json['id']?.toString() ?? '',
      type: json['type'] as String? ?? 'system',
      title: json['title'] as String? ?? 'Notification',
      body: json['body'] as String?,
      status: json['status'] as String? ?? 'delivered',
      readAt: readAtRaw != null ? DateTime.tryParse(readAtRaw) : null,
      createdAt: createdAtRaw != null
          ? (DateTime.tryParse(createdAtRaw) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
