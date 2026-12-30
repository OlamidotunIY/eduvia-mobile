/// Purpose:
///   Floating paginated question strip displayed in Classwork and Assignment board modes.
///
/// Responsibilities:
///   - Shows the current mode label and question page indicator (`Q1 of N`).
///   - Lets teachers jump straight to the question bank when no questions are attached.
///   - Lets students step through pages and open the answer sheet for the active question.
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class BoardClassworkModeStrip extends StatelessWidget {
  const BoardClassworkModeStrip({
    super.key,
    required this.mode,
    required this.questions,
    required this.pageIndex,
    required this.isTeacher,
    required this.questionDetailsById,
    required this.onPageChanged,
    required this.onOpenQuestionBank,
    required this.onOpenAnswer,
  });

  final BoardMode mode;
  final List<BoardQuestion> questions;
  final int pageIndex;
  final bool isTeacher;
  final Map<String, dynamic> questionDetailsById;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onOpenQuestionBank;
  final void Function(BoardQuestion question, int index) onOpenAnswer;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final total = questions.isEmpty ? 1 : questions.length;
    final clamped = pageIndex.clamp(0, total - 1);
    final current = questions.isNotEmpty ? questions[clamped] : null;
    final stem = current == null
        ? null
        : (current.question?.stem ??
            (questionDetailsById[current.questionId]?.stem as String?) ??
            'Question ${clamped + 1}');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Material(
          color: pallet.card.withValues(alpha: 0.95),
          elevation: 6,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pallet.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: pallet.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${mode.label} · ${questions.isEmpty ? 'No questions yet' : 'Q${clamped + 1} of $total'}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: pallet.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (questions.isNotEmpty) ...[
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            clamped > 0 ? () => onPageChanged(clamped - 1) : null,
                        icon: const Icon(LucideIcons.chevronLeft, size: 15),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: clamped < total - 1
                            ? () => onPageChanged(clamped + 1)
                            : null,
                        icon: const Icon(LucideIcons.chevronRight, size: 15),
                      ),
                      if (!isTeacher && current != null)
                        FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          onPressed: () => onOpenAnswer(current, clamped),
                          child: const Text(
                            'Answer',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                    ] else if (isTeacher)
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        onPressed: onOpenQuestionBank,
                        icon: const Icon(LucideIcons.plus, size: 13),
                        label: const Text(
                          'Assign question',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ),
                  ],
                ),
                if (stem != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    stem,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
