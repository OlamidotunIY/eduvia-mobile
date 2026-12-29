/// Purpose: Web-parity Overview tab for ClassroomDetailPage (2x2 grid: Upcoming lessons, Classroom information, Recent lessons with centered empty state, and Learners panel beside it).
/// Responsibilities: Presents summary cards matching eduvia-web's Overview layout without duplicating the Lesson schedule table (moved exclusively to the Lessons tab).
/// Non-responsibilities: Does not mutate lessons or learners; delegates navigation and actions upward.
/// Collaborators: ClassroomDetailPage, EduviaCard, EduviaEmptyState, LessonStatusBadge, EduviaKeyValueCard.
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ClassroomOverviewTab extends StatelessWidget {
  const ClassroomOverviewTab({
    super.key,
    required this.user,
    required this.state,
    required this.canSchedule,
    required this.onSchedule,
    this.onOpenLearnersTab,
    this.teacherName,
  });

  final User user;
  final ClassroomDetailLoaded state;
  final bool canSchedule;
  final VoidCallback onSchedule;
  final VoidCallback? onOpenLearnersTab;
  final String? teacherName;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final classroom = state.classroom;
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );
    final activeLearners = state.students.where((s) => s.isActive).toList();
    final now = DateTime.now();

    final upcoming = state.lessons
        .where((l) => l.isCurrentlyLiveNow(now: now) || l.status.isScheduled || (l.status.isLive && !l.isCurrentlyLiveNow(now: now)))
        .take(3)
        .toList();
    final recent = state.lessons
        .where((l) => l.status.isEnded || l.status.isCancelledOrNoShow)
        .take(3)
        .toList();

    final resolvedTeacher = teacherName?.trim().isNotEmpty == true
        ? teacherName!.trim()
        : (classroom.primaryTeacherId == user.id
              ? '${user.firstName} ${user.lastName}'.trim()
              : (classroom.primaryTeacherId.isEmpty ? 'Unassigned' : 'Assigned teacher'));

    final upcomingCard = _OverviewCardShell(
      icon: LucideIcons.calendarDays,
      title: 'Upcoming lessons',
      subtitle: 'Next scheduled sessions for this classroom.',
      child: upcoming.isEmpty
          ? _CenteredOverviewEmpty(
              icon: LucideIcons.calendarDays,
              title: 'No upcoming lessons yet',
              description:
                  'Scheduled lessons will be shown here as soon as they are available.',
              actionLabel: canSchedule ? 'Schedule lesson' : null,
              onAction: canSchedule ? onSchedule : null,
            )
          : _LessonMiniList(lessons: upcoming, now: now),
    );

    final infoCard = _OverviewCardShell(
      icon: LucideIcons.info,
      title: 'Classroom information',
      subtitle: 'Key details about this classroom.',
      child: EduviaKeyValueCard(
        borderless: true,
        items: [
          EduviaKeyValueItem(
            label: 'Recurrence',
            value: 'Weekly ($days)',
          ),
          EduviaKeyValueItem(
            label: 'Start time',
            value: time,
          ),
          EduviaKeyValueItem(
            label: 'Timezone',
            value: classroom.recurrence.timezone,
          ),
          EduviaKeyValueItem(
            label: 'Duration',
            value: '${classroom.lessonDurationMins} minutes',
          ),
          EduviaKeyValueItem(
            label: 'Capacity',
            value: classroom.maxStudents != null
                ? '${classroom.maxStudents} learners'
                : '${activeLearners.length} learners',
          ),
          EduviaKeyValueItem(
            label: 'Primary teacher',
            value: resolvedTeacher,
          ),
        ],
      ),
    );

    final recentCard = _OverviewCardShell(
      icon: LucideIcons.history,
      title: 'Recent lessons',
      subtitle: 'Recently held lessons and their status.',
      child: recent.isEmpty
          ? const _CenteredOverviewEmpty(
              icon: LucideIcons.history,
              title: 'No recent lessons yet',
              description:
                  'Recently held lessons will be shown here as soon as they are available.',
            )
          : _LessonMiniList(lessons: recent, now: now),
    );

    final learnersCard = _OverviewCardShell(
      icon: LucideIcons.users,
      title: 'Learners',
      subtitle: 'Enrolled learners in this classroom.',
      trailing: onOpenLearnersTab != null
          ? OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              onPressed: onOpenLearnersTab,
              icon: const Icon(LucideIcons.arrowRight, size: 13),
              label: const Text('Manage learners'),
            )
          : null,
      child: activeLearners.isEmpty
          ? _CenteredOverviewEmpty(
              icon: LucideIcons.users,
              title: 'No learners enrolled',
              description:
                  'Add learners when you are ready to build this classroom roster.',
              actionLabel: onOpenLearnersTab != null ? 'Add learner' : null,
              onAction: onOpenLearnersTab,
            )
          : Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: pallet.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < activeLearners.take(4).length; i++) ...[
                    if (i > 0) Divider(height: 1, color: pallet.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: pallet.primary.withValues(alpha: 0.14),
                            child: Text(
                              activeLearners[i].displayName.isNotEmpty
                                  ? activeLearners[i].displayName[0].toUpperCase()
                                  : 'L',
                              style: textTheme.labelSmall?.copyWith(
                                color: pallet.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activeLearners[i].displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Learner',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTwoCol = constraints.maxWidth >= 760;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isTwoCol ? 20 : 16,
            16,
            isTwoCol ? 20 : 16,
            40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (user.isParent) ...[
                const EduviaInfoBanner(
                  message:
                      'Read-only overview of your child\'s classroom schedule.',
                ),
                const SizedBox(height: 14),
              ],
              if (isTwoCol) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: upcomingCard),
                      const SizedBox(width: 16),
                      Expanded(child: infoCard),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: recentCard),
                      const SizedBox(width: 16),
                      Expanded(child: learnersCard),
                    ],
                  ),
                ),
              ] else ...[
                upcomingCard,
                const SizedBox(height: 14),
                infoCard,
                const SizedBox(height: 14),
                recentCard,
                const SizedBox(height: 14),
                learnersCard,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OverviewCardShell extends StatelessWidget {
  const _OverviewCardShell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 17, color: pallet.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _CenteredOverviewEmpty extends StatelessWidget {
  const _CenteredOverviewEmpty({
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 168),
      child: Center(
        child: EduviaEmptyState(
          compact: true,
          icon: icon,
          title: title,
          description: description,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      ),
    );
  }
}

class _LessonMiniList extends StatelessWidget {
  const _LessonMiniList({required this.lessons, required this.now});

  final List<Lesson> lessons;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: pallet.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < lessons.length; i++) ...[
            if (i > 0) Divider(height: 1, color: pallet.border),
            InkWell(
              onTap: () => context.push(LessonsPaths.detail(lessons[i].id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.calendarDays,
                      size: 15,
                      color: pallet.mutedForeground,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        LessonDateFormatter.formatDateAndTime(
                          lessons[i].scheduledAt,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    LessonStatusBadge(
                      status: lessons[i].isCurrentlyLiveNow(now: now)
                          ? lessons[i].status
                          : (lessons[i].status.isLive
                                ? LessonStatus.scheduled
                                : lessons[i].status),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
