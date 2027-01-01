import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Opens the notifications bottom sheet from the Home header displaying ONLY
/// real persisted notifications.
void showHomeNotificationsSheet(
  BuildContext context, {
  required User user,
  required List<AppNotification> notifications,
  required int unreadCount,
  VoidCallback? onMarkAllRead,
  ValueChanged<String>? onMarkOneRead,
}) {
  final pallet = context.pallet;
  final textTheme = Theme.of(context).textTheme;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Notifications', style: textTheme.headlineSmall),
                ),
                if (unreadCount > 0 && onMarkAllRead != null)
                  TextButton(
                    onPressed: () {
                      onMarkAllRead();
                      Navigator.of(sheetContext).pop();
                    },
                    child: const Text('Mark all read'),
                  )
                else if (notifications.isNotEmpty)
                  EduviaBadge(
                    label: '${notifications.length} recent',
                    variant: EduviaBadgeVariant.primarySoft,
                    compact: true,
                  ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.push(HomePaths.notifications);
                  },
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Invitations, messages, and real-time workspace notifications.',
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
            const SizedBox(height: 16),
            if (notifications.isEmpty)
              const EduviaEmptyState(
                compact: true,
                icon: Icons.notifications_paused_outlined,
                title: 'You are all caught up',
                description:
                    'No notifications yet. Invitations, messages, and workspace updates will appear here.',
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: notifications.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final notification = notifications[index];
                    return _NotificationItemTile(
                      notification: notification,
                      onTap: () {
                        if (notification.isUnread) {
                          onMarkOneRead?.call(notification.id);
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _NotificationItemTile extends StatelessWidget {
  const _NotificationItemTile({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final unread = notification.isUnread;

    return EduviaCard(
      highlighted: unread,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: unread ? pallet.accent : pallet.muted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              unread
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              size: 17,
              color: unread ? pallet.primary : pallet.mutedForeground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(
                          color: pallet.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                if (notification.body != null &&
                    notification.body!.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    notification.body!,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  LessonDateFormatter.formatDateAndTime(notification.createdAt),
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
