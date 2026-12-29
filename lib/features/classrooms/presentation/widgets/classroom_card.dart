/// Purpose: Rectangular ClassroomCard widget matching eduvia-web's classroom-card.tsx.
/// Responsibilities: Displays title + status pill + actions menu, duration/mode, assigned teacher row, recurring schedule + timezone, and capacity badge.
/// Non-responsibilities: Does not mutate classroom state or fetch student rosters directly.
/// Collaborators: ClassroomsLoadedBody, EduviaBadge, LessonDateFormatter.
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ClassroomCard extends StatelessWidget {
  const ClassroomCard({
    super.key,
    required this.classroom,
    required this.onTap,
    this.teacherName,
  });

  final Classroom classroom;
  final VoidCallback onTap;
  final String? teacherName;

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'TR';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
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
    final statusLabel = classroom.status.isNotEmpty
        ? '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}'
        : 'Active';
    final badgeVariant = classroom.isActive
        ? EduviaBadgeVariant.primarySoft
        : (classroom.isPaused
              ? EduviaBadgeVariant.outline
              : EduviaBadgeVariant.secondary);
    final resolvedTeacher = teacherName?.trim().isNotEmpty == true
        ? teacherName!.trim()
        : (classroom.primaryTeacherId.isNotEmpty
              ? 'Assigned teacher'
              : 'No teacher assigned');
    final cadence = classroom.recurrence.intervalWeeks <= 1
        ? 'Weekly'
        : 'Every ${classroom.recurrence.intervalWeeks} weeks';

    return Material(
      color: pallet.card,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: pallet.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header: title + status + overflow menu
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                classroom.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: pallet.foreground,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            EduviaBadge(
                              label: statusLabel,
                              variant: badgeVariant,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Teacher-led · ${classroom.lessonDurationMins} min',
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Classroom actions',
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      LucideIcons.ellipsisVertical,
                      size: 16,
                      color: pallet.mutedForeground,
                    ),
                    onSelected: (value) {
                      if (value == 'open') onTap();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'open',
                        child: Row(
                          children: [
                            Icon(LucideIcons.externalLink, size: 14),
                            SizedBox(width: 8),
                            Text('Open classroom'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Assigned Teacher Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: pallet.muted,
                    child: Text(
                      classroom.primaryTeacherId.isNotEmpty
                          ? _initials(resolvedTeacher)
                          : '—',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: pallet.foreground,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      resolvedTeacher,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: pallet.foreground,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.muted,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      'Teacher',
                      style: textTheme.labelSmall?.copyWith(
                        color: pallet.mutedForeground,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Schedule Summary
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.calendarDays,
                    size: 14,
                    color: pallet.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$days · $time',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: pallet.foreground,
                          ),
                        ),
                        Text(
                          '$cadence · ${classroom.recurrence.timezone}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Footer: learners/capacity pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    classroom.maxStudents != null
                        ? 'Up to ${classroom.maxStudents} learner${classroom.maxStudents == 1 ? '' : 's'}'
                        : 'Open enrolment',
                    style: textTheme.labelSmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.muted,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      classroom.maxStudents != null
                          ? 'Cap: ${classroom.maxStudents}'
                          : 'Open cap',
                      style: textTheme.labelSmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
