import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Overview tab for [ClassroomDetailPage] showing recurring schedule, seat
/// capacity, spotlight lesson, and classroom metadata.
class ClassroomOverviewTab extends StatelessWidget {
  const ClassroomOverviewTab({
    super.key,
    required this.user,
    required this.state,
    required this.canSchedule,
    required this.onSchedule,
  });

  final User user;
  final ClassroomDetailLoaded state;
  final bool canSchedule;
  final VoidCallback onSchedule;

  Lesson? get _spotlightLesson {
    final live = state.lessons.where((l) => l.status.isLive);
    if (live.isNotEmpty) return live.first;
    final upcoming = state.lessons.where((l) => l.status.isScheduled);
    if (upcoming.isNotEmpty) return upcoming.first;
    return state.lessons.isNotEmpty ? state.lessons.last : null;
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final classroom = state.classroom;
    final spotlight = _spotlightLesson;
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );
    final activeLearners = state.students.where((s) => s.isActive).length;
    final maxSeats = classroom.maxStudents;
    final capacityRatio = (maxSeats != null && maxSeats > 0)
        ? (activeLearners / maxSeats).clamp(0.0, 1.0)
        : null;

    final scheduleSummaryCard = EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: pallet.accent,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(
                  Icons.event_repeat_rounded,
                  size: 19,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$days at $time',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${classroom.lessonDurationMins}-minute recurring sessions',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (user.isTeacher && capacityRatio != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Enrolled learners',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
                const Spacer(),
                Text(
                  '$activeLearners / $maxSeats',
                  style: textTheme.labelMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: capacityRatio,
                minHeight: 7,
                backgroundColor: pallet.muted,
                color: pallet.primary,
              ),
            ),
          ],
        ],
      ),
    );

    final detailsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EduviaSectionHeader(title: 'Classroom details'),
        const SizedBox(height: 12),
        EduviaKeyValueCard(
          borderless: true,
          items: [
            EduviaKeyValueItem(
              label: 'Status',
              value:
                  '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}',
            ),
            EduviaKeyValueItem(label: 'Recurring days', value: days),
            EduviaKeyValueItem(label: 'Start time', value: time),
            EduviaKeyValueItem(
              label: 'Lesson length',
              value: '${classroom.lessonDurationMins} minutes',
            ),
            EduviaKeyValueItem(
              label: 'Timezone',
              value: classroom.recurrence.timezone,
            ),
            if (user.isTeacher && maxSeats != null)
              EduviaKeyValueItem(
                label: 'Capacity',
                value: '$activeLearners of $maxSeats seats filled',
              ),
          ],
        ),
      ],
    );

    final spotlightSection = spotlight != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EduviaSectionHeader(
                title: spotlight.status.isLive
                    ? 'Happening now'
                    : spotlight.status.isScheduled
                    ? 'Next lesson'
                    : 'Recent lesson',
              ),
              const SizedBox(height: 12),
              LessonCard(
                lesson: spotlight,
                borderless: true,
                onTap: () => context.push(LessonsPaths.detail(spotlight.id)),
                trailingAction: EduviaButton(
                  label: spotlight.status.isLive
                      ? 'Join Live Lesson'
                      : 'View lesson',
                  icon: spotlight.status.isLive
                      ? Icons.videocam_outlined
                      : Icons.open_in_new_rounded,
                  size: EduviaButtonSize.sm,
                  onPressed: () {
                    if (spotlight.status.isLive) {
                      context.push(LessonsPaths.board(spotlight.id));
                    } else {
                      context.push(LessonsPaths.detail(spotlight.id));
                    }
                  },
                ),
              ),
            ],
          )
        : EduviaEmptyState(
            compact: true,
            icon: Icons.calendar_today_outlined,
            title: 'No lessons scheduled yet',
            description: canSchedule
                ? 'Schedule your first lesson to open the collaborative whiteboard and classwork flow.'
                : 'Lessons scheduled for this classroom will appear here.',
            actionLabel: canSchedule ? 'Schedule lesson' : null,
            onAction: canSchedule ? onSchedule : null,
          );

    // Web-aligned KPI Summary Strip (Learners, Schedule, Duration, Status)
    final kpiStrip = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _ClassroomKpiTile(
          icon: Icons.people_outline_rounded,
          label: 'Learners',
          value: maxSeats != null
              ? '$activeLearners / $maxSeats'
              : '$activeLearners',
        ),
        _ClassroomKpiTile(
          icon: Icons.event_repeat_rounded,
          label: 'Weekly schedule',
          value: '$days · $time',
        ),
        _ClassroomKpiTile(
          icon: Icons.schedule_rounded,
          label: 'Duration',
          value: '${classroom.lessonDurationMins} min',
        ),
        _ClassroomKpiTile(
          icon: Icons.verified_outlined,
          label: 'Status',
          value: classroom.status.isNotEmpty
              ? classroom.status[0].toUpperCase() +
                  classroom.status.substring(1)
              : 'Active',
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 780;

        if (isWide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user.isParent) ...[
                      const EduviaInfoBanner(
                        message:
                            'Parent view: follow upcoming sessions, live status, and lesson outcomes.',
                      ),
                      const SizedBox(height: 16),
                    ],
                    kpiStrip,
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              scheduleSummaryCard,
                              Divider(
                                height: 32,
                                thickness: 0.7,
                                color: pallet.border.withValues(alpha: 0.6),
                              ),
                              spotlightSection,
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(flex: 5, child: detailsSection),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (user.isParent) ...[
                    const EduviaInfoBanner(
                      message:
                          'Parent view: follow upcoming sessions, live status, and lesson outcomes.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  kpiStrip,
                  const SizedBox(height: 16),
                  scheduleSummaryCard,
                  Divider(
                    height: 32,
                    thickness: 0.7,
                    color: pallet.border.withValues(alpha: 0.6),
                  ),
                  spotlightSection,
                  Divider(
                    height: 36,
                    thickness: 0.7,
                    color: pallet.border.withValues(alpha: 0.6),
                  ),
                  detailsSection,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ClassroomKpiTile extends StatelessWidget {
  const _ClassroomKpiTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 148),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: pallet.primary),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
