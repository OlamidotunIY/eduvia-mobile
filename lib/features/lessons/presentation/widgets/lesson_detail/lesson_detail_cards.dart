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
            icon: Icons.videocam_outlined,
            onPressed: onOpenBoard,
          ),
        ],
      ),
    );
  }
}

/// Clean editorial sections for Lesson Plan + On the Board contents matching
/// `eduvia-web`'s `LessonPlanSection` and `LessonBoardContentsSection`.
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
    final hasPlanDetails = plan != null &&
        (plan.learningObjectives.isNotEmpty ||
            plan.topicsCovered.isNotEmpty ||
            (plan.homeworkDescription?.isNotEmpty ?? false));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Lesson Plan Section
        Row(
          children: [
            Text(
              'Lesson plan',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (plan?.isCompleted ?? false) ...[
              const SizedBox(width: 8),
              const EduviaBadge(
                label: 'Completed',
                variant: EduviaBadgeVariant.primarySoft,
                compact: true,
              ),
            ],
            const Spacer(),
            if (isTeacher)
              InkWell(
                onTap: onOpenBoard,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Edit on board',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: pallet.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.north_east_rounded,
                        size: 14,
                        color: pallet.primary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (!hasPlanDetails)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              isTeacher
                  ? 'No lesson plan written yet. Open the Learning Board to add learning objectives, topics, notes, or homework.'
                  : 'Your teacher has not posted plan notes yet.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          )
        else ...[
          if (plan.learningObjectives.isNotEmpty) ...[
            Text(
              'Learning objectives',
              style: theme.textTheme.labelMedium?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < plan.learningObjectives.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: pallet.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: pallet.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        plan.learningObjectives[i],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: pallet.foreground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
          if (plan.topicsCovered.isNotEmpty) ...[
            Text(
              'Topics covered',
              style: theme.textTheme.labelMedium?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
            const SizedBox(height: 8),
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
            const SizedBox(height: 10),
          ],
          if (plan.homeworkDescription != null &&
              plan.homeworkDescription!.isNotEmpty) ...[
            Text(
              'Homework',
              style: theme.textTheme.labelMedium?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              plan.homeworkDescription!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: pallet.foreground,
              ),
            ),
          ],
          if (isTeacher &&
              plan.teachingNotes != null &&
              plan.teachingNotes!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pallet.warningSoft.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: pallet.warning.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Private teacher notes',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: pallet.warningForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.teachingNotes!.trim(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: pallet.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],

        Divider(
          height: 36,
          thickness: 0.7,
          color: pallet.border.withValues(alpha: 0.65),
        ),

        // 2. On the Board Section
        Row(
          children: [
            Text(
              'On the board',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${questions.length} question${questions.length == 1 ? '' : 's'} · ${sections.length} material${sections.length == 1 ? '' : 's'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            InkWell(
              onTap: onOpenBoard,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Open board',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: pallet.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.north_east_rounded,
                      size: 14,
                      color: pallet.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (questions.isEmpty && sections.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              'No questions, files, or notes are pinned to this board yet.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.40),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < questions.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      color: pallet.border.withValues(alpha: 0.5),
                    ),
                  InkWell(
                    onTap: onOpenBoard,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: pallet.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Q${i + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: pallet.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  questions[i].question?.stem ??
                                      'Attached question',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${questions[i].mode} · ${questions[i].maxMarks} marks',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.help_outline_rounded,
                            size: 16,
                            color: pallet.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                for (var j = 0; j < sections.length; j++) ...[
                  if (questions.isNotEmpty || j > 0)
                    Divider(
                      height: 1,
                      color: pallet.border.withValues(alpha: 0.5),
                    ),
                  InkWell(
                    onTap: onOpenBoard,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: pallet.background.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              sections[j].type == 'image'
                                  ? Icons.image_outlined
                                  : Icons.description_outlined,
                              size: 15,
                              color: pallet.mutedForeground,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sections[j].type == 'image'
                                      ? 'Uploaded image'
                                      : (sections[j]
                                              .content
                                              .split('\n')
                                              .first
                                              .trim()
                                              .isEmpty
                                          ? 'Board material'
                                          : sections[j]
                                              .content
                                              .split('\n')
                                              .first
                                              .trim()),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  sections[j].isTeacherOnly
                                      ? 'Teacher only'
                                      : sections[j].type,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.north_east_rounded,
                            size: 15,
                            color: pallet.mutedForeground,
                          ),
                        ],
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
              if (lesson.startedAt != null &&
                  !lesson.startedAt!.isAfter(DateTime.now())) ...[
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
