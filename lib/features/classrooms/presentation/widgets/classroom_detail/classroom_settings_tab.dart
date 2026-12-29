import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Web-aligned Classroom Settings tab showing General, Schedule,
/// Access & Enrollment, and Lifecycle sections.
class ClassroomSettingsTab extends StatelessWidget {
  const ClassroomSettingsTab({
    super.key,
    required this.state,
  });

  final ClassroomDetailLoaded state;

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
    final statusLabel = classroom.status.isNotEmpty
        ? '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}'
        : 'Active';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SettingsSectionCard(
                icon: LucideIcons.settings,
                title: 'General',
                subtitle: 'Basic identity and status for this classroom.',
                child: EduviaKeyValueCard(
                  borderless: true,
                  items: [
                    EduviaKeyValueItem(
                      label: 'Classroom name',
                      value: classroom.name,
                    ),
                    EduviaKeyValueItem(
                      label: 'Status',
                      value: statusLabel,
                    ),
                    EduviaKeyValueItem(
                      label: 'Teaching mode',
                      value: classroom.primaryTeacherId.isEmpty
                          ? 'No teacher assigned'
                          : 'Teacher-led classroom',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SettingsSectionCard(
                icon: LucideIcons.calendarDays,
                title: 'Schedule',
                subtitle: 'Recurring teaching days, time, and lesson length.',
                child: EduviaKeyValueCard(
                  borderless: true,
                  items: [
                    EduviaKeyValueItem(label: 'Teaching days', value: days),
                    EduviaKeyValueItem(label: 'Start time', value: time),
                    EduviaKeyValueItem(
                      label: 'Lesson duration',
                      value: '${classroom.lessonDurationMins} minutes',
                    ),
                    EduviaKeyValueItem(
                      label: 'Timezone',
                      value: classroom.recurrence.timezone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SettingsSectionCard(
                icon: LucideIcons.users,
                title: 'Access & Enrollment',
                subtitle: 'Capacity limits and learner access.',
                child: EduviaKeyValueCard(
                  borderless: true,
                  items: [
                    EduviaKeyValueItem(
                      label: 'Maximum learner capacity',
                      value: classroom.maxStudents != null
                          ? '${classroom.maxStudents} learners'
                          : 'Not capped',
                    ),
                    EduviaKeyValueItem(
                      label: 'Enrolled learners',
                      value:
                          '${state.students.where((s) => s.isActive).length} active',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SettingsSectionCard(
                icon: LucideIcons.power,
                title: 'Lifecycle',
                subtitle:
                    'Pause, close, or delete this classroom from Eduvia Web.',
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: pallet.muted.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: pallet.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.info,
                        size: 16,
                        color: pallet.mutedForeground,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Current status is $statusLabel. Lifecycle actions (pause, close, delete) are managed in your workspace settings.',
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: pallet.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
