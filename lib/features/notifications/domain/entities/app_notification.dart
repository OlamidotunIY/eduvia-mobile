class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    this.body,
    this.status = 'delivered',
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String? body;
  final String status;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isUnread => readAt == null && status.toLowerCase() != 'read';
}
