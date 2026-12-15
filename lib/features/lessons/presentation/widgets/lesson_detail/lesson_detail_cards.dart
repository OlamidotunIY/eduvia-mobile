import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Top hero overview card on [LessonDetailPage] with schedule & board CTA.
class LessonHeroOverviewCard extends StatelessWidget {
  const LessonHeroOverviewCard({
    super.key,
    required this.lesson,
    required this.formattedSchedule,
    required this.ctaLabel,
    required this.onOpenBoard,
  });

  final Lesson lesson;
  final String formattedSchedule;
  final String ctaLabel;
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);

    return EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              LessonStatusBadge(status: lesson.status),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pallet.muted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${lesson.durationMins} mins',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pallet.muted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  lesson.origin,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            formattedSchedule,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            lesson.isRecurring ? 'Recurring classroom session' : 'Single lesson',
            style: theme.textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
          ),
          const SizedBox(height: 16),
          EduviaButton(
            label: ctaLabel,
            icon: Icons.draw_outlined,
            onPressed: onOpenBoard,
          ),
        ],
      ),
    );
  }
}

/// Summary card showing lesson plan objectives/topics and pinned board items.
class LessonContentSummaryCard extends StatelessWidget {
  const LessonContentSummaryCard({
    super.key,
    required this.board,
    required this.isTeacher,
    required this.onOpenBoard,
  });

  final LessonBoard? board;
  final bool isTeacher;
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final plan = board?.plan;
    final questions = board?.questions ?? const [];
    final sections =
        board?.visibleSections(includeTeacherOnly: isTeacher) ?? const [];

    return EduviaGroupedCard(
      borderless: true,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lesson Plan',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (plan != null)
                    EduviaBadge(
                      label: plan.isCompleted ? 'Completed' : 'Draft',
                      variant: plan.isCompleted
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.secondary,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (plan == null ||
                  (plan.learningObjectives.isEmpty &&
                      plan.topicsCovered.isEmpty &&
                      (plan.homeworkDescription?.isEmpty ?? true)))
                Text(
                  isTeacher
                      ? 'No objectives or topics added yet. Open the board plan drawer to add them.'
                      : 'Your teacher has not posted plan notes yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                )
              else ...[
                if (plan.learningObjectives.isNotEmpty) ...[
                  Text('Objectives', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 6),
                  for (final obj in plan.learningObjectives.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $obj', style: theme.textTheme.bodySmall),
                    ),
                  const SizedBox(height: 8),
                ],
                if (plan.topicsCovered.isNotEmpty) ...[
                  Text('Topics Covered', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final topic in plan.topicsCovered)
                        EduviaBadge(
                          label: topic,
                          variant: EduviaBadgeVariant.secondary,
                          compact: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (plan.homeworkDescription != null &&
                    plan.homeworkDescription!.isNotEmpty) ...[
                  Text('Homework', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text(
                    plan.homeworkDescription!,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'On the Board',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  EduviaBadge(
                    label: '${questions.length} Q · ${sections.length} Notes',
                    variant: EduviaBadgeVariant.secondary,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (questions.isEmpty && sections.isEmpty)
                Text(
                  'No questions or notes pinned to the board yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                )
              else ...[
                for (var i = 0; i < questions.take(3).length; i++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pallet.muted,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        EduviaBadge(
                          label: 'Q${i + 1}',
                          variant: EduviaBadgeVariant.primarySoft,
                          compact: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            questions[i].question?.stem ??
                                'Attached question (${questions[i].maxMarks} pts)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: pallet.foreground,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (sections.isNotEmpty)
                  Text(
                    '${sections.length} pinned board note(s) & material(s)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
              ],
              const SizedBox(height: 14),
              EduviaButton(
                label: 'Launch Board Workspace',
                variant: EduviaButtonVariant.outline,
                size: EduviaButtonSize.sm,
                onPressed: onOpenBoard,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sidebar card showing board lock state and lesson lifecycle timestamps.
class LessonMetadataTimelineCard extends StatelessWidget {
  const LessonMetadataTimelineCard({
    super.key,
    required this.lesson,
    required this.board,
    required this.formatter,
  });

  final Lesson lesson;
  final LessonBoard? board;
  final String Function(DateTime) formatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pallet = context.pallet;

    return EduviaGroupedCard(
      borderless: true,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Board State', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              if (board == null)
                Text(
                  'Board initializes when you open it.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    EduviaBadge(
                      label: 'Mode: ${board!.mode.label}',
                      variant: EduviaBadgeVariant.secondary,
                    ),
                    EduviaBadge(
                      label: board!.isLocked ? 'Locked' : 'Unlocked',
                      variant: board!.isLocked
                          ? EduviaBadgeVariant.destructive
                          : EduviaBadgeVariant.primarySoft,
                    ),
                  ],
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Timeline', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              EduviaKeyValueRow(
                label: 'Scheduled',
                value: formatter(lesson.scheduledAt),
              ),
              if (lesson.startedAt != null) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Started',
                  value: formatter(lesson.startedAt!),
                ),
              ],
              if (lesson.completedAt != null) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Completed',
                  value: formatter(lesson.completedAt!),
                ),
              ],
              if (lesson.reportedAt != null) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Reported',
                  value: formatter(lesson.reportedAt!),
                ),
              ],
              if (lesson.cancelledReason != null &&
                  lesson.cancelledReason!.isNotEmpty) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Reason',
                  value: lesson.cancelledReason!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Optional card displaying a copyable video call link when configured.
class LessonMeetLinkCard extends StatelessWidget {
  const LessonMeetLinkCard({super.key, required this.meetLink});

  final String meetLink;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Video Call Link', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            meetLink,
            style: theme.textTheme.bodySmall?.copyWith(color: pallet.primary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          EduviaButton(
            label: 'Copy Meeting Link',
            variant: EduviaButtonVariant.outline,
            icon: Icons.copy_rounded,
            size: EduviaButtonSize.sm,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: meetLink));
              showSnackBar(context, 'Meeting link copied to clipboard.');
            },
          ),
        ],
      ),
    );
  }
}
