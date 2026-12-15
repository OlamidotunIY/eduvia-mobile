import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Selected-day agenda list with 1-tap Join/Board actions on live or scheduled lessons.
class CalendarDayAgenda extends StatelessWidget {
  const CalendarDayAgenda({
    super.key,
    required this.selectedDay,
    required this.lessons,
    required this.isLoading,
    this.onRefresh,
  });

  final DateTime selectedDay;
  final List<Lesson> lessons;
  final bool isLoading;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Text(
                DateFormat.yMMMEd().format(selectedDay),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: pallet.foreground,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${lessons.length})',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading && lessons.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : lessons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_available_rounded,
                            size: 40,
                            color:
                                pallet.mutedForeground.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No lessons scheduled',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Select another day to view upcoming or past classes.',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => onRefresh?.call(),
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: lessons.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            CalendarLessonCard(lesson: lessons[index]),
                      ),
                    ),
        ),
      ],
    );
  }
}

/// Lesson row card inside the Calendar agenda.
class CalendarLessonCard extends StatelessWidget {
  const CalendarLessonCard({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final start = lesson.scheduledAt.toLocal();
    final end = start.add(Duration(minutes: lesson.durationMins));
    final timeRange =
        '${DateFormat.jm().format(start)} – ${DateFormat.jm().format(end)}';
    final isLive = lesson.status.isLive;

    return InkWell(
      onTap: () => context.push(LessonsPaths.detail(lesson.id)),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pallet.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isLive
                ? const Color(0xFF10B981).withValues(alpha: 0.6)
                : pallet.surfaceSubtle,
            width: isLive ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: isLive ? const Color(0xFF10B981) : pallet.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (isLive
                                  ? const Color(0xFF10B981)
                                  : pallet.primary)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          lesson.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isLive
                                ? const Color(0xFF10B981)
                                : pallet.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${lesson.durationMins} min',
                        style: TextStyle(
                          fontSize: 11,
                          color: pallet.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    timeRange,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            if (isLive || lesson.status.isScheduled)
              FilledButton.tonalIcon(
                onPressed: () =>
                    context.push(LessonsPaths.board(lesson.id)),
                icon: Icon(
                  isLive ? Icons.videocam_rounded : Icons.draw_rounded,
                  size: 16,
                ),
                label: Text(isLive ? 'Join' : 'Board'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
