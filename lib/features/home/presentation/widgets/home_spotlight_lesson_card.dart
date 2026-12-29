import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Spotlight card for the highest-priority live or upcoming lesson on Home.
class HomeSpotlightLessonCard extends StatelessWidget {
  const HomeSpotlightLessonCard({
    super.key,
    required this.lesson,
    required this.isTeacher,
  });

  final Lesson lesson;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final isLive = lesson.isCurrentlyLiveNow();
    final when = LessonDateFormatter.formatDateAndTime(lesson.scheduledAt);
    final subtitle = isLive
        ? (isTeacher
              ? 'Session is active — students are ready on the board.'
              : 'Your teacher has opened the live classroom.')
        : 'Next scheduled lesson';

    return EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LessonStatusBadge(
                status: isLive ? lesson.status : (lesson.status.isLive ? LessonStatus.scheduled : lesson.status),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pallet.muted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${lesson.durationMins} min',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: isLive ? pallet.primary : pallet.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isLive ? 'Classroom Live Now' : when,
            style: textTheme.headlineMedium,
          ),
          if (isLive) ...[
            const SizedBox(height: 4),
            Text(
              '$when · ${lesson.durationMins} min',
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: EduviaButton(
                  label: isLive ? 'Enter Live Board' : 'Open Lesson',
                  icon: isLive
                      ? Icons.co_present_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: () => context.push(
                    isLive
                        ? LessonsPaths.board(lesson.id)
                        : LessonsPaths.detail(lesson.id),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              EduviaButton(
                label: 'Details',
                variant: EduviaButtonVariant.outline,
                fullWidth: false,
                onPressed: () => context.push(LessonsPaths.detail(lesson.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
