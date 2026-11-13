import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Reusable lesson summary card shared by Home, Classrooms, and Lessons.
class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    this.title,
    this.subtitle,
    this.onTap,
    this.trailingAction,
  });

  final Lesson lesson;
  final String? title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final dateLabel = LessonDateFormatter.formatDateAndTime(lesson.scheduledAt);

    return EduviaCard(
      onTap: onTap,
      borderColor: lesson.status.isLive
          ? pallet.primary.withValues(alpha: 0.45)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    LessonStatusBadge(status: lesson.status),
                    if (lesson.isRecurring)
                      const EduviaBadge(
                        label: 'Recurring',
                        variant: EduviaBadgeVariant.outline,
                        icon: Icons.repeat,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${lesson.durationMins} min',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title ?? dateLabel,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle ?? (title != null ? dateLabel : 'Tap to open lesson details & board'),
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          if (trailingAction != null) ...[
            const SizedBox(height: 12),
            trailingAction!,
          ],
        ],
      ),
    );
  }
}
