import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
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

/// Teacher Responses & Marking drawer/panel matching `eduvia-web`
/// `TeacherResponsesSheet`.
class TeacherResponsesPanel extends StatefulWidget {
  const TeacherResponsesPanel({
    super.key,
    required this.question,
    required this.index,
    required this.responses,
    required this.isLoading,
    required this.onClose,
    required this.onMark,
  });

  final BoardQuestion question;
  final int index;
  final List<StudentBoardResponse> responses;
  final bool isLoading;
  final VoidCallback onClose;
  final void Function({
    required String responseId,
    required num marksAwarded,
    String? feedback,
  }) onMark;

  @override
  State<TeacherResponsesPanel> createState() => _TeacherResponsesPanelState();
}

class _TeacherResponsesPanelState extends State<TeacherResponsesPanel> {
  final Map<String, TextEditingController> _marksCtrls = {};
  final Map<String, TextEditingController> _feedbackCtrls = {};

  @override
  void dispose() {
    for (final c in _marksCtrls.values) {
      c.dispose();
    }
    for (final c in _feedbackCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _marksFor(StudentBoardResponse resp) {
    return _marksCtrls.putIfAbsent(
      resp.id,
      () => TextEditingController(text: resp.marksAwarded?.toString() ?? ''),
    );
  }

  TextEditingController _feedbackFor(StudentBoardResponse resp) {
    return _feedbackCtrls.putIfAbsent(
      resp.id,
      () => TextEditingController(text: resp.feedback ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return Material(
      color: pallet.card,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: pallet.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Responses · Q${widget.index + 1}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Max ${widget.question.maxMarks} marks · ${widget.responses.length} submission(s)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: widget.isLoading
                  ? const Center(child: Loader())
                  : widget.responses.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No student responses yet.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.responses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final resp = widget.responses[idx];
                        final marksCtrl = _marksFor(resp);
                        final fbCtrl = _feedbackFor(resp);
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: pallet.muted.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: pallet.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      resp.displayStudentName,
                                      style: theme.textTheme.labelLarge,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (resp.isMarked)
                                    EduviaBadge(
                                      label:
                                          '${resp.marksAwarded}/${resp.maxMarks ?? widget.question.maxMarks}',
                                      variant: EduviaBadgeVariant.primarySoft,
                                    )
                                  else if (resp.isAutoCorrect != null)
                                    EduviaBadge(
                                      label: resp.isAutoCorrect!
                                          ? 'Auto: Correct'
                                          : 'Auto: Incorrect',
                                      variant: resp.isAutoCorrect!
                                          ? EduviaBadgeVariant.primarySoft
                                          : EduviaBadgeVariant.destructive,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                resp.selectedOption != null
                                    ? 'Selected: ${resp.selectedOption}'
                                    : (resp.textContent ?? 'No text submitted'),
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 92,
                                    child: TextField(
                                      controller: marksCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Marks',
                                        isDense: true,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: fbCtrl,
                                      decoration: InputDecoration(
                                        labelText: 'Feedback',
                                        isDense: true,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: () {
                                      final parsed = num.tryParse(
                                        marksCtrl.text.trim(),
                                      );
                                      if (parsed == null) return;
                                      widget.onMark(
                                        responseId: resp.id,
                                        marksAwarded: parsed,
                                        feedback: fbCtrl.text.trim().isEmpty
                                            ? null
                                            : fbCtrl.text.trim(),
                                      );
                                    },
                                    child: const Text('Save'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog for adding or editing an on-board sticky note (`note` section).
class StickyNoteDialog extends StatefulWidget {
  const StickyNoteDialog({
    super.key,
    this.initialContent = '',
    this.initialTeacherOnly = false,
    this.isEditing = false,
  });

  final String initialContent;
  final bool initialTeacherOnly;
  final bool isEditing;

  @override
  State<StickyNoteDialog> createState() => _StickyNoteDialogState();
}

class _StickyNoteDialogState extends State<StickyNoteDialog> {
  late final TextEditingController _ctrl;
  late bool _teacherOnly;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialContent);
    _teacherOnly = widget.initialTeacherOnly;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit sticky note' : 'Add sticky note'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _ctrl,
            maxLines: 4,
            minLines: 3,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Key formula, reminder, or prompt…',
            ),
          ),
          if (!widget.isEditing) ...[
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _teacherOnly,
              onChanged: (v) => setState(() => _teacherOnly = v),
              title: const Text('Teacher only'),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final text = _ctrl.text.trim();
            if (text.isEmpty) return;
            Navigator.of(
              context,
            ).pop((content: text, isTeacherOnly: _teacherOnly));
          },
          child: Text(widget.isEditing ? 'Save' : 'Pin to board'),
        ),
      ],
    );
  }
}

/// Sheet allowing teachers to import sections & questions from an earlier
/// lesson in the same classroom (`eduvia-web` Import from Another Lesson).
class ImportFromLessonSheet extends StatelessWidget {
  const ImportFromLessonSheet({
    super.key,
    required this.lessons,
    required this.currentLessonId,
    required this.isLoading,
    required this.onSelectLesson,
  });

  final List<Lesson> lessons;
  final String currentLessonId;
  final bool isLoading;
  final void Function(String sourceLessonId) onSelectLesson;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final candidates = lessons
        .where((l) => l.id != currentLessonId)
        .toList(growable: false);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Import from another lesson',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: Loader()),
              )
            else if (candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No other lessons in this classroom yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final lesson = candidates[idx];
                    final dt = lesson.scheduledAt.toLocal();
                    final label =
                        '${dt.day}/${dt.month}/${dt.year} · ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(color: pallet.border),
                      ),
                      leading: Icon(
                        Icons.library_books_outlined,
                        color: pallet.primary,
                      ),
                      title: Text(
                        'Lesson · $label',
                        style: theme.textTheme.labelLarge,
                      ),
                      subtitle: Text(
                        '${lesson.durationMins} mins · ${lesson.status.label}',
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.download_rounded, size: 18),
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelectLesson(lesson.id);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
