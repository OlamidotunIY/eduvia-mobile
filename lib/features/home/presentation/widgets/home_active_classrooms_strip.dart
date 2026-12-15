import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Horizontal strip of active classrooms for quick navigation from Home.
class HomeActiveClassroomsStrip extends StatelessWidget {
  const HomeActiveClassroomsStrip({super.key, required this.classrooms});

  final List<Classroom> classrooms;

  @override
  Widget build(BuildContext context) {
    if (classrooms.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EduviaSectionHeader(
          title: 'Active Classrooms',
          subtitle: 'Jump straight into a classroom schedule',
          actionLabel: 'View all',
          onAction: () => context.go(ClassroomsPaths.classrooms),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < classrooms.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                SizedBox(
                  width: 210,
                  child: _HomeClassroomMiniCard(
                    classroom: classrooms[i],
                    onTap: () => context.push(
                      ClassroomsPaths.detail(classrooms[i].id),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeClassroomMiniCard extends StatelessWidget {
  const _HomeClassroomMiniCard({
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

    return EduviaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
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
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: pallet.mutedForeground,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$days · $time',
            style: textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${classroom.lessonDurationMins} min session',
            style: textTheme.bodySmall?.copyWith(
              color: pallet.primary,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
