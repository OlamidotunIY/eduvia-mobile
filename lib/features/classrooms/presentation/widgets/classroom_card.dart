import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:flutter/material.dart';

/// Borderless, paddingless classroom list item blending directly with the page
/// background, featuring a tonal monogram circle and clean schedule metadata.
class ClassroomCard extends StatelessWidget {
  const ClassroomCard({
    super.key,
    required this.classroom,
    required this.onTap,
  });

  final Classroom classroom;
  final VoidCallback onTap;

  String get _monogram {
    final parts = classroom.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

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
        : EduviaBadgeVariant.secondary;

    return EduviaCard(
      onTap: onTap,
      borderless: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: classroom.isActive ? pallet.accent : pallet.muted,
              shape: BoxShape.circle,
            ),
            child: Text(
              _monogram,
              style: textTheme.titleMedium?.copyWith(
                color: classroom.isActive ? pallet.primary : pallet.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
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
                    const SizedBox(width: 8),
                    EduviaBadge(
                      label:
                          '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}',
                      variant: badgeVariant,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$days · $time · ${classroom.lessonDurationMins} min${classroom.maxStudents != null ? ' · ${classroom.maxStudents} seats' : ''}',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: pallet.mutedForeground,
          ),
        ],
      ),
    );
  }
}
