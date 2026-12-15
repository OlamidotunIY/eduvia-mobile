import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:flutter/material.dart';

/// Student Answer dialog/sheet supporting MCQ options & written text responses,
/// mirroring `eduvia-web`'s `StudentAnswerDialog`.
class StudentAnswerSheet extends StatefulWidget {
  const StudentAnswerSheet({
    super.key,
    required this.question,
    required this.index,
    this.questionDetail,
    this.existingResponse,
    required this.isReadOnly,
    required this.onSubmit,
  });

  final BoardQuestion question;
  final int index;
  final QuestionBankItem? questionDetail;
  final StudentBoardResponse? existingResponse;
  final bool isReadOnly;
  final void Function({
    required String responseType,
    String? textContent,
    String? selectedOption,
  }) onSubmit;

  @override
  State<StudentAnswerSheet> createState() => _StudentAnswerSheetState();
}

class _StudentAnswerSheetState extends State<StudentAnswerSheet> {
  String? _selectedOption;
  late final TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.existingResponse?.selectedOption;
    _textCtrl = TextEditingController(
      text: widget.existingResponse?.textContent ?? '',
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final stem = widget.question.question?.stem ??
        widget.questionDetail?.stem ??
        'Question ${widget.index + 1}';
    final options = widget.question.question?.options ?? const [];
    final isMcq = options.isNotEmpty ||
        widget.question.question?.type == 'mcq' ||
        widget.questionDetail?.type == 'mcq';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EduviaBadge(
                    label: 'Q${widget.index + 1}',
                    variant: EduviaBadgeVariant.secondary,
                  ),
                  const SizedBox(width: 8),
                  EduviaBadge(
                    label: '${widget.question.maxMarks} marks',
                    variant: EduviaBadgeVariant.outline,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(stem, style: theme.textTheme.titleMedium),
              if (widget.existingResponse?.isMarked == true) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pallet.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: pallet.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Score: ${widget.existingResponse!.marksAwarded} / ${widget.existingResponse!.maxMarks ?? widget.question.maxMarks}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: pallet.primary,
                        ),
                      ),
                      if (widget.existingResponse!.feedback != null &&
                          widget.existingResponse!.feedback!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.existingResponse!.feedback!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (options.isNotEmpty) ...[
                Text(
                  'Choose an option',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                for (final opt in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: widget.isReadOnly
                          ? null
                          : () => setState(() => _selectedOption = opt.label),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _selectedOption == opt.label
                              ? pallet.primary.withValues(alpha: 0.1)
                              : pallet.muted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: _selectedOption == opt.label
                                ? pallet.primary
                                : pallet.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _selectedOption == opt.label
                                    ? pallet.primary
                                    : pallet.card,
                                shape: BoxShape.circle,
                                border: Border.all(color: pallet.border),
                              ),
                              child: Text(
                                opt.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _selectedOption == opt.label
                                      ? pallet.primaryForeground
                                      : pallet.foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                opt.text,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
              if (!isMcq || options.isEmpty) ...[
                Text('Your answer', style: theme.textTheme.labelMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _textCtrl,
                  readOnly: widget.isReadOnly,
                  maxLines: 4,
                  minLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write your explanation or solution…',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (!widget.isReadOnly)
                SizedBox(
                  width: double.infinity,
                  child: EduviaButton(
                    label: widget.existingResponse == null
                        ? 'Submit Answer'
                        : 'Update Answer',
                    onPressed: () {
                      final trimmed = _textCtrl.text.trim();
                      final type = _selectedOption != null ? 'mcq' : 'text';
                      if (type == 'text' && trimmed.isEmpty) return;
                      widget.onSubmit(
                        responseType: type,
                        selectedOption: _selectedOption,
                        textContent: trimmed.isEmpty ? null : trimmed,
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
