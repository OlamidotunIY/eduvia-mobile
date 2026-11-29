import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/router/paths/assessments_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;

    if (user == null) {
      return const Column(
        children: [
          EduviaHeader(title: 'Home'),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: EduviaEmptyState(
                  icon: Icons.person_outline_rounded,
                  title: 'Signed out',
                  description: 'Sign in to view your schedule and lessons.',
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (orgId == null || orgId.isEmpty) {
      return Column(
        children: [
          _buildHomeHeader(
            context,
            user,
            lessons: const [],
            notifications: const [],
            unreadCount: 0,
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: EduviaEmptyState(
                  icon: Icons.apartment_outlined,
                  title: 'No active workspace',
                  description: user.organizations.isNotEmpty
                      ? 'Choose one of your organizations from the switcher above to load your classrooms and schedule.'
                      : 'Choose or finish setting up an organization on Eduvia Web to sync your classrooms and lessons.',
                  actionLabel: user.organizations.isNotEmpty
                      ? 'Switch workspace'
                      : 'Account overview',
                  onAction: () => user.organizations.isNotEmpty
                      ? _showOrganizationSwitcherSheet(context, user)
                      : context.go(MorePaths.more),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return BlocProvider(
      key: ValueKey('home-org-$orgId'),
      create: (_) => sl<HomeBloc>()..add(HomeLoadRequested(organizationId: orgId)),
      child: _HomeView(user: user, organizationId: orgId),
    );
  }

  static Widget _buildHomeHeader(
    BuildContext context,
    User user, {
    required List<Lesson> lessons,
    required List<AppNotification> notifications,
    required int unreadCount,
    VoidCallback? onMarkAllRead,
    ValueChanged<String>? onMarkOneRead,
  }) {
    final roleLabel = switch (user.role) {
      UserRole.teacher => 'Teacher',
      UserRole.student => 'Student',
      UserRole.parent => 'Parent',
      UserRole.admin => 'Admin',
      UserRole.pending => 'Member',
    };
    final orgName = user.activeOrganizationName;
    final subtitle = (orgName != null && orgName.isNotEmpty)
        ? '$roleLabel · $orgName'
        : roleLabel;

    final sessionAlerts = lessons
        .where((l) => l.status.isLive || l.status.isScheduled)
        .length;
    final badgeCount = unreadCount > 0 ? unreadCount : sessionAlerts;

    return EduviaHeader(
      leading: EduviaProfileHeaderContent(
        name: user.displayName.isEmpty ? user.email : user.displayName,
        subtitle: subtitle,
        subtitleWidget: _OrganizationSwitcherPill(
          organizationName: orgName ?? 'Select workspace',
          roleLabel: user.activeOrganizationRoleName ?? roleLabel,
          hasMultiple: user.organizations.length > 1,
          onTap: () => _showOrganizationSwitcherSheet(context, user),
        ),
        onTap: () => context.go(MorePaths.more),
      ),
      actions: [
        EduviaHeaderIconAction(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          showDot: badgeCount > 0,
          badgeCount: badgeCount,
          onPressed: () => _showNotificationsSheet(
            context,
            user: user,
            lessons: lessons,
            notifications: notifications,
            unreadCount: unreadCount,
            onMarkAllRead: onMarkAllRead,
            onMarkOneRead: onMarkOneRead,
          ),
        ),
      ],
    );
  }

  static void _showOrganizationSwitcherSheet(BuildContext context, User user) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final memberships = user.organizations;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        String? switchingOrgId;
        String? switchError;

        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            Future<void> selectOrg(String organizationId) async {
              if (organizationId == user.activeOrganizationId) {
                Navigator.of(sheetContext).pop();
                return;
              }
              if (!sl.isRegistered<SelectActiveOrganization>()) {
                Navigator.of(sheetContext).pop();
                return;
              }
              setModalState(() {
                switchingOrgId = organizationId;
                switchError = null;
              });
              final result = await sl<SelectActiveOrganization>()(
                organizationId,
              );
              if (!modalContext.mounted) return;
              result.fold(
                (failure) {
                  setModalState(() {
                    switchingOrgId = null;
                    switchError = failure.message;
                  });
                },
                (updatedUser) {
                  context.read<AppUserCubit>().setUser(updatedUser);
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Switched to ${updatedUser.activeOrganizationName ?? 'workspace'}',
                      ),
                    ),
                  );
                },
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Switch workspace',
                          style: textTheme.headlineSmall,
                        ),
                      ),
                      EduviaBadge(
                        label: '${memberships.length} joined',
                        variant: EduviaBadgeVariant.secondary,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select the school or learning organization you want to work in.',
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                  if (switchError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: pallet.destructiveSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        switchError!,
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.destructiveForeground,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (memberships.isEmpty)
                    EduviaCard(
                      tonal: true,
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: pallet.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.apartment_rounded,
                              color: pallet.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.activeOrganizationName ?? 'Active Workspace',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Additional organizations can be joined or created on Eduvia Web.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 340),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: memberships.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final org = memberships[index];
                          final isActive =
                              org.id == user.activeOrganizationId;
                          final isBusy = switchingOrgId == org.id;

                          return EduviaCard(
                            highlighted: isActive,
                            backgroundColor:
                                isActive ? pallet.accent : pallet.card,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            onTap: switchingOrgId != null
                                ? null
                                : () => selectOrg(org.id),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? pallet.primary
                                        : pallet.muted,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    org.name.trim().isNotEmpty
                                        ? org.name.trim()[0].toUpperCase()
                                        : 'E',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: isActive
                                          ? pallet.primaryForeground
                                          : pallet.foreground,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        org.name,
                                        style: textTheme.titleMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${org.role.isEmpty ? 'Member' : org.role}${org.memberCount > 0 ? ' · ${org.memberCount} members' : ''}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: pallet.mutedForeground,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (isBusy)
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: pallet.primary,
                                    ),
                                  )
                                else if (isActive)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 20,
                                    color: pallet.primary,
                                  )
                                else
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                    color: pallet.mutedForeground,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static void _showNotificationsSheet(
    BuildContext context, {
    required User user,
    required List<Lesson> lessons,
    required List<AppNotification> notifications,
    required int unreadCount,
    VoidCallback? onMarkAllRead,
    ValueChanged<String>? onMarkOneRead,
  }) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final activeItems = lessons
        .where((l) => l.status.isLive || l.status.isScheduled)
        .take(5)
        .toList();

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
                  else
                    EduviaBadge(
                      label: notifications.isNotEmpty
                          ? '${notifications.length} recent'
                          : '${activeItems.length} sessions',
                      variant: EduviaBadgeVariant.primarySoft,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Workspace activity, updates, and upcoming session reminders.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              const SizedBox(height: 16),
              if (notifications.isEmpty && activeItems.isEmpty)
                const EduviaEmptyState(
                  compact: true,
                  icon: Icons.notifications_paused_outlined,
                  title: 'You are all caught up',
                  description:
                      'No unread notifications or urgent session reminders right now.',
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      if (notifications.isNotEmpty) ...[
                        for (var i = 0; i < notifications.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          _NotificationItemTile(
                            notification: notifications[i],
                            onTap: () {
                              if (notifications[i].isUnread) {
                                onMarkOneRead?.call(notifications[i].id);
                              }
                            },
                          ),
                        ],
                      ],
                      if (notifications.isNotEmpty && activeItems.isNotEmpty)
                        const SizedBox(height: 18),
                      if (activeItems.isNotEmpty) ...[
                        Text(
                          'UPCOMING & LIVE SESSIONS',
                          style: textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.2,
                            color: pallet.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < activeItems.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          EduviaCard(
                            highlighted: activeItems[i].status.isLive,
                            padding: const EdgeInsets.all(12),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              context.push(
                                activeItems[i].status.isLive
                                    ? LessonsPaths.board(activeItems[i].id)
                                    : LessonsPaths.detail(activeItems[i].id),
                              );
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: activeItems[i].status.isLive
                                        ? pallet.primary.withValues(alpha: 0.14)
                                        : pallet.muted,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    activeItems[i].status.isLive
                                        ? Icons.co_present_rounded
                                        : Icons.event_outlined,
                                    size: 19,
                                    color: activeItems[i].status.isLive
                                        ? pallet.primary
                                        : pallet.mutedForeground,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        LessonDateFormatter.formatDateAndTime(
                                          activeItems[i].scheduledAt,
                                        ),
                                        style: textTheme.titleMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${activeItems[i].durationMins} min · ${activeItems[i].status.isLive ? 'Live now' : 'Scheduled'}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: pallet.mutedForeground,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                LessonStatusBadge(status: activeItems[i].status),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _OrganizationSwitcherPill extends StatelessWidget {
  const _OrganizationSwitcherPill({
    required this.organizationName,
    required this.roleLabel,
    required this.hasMultiple,
    required this.onTap,
  });

  final String organizationName;
  final String roleLabel;
  final bool hasMultiple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'Switch organization workspace: $organizationName',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: pallet.muted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: pallet.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '$organizationName · $roleLabel',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                hasMultiple
                    ? Icons.unfold_more_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: pallet.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class _HomeView extends StatelessWidget {
  const _HomeView({required this.user, required this.organizationId});

  final User user;
  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final bloc = context.read<HomeBloc>();

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final lessons = state is HomeLoaded ? state.lessons : const <Lesson>[];
        final notifications = state is HomeLoaded
            ? state.notifications
            : const <AppNotification>[];
        final unreadCount =
            state is HomeLoaded ? state.unreadNotificationsCount : 0;

        return Column(
          children: [
            HomePage._buildHomeHeader(
              context,
              user,
              lessons: lessons,
              notifications: notifications,
              unreadCount: unreadCount,
              onMarkAllRead: () => bloc.add(const HomeMarkNotificationsRead()),
              onMarkOneRead: (id) =>
                  bloc.add(HomeMarkNotificationsRead(notificationId: id)),
            ),
            Expanded(
              child: RefreshIndicator(
                color: pallet.primary,
                onRefresh: () async {
                  bloc.add(HomeLoadRequested(organizationId: organizationId));
                  await bloc.stream.firstWhere(
                    (next) => next is HomeLoaded || next is HomeFailure,
                  );
                },
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: switch (state) {
                      HomeInitial() || HomeLoading() => const SingleChildScrollView(
                        key: ValueKey('home-loading'),
                        physics: AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
                        child: HomeSkeletonView(),
                      ),
                      HomeFailure(:final message) => SingleChildScrollView(
                        key: const ValueKey('home-error'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                        child: EduviaErrorState(
                          message: message,
                          onRetry: () => bloc.add(
                            HomeLoadRequested(organizationId: organizationId),
                          ),
                        ),
                      ),
                      HomeLoaded() => _HomeLoadedBody(
                        key: const ValueKey('home-loaded'),
                        user: user,
                        state: state,
                        pallet: pallet,
                        textTheme: textTheme,
                      ),
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _HomeScheduleTab { upcoming, recent }

class _HomeLoadedBody extends StatefulWidget {
  const _HomeLoadedBody({
    super.key,
    required this.user,
    required this.state,
    required this.pallet,
    required this.textTheme,
  });

  final User user;
  final HomeLoaded state;
  final AppPallet pallet;
  final TextTheme textTheme;

  @override
  State<_HomeLoadedBody> createState() => _HomeLoadedBodyState();
}

class _HomeLoadedBodyState extends State<_HomeLoadedBody> {
  _HomeScheduleTab _scheduleTab = _HomeScheduleTab.upcoming;

  @override
  Widget build(BuildContext context) {
    final pallet = widget.pallet;
    final textTheme = widget.textTheme;
    final user = widget.user;
    final state = widget.state;

    final live = state.liveLessons;
    final upcoming = state.upcomingLessons;
    final recent = state.recentLessons;
    final activeClassrooms = state.classrooms
        .where((c) => c.isActive)
        .take(5)
        .toList();

    final primaryLesson = live.isNotEmpty
        ? live.first
        : (upcoming.isNotEmpty ? upcoming.first : null);
    final upcomingTabList = live.isNotEmpty
        ? upcoming.take(5).toList()
        : upcoming.skip(1).take(5).toList();
    final selectedTabLessons = _scheduleTab == _HomeScheduleTab.upcoming
        ? upcomingTabList
        : recent;

    final divider = Divider(
      height: 32,
      thickness: 0.7,
      color: pallet.border.withValues(alpha: 0.6),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
      children: [
        // 1. Spotlight schedule card — borderless & paddingless blending with background
        if (primaryLesson != null) ...[
          _SpotlightLessonCard(
            lesson: primaryLesson,
            isTeacher: user.isTeacher,
          ),
          divider,
        ],

        // 2. Quick Actions Bar
        EduviaSectionHeader(
          title: 'Workspace Tools',
          subtitle: user.activeOrganizationName ?? 'Quick access across Eduvia',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Icons.school_outlined,
                label: user.isStudent
                    ? 'Learning'
                    : user.isParent
                    ? 'Children'
                    : 'Classrooms',
                onTap: () => context.go(ClassroomsPaths.classrooms),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.assignment_outlined,
                label: user.isParent ? 'Reports' : 'Assessments',
                onTap: () => context.go(AssessmentsPaths.assessments),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.insights_rounded,
                label: 'Progress',
                onTap: () => context.go(ProgressPaths.progress),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        // 3. Summary KPIs
        Row(
          children: [
            Expanded(
              child: EduviaStatTile(
                icon: Icons.sensors_rounded,
                label: 'Live',
                value: '${live.length}',
                highlighted: live.isNotEmpty,
                onTap: () => context.go(ClassroomsPaths.classrooms),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: EduviaStatTile(
                icon: Icons.event_outlined,
                label: 'Upcoming',
                value: '${upcoming.length}',
                onTap: () => setState(
                  () => _scheduleTab = _HomeScheduleTab.upcoming,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: EduviaStatTile(
                icon: Icons.layers_outlined,
                label: state.classrooms.isNotEmpty ? 'Classes' : 'Recent',
                value: state.classrooms.isNotEmpty
                    ? '${state.classrooms.length}'
                    : '${recent.length}',
                onTap: () => context.go(ClassroomsPaths.classrooms),
              ),
            ),
          ],
        ),

        // 4. Active Classrooms quick strip (when loaded)
        if (activeClassrooms.isNotEmpty) ...[
          const SizedBox(height: 26),
          EduviaSectionHeader(
            title: 'Active Classrooms',
            subtitle: 'Jump straight into a classroom schedule',
            actionLabel: 'View all',
            onAction: () => context.go(ClassroomsPaths.classrooms),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < activeClassrooms.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  SizedBox(
                    width: 210,
                    child: _HomeClassroomMiniCard(
                      classroom: activeClassrooms[i],
                      onTap: () => context.push(
                        ClassroomsPaths.detail(activeClassrooms[i].id),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],

        if (primaryLesson == null &&
            upcomingTabList.isEmpty &&
            recent.isEmpty) ...[
          const SizedBox(height: 24),
          EduviaEmptyState(
            icon: Icons.calendar_today_outlined,
            title: 'Your calendar is clear',
            description: user.isTeacher
                ? 'Open any classroom to schedule your next live lesson.'
                : 'No upcoming lessons are scheduled yet. Open Classrooms to check recent boards.',
            actionLabel: 'Open Classrooms',
            onAction: () => context.go(ClassroomsPaths.classrooms),
          ),
        ] else ...[
          // 5. Tabbed Schedule Feed (last section on Home): borderless cards
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: pallet.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pallet.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ScheduleTabButton(
                    label: 'Upcoming Next (${upcomingTabList.length})',
                    selected: _scheduleTab == _HomeScheduleTab.upcoming,
                    onTap: () => setState(
                      () => _scheduleTab = _HomeScheduleTab.upcoming,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _ScheduleTabButton(
                    label: 'Recent Sessions (${recent.length})',
                    selected: _scheduleTab == _HomeScheduleTab.recent,
                    onTap: () => setState(
                      () => _scheduleTab = _HomeScheduleTab.recent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          EduviaStateTransition(
            child: selectedTabLessons.isEmpty
                ? Padding(
                    key: ValueKey('empty-$_scheduleTab'),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _scheduleTab == _HomeScheduleTab.upcoming
                          ? 'No additional upcoming sessions scheduled yet.'
                          : 'No completed or recent sessions recorded yet.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    key: ValueKey('list-$_scheduleTab'),
                    children: [
                      for (var i = 0; i < selectedTabLessons.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 24,
                            thickness: 0.7,
                            color: pallet.border.withValues(alpha: 0.6),
                          ),
                        LessonCard(
                          lesson: selectedTabLessons[i],
                          borderless: true,
                          onTap: () => context.push(
                            LessonsPaths.detail(selectedTabLessons[i].id),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      radius: 14,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: pallet.primary),
            const SizedBox(height: 6),
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeClassroomMiniCard extends StatelessWidget {
  const _HomeClassroomMiniCard({
    required this.classroom,
    required this.onTap,
  });

  final Classroom classroom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );

    return EduviaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  classroom.name,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: pallet.mutedForeground,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$days · $time',
            style: textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${classroom.lessonDurationMins} min session',
            style: textTheme.bodySmall?.copyWith(
              color: pallet.primary,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleTabButton extends StatelessWidget {
  const _ScheduleTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? pallet.primary : AppPallet.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? pallet.primaryForeground : pallet.mutedForeground,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightLessonCard extends StatelessWidget {
  const _SpotlightLessonCard({required this.lesson, required this.isTeacher});

  final Lesson lesson;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final isLive = lesson.status.isLive;
    final when = LessonDateFormatter.formatDateAndTime(lesson.scheduledAt);
    final subtitle = isLive
        ? (isTeacher
              ? 'Session is active — students are ready on the board.'
              : 'Your teacher has opened the live classroom.')
        : 'Next scheduled lesson';

    return EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LessonStatusBadge(status: lesson.status),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pallet.muted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${lesson.durationMins} min',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: isLive ? pallet.primary : pallet.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isLive ? 'Classroom Live Now' : when,
            style: textTheme.headlineMedium,
          ),
          if (isLive) ...[
            const SizedBox(height: 4),
            Text(
              '$when · ${lesson.durationMins} min',
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: EduviaButton(
                  label: isLive ? 'Enter Live Board' : 'Open Lesson',
                  icon: isLive
                      ? Icons.co_present_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: () => context.push(
                    isLive
                        ? LessonsPaths.board(lesson.id)
                        : LessonsPaths.detail(lesson.id),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              EduviaButton(
                label: 'Details',
                variant: EduviaButtonVariant.outline,
                fullWidth: false,
                onPressed: () => context.push(LessonsPaths.detail(lesson.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
