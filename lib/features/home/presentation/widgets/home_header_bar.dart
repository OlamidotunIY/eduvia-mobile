import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_notifications_sheet.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/router/paths/command_center_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Top header bar for [HomePage] with profile tap, workspace switcher pill,
/// and notification drawer trigger.
class HomeHeaderBar extends StatelessWidget {
  const HomeHeaderBar({
    super.key,
    required this.user,
    this.lessons = const [],
    this.notifications = const [],
    this.unreadCount = 0,
    this.onMarkAllRead,
    this.onMarkOneRead,
  });

  final User user;
  final List<Lesson> lessons;
  final List<AppNotification> notifications;
  final int unreadCount;
  final VoidCallback? onMarkAllRead;
  final ValueChanged<String>? onMarkOneRead;

  @override
  Widget build(BuildContext context) {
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
        subtitleWidget: OrganizationSwitcherPill(
          organizationName: orgName ?? 'Select workspace',
          roleLabel: user.activeOrganizationRoleName ?? roleLabel,
          hasMultiple: user.organizations.length > 1,
          onTap: () => showOrganizationSwitcherSheet(context, user),
        ),
        onTap: () => context.go(MorePaths.more),
      ),
      actions: [
        if (user.isTeacher || user.isAdmin)
          EduviaHeaderIconAction(
            icon: Icons.auto_awesome_rounded,
            tooltip: 'Command Center',
            onPressed: () => context.push(CommandCenterPaths.commandCenter),
          ),
        if (AppWorkspaceModeCubit.canAccessMarketplace(user))
          EduviaHeaderIconAction(
            icon: Icons.storefront_outlined,
            tooltip: 'Marketplace Mode',
            onPressed: () {
              try {
                context.read<AppWorkspaceModeCubit>().switchToMarketplace();
              } on Object {
                // Ignore in isolated widget tests without AppWorkspaceModeCubit.
              }
            },
          ),
        EduviaHeaderIconAction(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          showDot: badgeCount > 0,
          badgeCount: badgeCount,
          onPressed: () => showHomeNotificationsSheet(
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
}

/// Interactive pill displaying the active organization & role.
class OrganizationSwitcherPill extends StatelessWidget {
  const OrganizationSwitcherPill({
    super.key,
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

/// Modal bottom sheet allowing the user to switch active organization workspace.
void showOrganizationSwitcherSheet(BuildContext context, User user) {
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
            final result = await sl<SelectActiveOrganization>()(organizationId);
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
                                user.activeOrganizationName ??
                                    'Active Workspace',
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
                        final isActive = org.id == user.activeOrganizationId;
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
                                  color:
                                      isActive ? pallet.primary : pallet.muted,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
