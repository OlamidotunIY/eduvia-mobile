import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_media_objects_layer.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                                    : (resp.textContent ??
                                          (resp.imageUrl != null
                                              ? 'Handwritten attachment submitted'
                                              : 'No text submitted')),
                                style: theme.textTheme.bodyMedium,
                              ),
                              if (resp.imageUrl != null &&
                                  resp.imageUrl!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                if (resp.imageUrl!
                                    .toLowerCase()
                                    .contains('.pdf'))
                                  InkWell(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                    onTap: () => BoardPdfFullscreenViewer.show(
                                      context,
                                      url: resp.imageUrl!,
                                      title: 'Student Answer PDF',
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: pallet.card,
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.sm),
                                        border:
                                            Border.all(color: pallet.border),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            LucideIcons.fileText,
                                            size: 16,
                                            color: pallet.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          const Expanded(
                                            child: Text(
                                              'View handwritten PDF',
                                            ),
                                          ),
                                          Icon(
                                            LucideIcons.maximize2,
                                            size: 14,
                                            color: pallet.mutedForeground,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  GestureDetector(
                                    onTap: () => showDialog<void>(
                                      context: context,
                                      builder: (_) => Dialog(
                                        child: InteractiveViewer(
                                          child: Image.network(resp.imageUrl!),
                                        ),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.sm),
                                      child: Image.network(
                                        resp.imageUrl!,
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          height: 48,
                                          alignment: Alignment.center,
                                          child: Text(
                                            'Attachment preview unavailable',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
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
