import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:flutter/material.dart';

/// Reusable summary card for a [Classroom].
class ClassroomCard extends StatelessWidget {
  const ClassroomCard({
    super.key,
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

    final badgeVariant = classroom.isActive
        ? EduviaBadgeVariant.primarySoft
        : classroom.isPaused
        ? EduviaBadgeVariant.outline
        : EduviaBadgeVariant.secondary;

    return EduviaCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EduviaBadge(
                label:
                    '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}',
                variant: badgeVariant,
              ),
              const Spacer(),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: pallet.mutedForeground,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(classroom.name, style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: pallet.mutedForeground,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$days · $time · ${classroom.lessonDurationMins} min',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
          if (classroom.maxStudents != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 14,
                  color: pallet.mutedForeground,
                ),
                const SizedBox(width: 6),
                Text(
                  'Capacity: ${classroom.maxStudents} learners',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
