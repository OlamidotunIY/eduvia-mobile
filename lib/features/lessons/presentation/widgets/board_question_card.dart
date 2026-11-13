import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:flutter/material.dart';

/// Role-aware card for an interactive question attached to a [LessonBoard].
class BoardQuestionCard extends StatelessWidget {
  const BoardQuestionCard({
    super.key,
    required this.question,
    required this.role,
    required this.isBoardLocked,
    this.myResponse,
    this.onStudentSubmit,
    this.onTeacherReviewResponses,
  });

  final BoardQuestion question;
  final UserRole role;
  final bool isBoardLocked;
  final StudentBoardResponse? myResponse;
  final VoidCallback? onStudentSubmit;
  final VoidCallback? onTeacherReviewResponses;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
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
                  children: [
                    EduviaBadge(
                      label: 'Q${question.position + 1} · ${question.mode}',
                      variant: EduviaBadgeVariant.primarySoft,
                    ),
                    EduviaBadge(
                      label: '${question.maxMarks} marks',
                      variant: EduviaBadgeVariant.outline,
                    ),
                  ],
                ),
              ),
              if (myResponse?.isMarked == true) ...[
                const SizedBox(width: 8),
                EduviaBadge(
                  label:
                      '${myResponse!.marksAwarded}/${myResponse!.maxMarks ?? question.maxMarks}',
                  variant: EduviaBadgeVariant.primary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Question #${question.questionId}',
            style: textTheme.titleMedium,
          ),
          if (question.dueAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Due ${LessonDateFormatter.formatDateAndTime(question.dueAt!)}',
              style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
            ),
          ],
          if (role == UserRole.student && myResponse != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: pallet.muted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your answer', style: textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text(
                    myResponse!.selectedOption ??
                        myResponse!.textContent ??
                        'Submitted',
                    style: textTheme.bodyMedium,
                  ),
                  if (myResponse!.feedback != null &&
                      myResponse!.feedback!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Teacher feedback: ${myResponse!.feedback}',
                      style: textTheme.bodySmall?.copyWith(color: pallet.primary),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (role == UserRole.student) ...[
            const SizedBox(height: 12),
            EduviaButton(
              label: isBoardLocked
                  ? 'Submissions locked'
                  : myResponse == null
                  ? 'Submit answer'
                  : 'Update answer',
              variant: EduviaButtonVariant.outline,
              size: EduviaButtonSize.sm,
              onPressed: isBoardLocked ? null : onStudentSubmit,
            ),
          ] else if (role == UserRole.teacher || role == UserRole.admin) ...[
            const SizedBox(height: 12),
            EduviaButton(
              label: 'Review & mark responses',
              icon: Icons.grading_outlined,
              variant: EduviaButtonVariant.outline,
              size: EduviaButtonSize.sm,
              onPressed: onTeacherReviewResponses,
            ),
          ],
        ],
      ),
    );
  }
}
