import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Scannable borderless session card shared across Home, Classrooms, and Lessons.
///
/// Features a tonal date-pillar block on the left so users scan days & times
/// horizontally with crisp typographic hierarchy.
class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    this.title,
    this.subtitle,
    this.onTap,
    this.trailingAction,
    this.tonal = false,
    this.borderless = false,
  });

  final Lesson lesson;
  final String? title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailingAction;
  final bool tonal;
  final bool borderless;

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final local = lesson.scheduledAt.toLocal();
    final dateLabel = LessonDateFormatter.formatDateAndTime(lesson.scheduledAt);
    final timeLabel = LessonDateFormatter.formatTimeOnly(lesson.scheduledAt);
    final monthText = _months[local.month - 1];
    final isLive = lesson.status.isLive;

    final secondaryText =
        subtitle ??
        (title != null
            ? dateLabel
            : (lesson.isRecurring
                  ? '$timeLabel · Weekly series'
                  : '$timeLabel · Single session'));

    return EduviaCard(
      onTap: onTap,
      highlighted: !borderless && isLive,
      tonal: tonal,
      borderless: borderless,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Soft tonal date-pillar block without outer border clutter.
              Container(
                width: 48,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isLive
                      ? pallet.primary.withValues(alpha: 0.14)
                      : (tonal ? pallet.card : pallet.muted),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      monthText,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        height: 1.1,
                        color: isLive
                            ? pallet.primary
                            : pallet.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${local.day}',
                      style: textTheme.titleLarge?.copyWith(
                        height: 1.1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: isLive ? pallet.primary : pallet.foreground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              LessonStatusBadge(status: lesson.status),
                              if (lesson.isRecurring)
                                const EduviaBadge(
                                  label: 'Recurring',
                                  variant: EduviaBadgeVariant.secondary,
                                  icon: Icons.repeat_rounded,
                                  compact: true,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tonal ? pallet.card : pallet.muted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${lesson.durationMins} min',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.foreground,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title ?? dateLabel,
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            secondaryText,
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onTap != null && trailingAction == null)
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: pallet.mutedForeground,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (trailingAction != null) ...[
            const SizedBox(height: 14),
            trailingAction!,
          ],
        ],
      ),
    );
  }
}
