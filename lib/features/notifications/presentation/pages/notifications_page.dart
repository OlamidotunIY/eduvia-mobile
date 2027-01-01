import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_filter_chip.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Full-screen or tab notifications feed.
///
/// When [standalone] is `true` (e.g. pushed at `/notifications` from Dashboard
/// Mode or Profile Settings), renders with a Scaffold, back button, and no
/// bottom navigation bar.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    this.bloc,
    this.standalone = false,
  });

  final NotificationsBloc? bloc;
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final content = _NotificationsView(standalone: standalone);
    final provided = bloc;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: content,
      );
    }
    return BlocProvider(
      key: ValueKey('notifications-org-${orgId ?? 'none'}'),
      create: (_) =>
          sl<NotificationsBloc>()..add(const NotificationsLoadRequested()),
      child: content,
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView({required this.standalone});

  final bool standalone;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        final unreadCount = state is NotificationsLoaded ? state.unreadCount : 0;

        final body = Column(
          children: [
            EduviaHeader(
              title: 'Notifications',
              subtitle: 'Application updates, invitations & workspace alerts',
              showBackButton: standalone,
              actions: [
                if (unreadCount > 0)
                  TextButton(
                    onPressed: () => context.read<NotificationsBloc>().add(
                      const NotificationsMarkAllReadRequested(),
                    ),
                    child: const Text('Mark all read'),
                  ),
              ],
            ),
            Expanded(
              child: switch (state) {
                NotificationsLoading() => const Loader(
                  message: 'Loading notifications…',
                ),
                NotificationsFailure(:final message) => Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: EduviaErrorState(
                      message: message,
                      onRetry: () => context.read<NotificationsBloc>().add(
                        const NotificationsLoadRequested(),
                      ),
                    ),
                  ),
                ),
                NotificationsLoaded() => _buildLoaded(context, state),
              },
            ),
          ],
        );

        return standalone ? Scaffold(body: body) : body;
      },
    );
  }

  Widget _buildLoaded(BuildContext context, NotificationsLoaded state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<NotificationsBloc>().add(
          const NotificationsLoadRequested(),
        );
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              EduviaFilterChip(
                label: 'All',
                selected: !state.unreadOnly,
                onTap: () => context.read<NotificationsBloc>().add(
                  const NotificationsFilterChanged(unreadOnly: false),
                ),
              ),
              EduviaFilterChip(
                label: state.unreadCount > 0
                    ? 'Unread (${state.unreadCount})'
                    : 'Unread',
                selected: state.unreadOnly,
                onTap: () => context.read<NotificationsBloc>().add(
                  const NotificationsFilterChanged(unreadOnly: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.filteredItems.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: EduviaEmptyState(
                icon: Icons.notifications_none_rounded,
                title: state.unreadOnly
                    ? 'No unread notifications'
                    : 'You are all caught up',
                description: state.unreadOnly
                    ? 'Everything in your inbox has been reviewed.'
                    : 'Application updates, invitations, and academy alerts will appear here.',
                actionLabel: state.unreadOnly ? 'Show all' : null,
                onAction: state.unreadOnly
                    ? () => context.read<NotificationsBloc>().add(
                        const NotificationsFilterChanged(unreadOnly: false),
                      )
                    : null,
              ),
            )
          else
            for (final item in state.filteredItems) ...[
              _NotificationTile(
                notification: item,
                onTap: () {
                  if (item.isUnread) {
                    context.read<NotificationsBloc>().add(
                      NotificationsMarkOneReadRequested(item.id),
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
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
    final timestamp = DateFormat('MMM d · HH:mm').format(
      notification.createdAt.toLocal(),
    );

    return EduviaCard(
      highlighted: unread,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: unread ? pallet.accent : pallet.muted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              unread
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              size: 18,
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
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (unread) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: pallet.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                if (notification.body != null &&
                    notification.body!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    notification.body!.trim(),
                    style: textTheme.bodyMedium?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  timestamp,
                  style: textTheme.bodySmall?.copyWith(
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
