import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/router/paths/calendar_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/messages_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Tablet-only (~25–30% width) Home sidebar showing at-a-glance KPIs,
/// RBAC-filtered workspace quick actions, and active classrooms so the main
/// pane can focus cleanly on spotlight lessons and the schedule feed.
class HomeTabletSidebar extends StatelessWidget {
  const HomeTabletSidebar({
    super.key,
    required this.user,
    required this.state,
    required this.activeClassrooms,
    required this.onFocusUpcoming,
  });

  final User user;
  final HomeLoaded state;
  final List<Classroom> activeClassrooms;
  final VoidCallback onFocusUpcoming;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final rbac = context.watchRbac();

    final liveCount = state.liveLessons.length;
    final upcomingCount = state.upcomingLessons.length;
    final classCount = state.classrooms.isNotEmpty
        ? state.classrooms.length
        : state.recentLessons.length;

    final canViewClassrooms = rbac.canView(AppFeature.teachingClassrooms);
    final canViewCalendar = rbac.canView(AppFeature.teachingLessons);
    final canViewMessages = rbac.canView(AppFeature.communicationMessages);

    return ColoredBox(
      color: pallet.card.withValues(alpha: 0.45),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: [
          const EduviaSectionHeader(
            title: 'At a glance',
            subtitle: 'Live activity & schedule counts',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: EduviaStatTile(
                  icon: Icons.sensors_rounded,
                  label: 'Live',
                  value: '$liveCount',
                  highlighted: liveCount > 0,
                  onTap: canViewClassrooms
                      ? () => context.go(ClassroomsPaths.classrooms)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: EduviaStatTile(
                  icon: Icons.event_outlined,
                  label: 'Upcoming',
                  value: '$upcomingCount',
                  onTap: onFocusUpcoming,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          EduviaStatTile(
            icon: Icons.layers_outlined,
            label: state.classrooms.isNotEmpty ? 'Active classes' : 'Recent',
            value: '$classCount',
            onTap: canViewClassrooms
                ? () => context.go(ClassroomsPaths.classrooms)
                : null,
          ),

          if (canViewClassrooms || canViewCalendar || canViewMessages) ...[
            const SizedBox(height: 24),
            EduviaSectionHeader(
              title: 'Workspace Tools',
              subtitle: user.activeOrganizationName ?? 'Quick access',
            ),
            const SizedBox(height: 10),
            EduviaGroupedCard(
              borderless: true,
              children: [
                if (canViewClassrooms)
                  _SidebarQuickToolRow(
                    icon: Icons.school_outlined,
                    label: user.isStudent
                        ? 'Learning'
                        : user.isParent
                            ? 'Children'
                            : 'Classrooms',
                    onTap: () => context.go(ClassroomsPaths.classrooms),
                  ),
                if (canViewCalendar)
                  _SidebarQuickToolRow(
                    icon: Icons.calendar_month_outlined,
                    label: 'Calendar',
                    onTap: () => context.go(CalendarPaths.calendar),
                  ),
                if (canViewMessages)
                  _SidebarQuickToolRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Messages',
                    onTap: () => context.go(MessagesPaths.messages),
                  ),
              ],
            ),
          ],

          if (canViewClassrooms && activeClassrooms.isNotEmpty) ...[
            const SizedBox(height: 24),
            EduviaSectionHeader(
              title: 'Active Classrooms',
              actionLabel: 'View all',
              onAction: () => context.go(ClassroomsPaths.classrooms),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < activeClassrooms.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _SidebarClassroomTile(
                classroom: activeClassrooms[i],
                pallet: pallet,
                textTheme: textTheme,
                onTap: () => context.push(
                  ClassroomsPaths.detail(activeClassrooms[i].id),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SidebarQuickToolRow extends StatelessWidget {
  const _SidebarQuickToolRow({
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

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: pallet.muted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: pallet.foreground),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: pallet.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarClassroomTile extends StatelessWidget {
  const _SidebarClassroomTile({
    required this.classroom,
    required this.pallet,
    required this.textTheme,
    required this.onTap,
  });

  final Classroom classroom;
  final AppPallet pallet;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );

    return EduviaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  classroom.name,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '$days · $time',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                    fontSize: 11.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 12,
            color: pallet.mutedForeground,
          ),
        ],
      ),
    );
  }
}
