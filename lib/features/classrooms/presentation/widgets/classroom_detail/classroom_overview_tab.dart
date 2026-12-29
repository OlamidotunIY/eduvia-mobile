import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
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
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Web-aligned Overview tab for [ClassroomDetailPage]:
/// Upcoming lessons card, Classroom information card, Recent lessons card,
/// and Lesson schedule DataTable with Schedule button on top.
class ClassroomOverviewTab extends StatelessWidget {
  const ClassroomOverviewTab({
    super.key,
    required this.user,
    required this.state,
    required this.canSchedule,
    required this.onSchedule,
    this.onOpenLearnersTab,
  });

  final User user;
  final ClassroomDetailLoaded state;
  final bool canSchedule;
  final VoidCallback onSchedule;
  final VoidCallback? onOpenLearnersTab;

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

    final upcoming = state.lessons
        .where((l) => l.status.isLive || l.status.isScheduled)
        .take(2)
        .toList();
    final recent = state.lessons
        .where((l) => !l.status.isLive && !l.status.isScheduled)
        .take(3)
        .toList();

    final upcomingCard = EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.calendarDays, size: 16, color: pallet.primary),
              const SizedBox(width: 8),
              Text(
                'Upcoming lessons',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Next scheduled sessions for this classroom.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 12),
          if (upcoming.isEmpty)
            EduviaEmptyState(
              compact: true,
              icon: LucideIcons.calendar,
              title: 'No upcoming lessons',
              description: canSchedule
                  ? 'Schedule a lesson to start teaching on the Learning Board.'
                  : 'Scheduled sessions will appear here.',
              actionLabel: canSchedule ? 'Schedule lesson' : null,
              onAction: canSchedule ? onSchedule : null,
            )
          else
            _LessonMiniList(
              lessons: upcoming,
              classroomName: classroom.name,
            ),
        ],
      ),
    );

    final infoCard = EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.info, size: 16, color: pallet.primary),
              const SizedBox(width: 8),
              Text(
                'Classroom information',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Key details about this classroom.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 12),
          EduviaKeyValueCard(
            borderless: true,
            items: [
              EduviaKeyValueItem(
                label: 'Recurrence',
                value: 'Weekly ($days)',
              ),
              EduviaKeyValueItem(label: 'Start time', value: time),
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
            ],
          ),
        ],
      ),
    );

    final recentCard = EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.history, size: 16, color: pallet.primary),
              const SizedBox(width: 8),
              Text(
                'Recent lessons',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Recently held lessons and their status.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            Text(
              'No past lessons recorded yet.',
              style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
            )
          else
            _LessonMiniList(
              lessons: recent,
              classroomName: classroom.name,
            ),
        ],
      ),
    );

    final scheduleTableCard = EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.calendarDays, size: 16, color: pallet.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lesson schedule',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'All scheduled sessions for this classroom.',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (canSchedule)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: onSchedule,
                  icon: const Icon(LucideIcons.plus, size: 14),
                  label: const Text('Schedule'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (state.lessons.isEmpty)
            Text(
              'No lessons scheduled yet.',
              style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
            )
          else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: pallet.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowHeight: 38,
                  dataRowMinHeight: 46,
                  dataRowMaxHeight: 54,
                  horizontalMargin: 12,
                  columnSpacing: 16,
                  headingRowColor: WidgetStatePropertyAll(
                    pallet.muted.withValues(alpha: 0.6),
                  ),
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Topic')),
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Duration')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: state.lessons.take(8).map((lesson) {
                    return DataRow(
                      onSelectChanged: (_) =>
                          context.push(LessonsPaths.detail(lesson.id)),
                      cells: [
                        DataCell(
                          Text(
                            DateFormat('MMM d · h:mm a')
                                .format(lesson.scheduledAt.toLocal()),
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${classroom.name} lesson',
                            style: textTheme.bodySmall,
                          ),
                        ),
                        DataCell(
                          EduviaBadge(
                            label: lesson.isRecurring ? 'Lesson' : 'Extra lesson',
                            variant: EduviaBadgeVariant.secondary,
                            compact: true,
                          ),
                        ),
                        DataCell(
                          Text(
                            '${lesson.durationMins} min',
                            style: textTheme.bodySmall,
                          ),
                        ),
                        DataCell(LessonStatusBadge(status: lesson.status)),
                        DataCell(
                          IconButton(
                            tooltip: 'View lesson',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                context.push(LessonsPaths.detail(lesson.id)),
                            icon: const Icon(LucideIcons.eye, size: 15),
                          ),
                        ),
                      ],
                    );
                  }).toList(growable: false),
                ),
              ),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 24 : 16,
            18,
            isWide ? 24 : 16,
            48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (user.isParent) ...[
                    const EduviaInfoBanner(
                      message:
                          'Parent view: follow upcoming sessions, live status, and lesson outcomes.',
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 15,
                          child: Column(
                            children: [
                              upcomingCard,
                              const SizedBox(height: 16),
                              recentCard,
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(flex: 10, child: infoCard),
                      ],
                    )
                  else ...[
                    upcomingCard,
                    const SizedBox(height: 14),
                    infoCard,
                    const SizedBox(height: 14),
                    recentCard,
                  ],
                  const SizedBox(height: 16),
                  scheduleTableCard,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LessonMiniList extends StatelessWidget {
  const _LessonMiniList({
    required this.lessons,
    required this.classroomName,
  });

  final List<Lesson> lessons;
  final String classroomName;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: pallet.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < lessons.length; i++) ...[
            if (i > 0) Divider(height: 1, color: pallet.border),
            InkWell(
              onTap: () => context.push(LessonsPaths.detail(lessons[i].id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.calendar,
                      size: 16,
                      color: pallet.mutedForeground,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEE, MMM d · h:mm a')
                                .format(lessons[i].scheduledAt.toLocal()),
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$classroomName lesson',
                            style: textTheme.labelSmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    LessonStatusBadge(status: lessons[i].status),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      onPressed: () =>
                          context.push(LessonsPaths.detail(lessons[i].id)),
                      child: const Text('View', style: TextStyle(fontSize: 12)),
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
