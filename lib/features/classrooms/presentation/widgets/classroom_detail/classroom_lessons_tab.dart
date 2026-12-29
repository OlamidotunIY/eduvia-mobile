/// Purpose: Web-parity Lessons tab inside ClassroomDetailPage backed by EduviaDataTable.
/// Responsibilities: Filters lessons by lifecycle bucket, shows paginated full-width table, and offers Schedule Lesson action for staff.
/// Non-responsibilities: Does not mutate lessons or schedule state directly.
/// Collaborators: EduviaDataTable, LessonStatusBadge, LessonDateFormatter, ClassroomDetailPage.
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/index.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ClassroomLessonFilter { all, live, upcoming, past }

class ClassroomLessonsTab extends StatelessWidget {
  const ClassroomLessonsTab({
    super.key,
    required this.lessons,
    required this.filter,
    required this.canSchedule,
    required this.onSchedule,
    required this.onFilterChanged,
    required this.onLessonTap,
  });

  final List<Lesson> lessons;
  final ClassroomLessonFilter filter;
  final bool canSchedule;
  final VoidCallback onSchedule;
  final ValueChanged<ClassroomLessonFilter> onFilterChanged;
  final ValueChanged<Lesson> onLessonTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();

    bool matchesFilter(Lesson lesson, ClassroomLessonFilter item) {
      return switch (item) {
        ClassroomLessonFilter.all => true,
        ClassroomLessonFilter.live => lesson.isCurrentlyLiveNow(now: now),
        ClassroomLessonFilter.upcoming =>
          lesson.status.isScheduled ||
              (lesson.status.isLive && !lesson.isCurrentlyLiveNow(now: now)) ||
              lesson.scheduledAt.isAfter(now),
        ClassroomLessonFilter.past =>
          lesson.status.isEnded ||
              lesson.status.isCancelledOrNoShow ||
              (lesson.endsAt.isBefore(now) && !lesson.isCurrentlyLiveNow(now: now)),
      };
    }

    final filtered = lessons
        .where((l) => matchesFilter(l, filter))
        .toList(growable: false);

    final columns = <EduviaDataTableColumn<Lesson>>[
      EduviaDataTableColumn<Lesson>(
        id: 'date',
        label: 'Date',
        minWidth: 190,
        flex: 3,
        canHide: false,
        cellBuilder: (_, lesson) => Text(
          LessonDateFormatter.formatDateAndTime(lesson.scheduledAt),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: pallet.foreground,
          ),
        ),
      ),
      EduviaDataTableColumn<Lesson>(
        id: 'type',
        label: 'Type',
        minWidth: 110,
        flex: 1,
        cellBuilder: (_, lesson) => Text(
          lesson.origin == 'ONE_OFF' ? 'Extra lesson' : 'Lesson',
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<Lesson>(
        id: 'duration',
        label: 'Duration',
        minWidth: 85,
        flex: 1,
        cellBuilder: (_, lesson) => Text(
          '${lesson.durationMins} min',
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<Lesson>(
        id: 'status',
        label: 'Status',
        minWidth: 115,
        flex: 1,
        cellBuilder: (_, lesson) => LessonStatusBadge(
          status: lesson.isCurrentlyLiveNow(now: now)
              ? lesson.status
              : (lesson.status.isLive ? LessonStatus.scheduled : lesson.status),
        ),
      ),
      EduviaDataTableColumn<Lesson>(
        id: 'actions',
        label: '',
        minWidth: 44,
        flex: 0,
        canHide: false,
        alignment: Alignment.centerRight,
        cellBuilder: (_, lesson) => Icon(
          LucideIcons.eye,
          size: 16,
          color: pallet.mutedForeground,
        ),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EduviaDataTable<Lesson>(
            columns: columns,
            items: filtered,
            onRowTap: onLessonTap,
            filterSlot: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: EduviaChipGroup<ClassroomLessonFilter>(
                selectedValue: filter,
                onSelected: onFilterChanged,
                options: ClassroomLessonFilter.values
                    .map(
                      (item) => EduviaChipOption(
                        value: item,
                        label: switch (item) {
                          ClassroomLessonFilter.all => 'All (${lessons.length})',
                          ClassroomLessonFilter.live =>
                            'Live (${lessons.where((l) => matchesFilter(l, ClassroomLessonFilter.live)).length})',
                          ClassroomLessonFilter.upcoming =>
                            'Upcoming (${lessons.where((l) => matchesFilter(l, ClassroomLessonFilter.upcoming)).length})',
                          ClassroomLessonFilter.past =>
                            'Past (${lessons.where((l) => matchesFilter(l, ClassroomLessonFilter.past)).length})',
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            toolbarActions: canSchedule
                ? FilledButton.icon(
                    onPressed: onSchedule,
                    icon: const Icon(LucideIcons.calendarPlus, size: 15),
                    label: const Text('Schedule lesson'),
                  )
                : null,
            emptyIcon: LucideIcons.calendarOff,
            emptyTitle: lessons.isEmpty
                ? 'No lessons scheduled yet'
                : 'No lessons match this filter',
            emptyDescription: lessons.isEmpty
                ? 'Schedule a lesson to launch the board and track attendance.'
                : 'Try switching filters to view other lessons in this classroom.',
            emptyActionLabel: lessons.isEmpty
                ? (canSchedule ? 'Schedule lesson' : null)
                : 'Show all lessons',
            onEmptyAction: lessons.isEmpty
                ? (canSchedule ? onSchedule : null)
                : () => onFilterChanged(ClassroomLessonFilter.all),
          ),
        ],
      ),
    );
  }
}
