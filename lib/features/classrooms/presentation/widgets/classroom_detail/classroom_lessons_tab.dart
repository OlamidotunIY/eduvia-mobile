import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

enum ClassroomLessonFilter { all, live, upcoming, past }

/// Filterable lessons list tab for [ClassroomDetailPage].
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
    final now = DateTime.now();

    bool matchesFilter(Lesson lesson, ClassroomLessonFilter item) {
      return switch (item) {
        ClassroomLessonFilter.all => true,
        ClassroomLessonFilter.live => lesson.status.isLive,
        ClassroomLessonFilter.upcoming =>
          lesson.status.isScheduled || lesson.scheduledAt.isAfter(now),
        ClassroomLessonFilter.past =>
          lesson.status.isEnded || lesson.scheduledAt.isBefore(now),
      };
    }

    final filtered = lessons.where((l) => matchesFilter(l, filter)).toList();

    return Column(
      children: [
        EduviaChipGroup<ClassroomLessonFilter>(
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
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: EduviaEmptyState(
                      icon: Icons.event_busy_outlined,
                      title: lessons.isEmpty
                          ? 'No lessons scheduled yet'
                          : 'No lessons match this filter',
                      description: lessons.isEmpty
                          ? 'Schedule a lesson to launch the board and track attendance.'
                          : 'Try switching filters to view other lessons in this classroom.',
                      actionLabel: lessons.isEmpty
                          ? (canSchedule ? 'Schedule lesson' : null)
                          : 'Show all lessons',
                      onAction: lessons.isEmpty
                          ? (canSchedule ? onSchedule : null)
                          : () => onFilterChanged(ClassroomLessonFilter.all),
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 24,
                        thickness: 0.7,
                        color: context.pallet.border.withValues(alpha: 0.6),
                      ),
                      itemBuilder: (_, index) {
                        final lesson = filtered[index];
                        return LessonCard(
                          lesson: lesson,
                          borderless: true,
                          onTap: () => onLessonTap(lesson),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
