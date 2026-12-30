import 'dart:math' as math;

import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_insert_handlers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Spatial floating cards layer (`BoardQuestion` & `BoardSection`) inside the
/// board viewport, matching `eduvia-web`'s `BoardCanvasObjectsLayer`.
class BoardCanvasObjectsLayer extends StatefulWidget {
  const BoardCanvasObjectsLayer({
    super.key,
    required this.questions,
    required this.sections,
    required this.questionDetailsById,
    required this.myResponsesByQuestionId,
    required this.isTeacher,
    required this.isReadOnly,
    required this.cardsCollapsed,
    required this.onAnswerQuestion,
    required this.onOpenResponses,
    required this.onRemoveQuestion,
    required this.onEditSection,
    required this.onRemoveSection,
  });

  final List<BoardQuestion> questions;
  final List<BoardSection> sections;
  final Map<String, QuestionBankItem> questionDetailsById;
  final Map<String, StudentBoardResponse> myResponsesByQuestionId;
  final bool isTeacher;
  final bool isReadOnly;
  final bool cardsCollapsed;
  final void Function(BoardQuestion question, int index) onAnswerQuestion;
  final void Function(BoardQuestion question, int index) onOpenResponses;
  final void Function(BoardQuestion question) onRemoveQuestion;
  final void Function(BoardSection section) onEditSection;
  final void Function(BoardSection section) onRemoveSection;

  @override
  State<BoardCanvasObjectsLayer> createState() =>
      _BoardCanvasObjectsLayerState();
}

class _BoardCanvasObjectsLayerState extends State<BoardCanvasObjectsLayer> {
  final Map<String, Offset> _cardPositions = {};
  final Set<String> _minimizedIds = {};

  Offset _defaultPositionForQuestion(int index, double maxW) {
    return Offset(16.0, 84.0 + index * 142.0);
  }

  Offset _defaultPositionForSection(
    int index,
    double maxW,
    double cardW,
  ) {
    final rightX = math.max(16.0, maxW - cardW - 16.0);
    return Offset(rightX, 84.0 + index * 124.0);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cardsCollapsed ||
        (widget.questions.isEmpty && widget.sections.isEmpty)) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final isCompact = maxW < 600;
        final cardW = isCompact ? math.min(254.0, maxW - 32) : 292.0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < widget.questions.length; i++)
              _buildDraggableWrapper(
                keyId: 'q-${widget.questions[i].id}',
                defaultPos: _defaultPositionForQuestion(i, maxW),
                maxW: maxW,
                maxH: maxH,
                cardW: cardW,
                child: _OnBoardQuestionCard(
                  question: widget.questions[i],
                  index: i,
                  width: cardW,
                  minimized: _minimizedIds.contains('q-${widget.questions[i].id}'),
                  detail: widget.questionDetailsById[widget.questions[i].questionId],
                  myResponse: widget.myResponsesByQuestionId[widget.questions[i].id],
                  isTeacher: widget.isTeacher,
                  isReadOnly: widget.isReadOnly,
                  onToggleMinimize: () {
                    final key = 'q-${widget.questions[i].id}';
                    setState(() {
                      if (!_minimizedIds.add(key)) _minimizedIds.remove(key);
                    });
                  },
                  onAnswer: () =>
                      widget.onAnswerQuestion(widget.questions[i], i),
                  onResponses: () =>
                      widget.onOpenResponses(widget.questions[i], i),
                  onRemove: () => widget.onRemoveQuestion(widget.questions[i]),
                ),
              ),
            for (var i = 0; i < widget.sections.length; i++)
              _buildDraggableWrapper(
                keyId: 's-${widget.sections[i].id}',
                defaultPos: _defaultPositionForSection(i, maxW, cardW),
                maxW: maxW,
                maxH: maxH,
                cardW: cardW,
                child: _OnBoardSectionCard(
                  section: widget.sections[i],
                  width: cardW,
                  minimized: _minimizedIds.contains('s-${widget.sections[i].id}'),
                  isTeacher: widget.isTeacher,
                  onToggleMinimize: () {
                    final key = 's-${widget.sections[i].id}';
                    setState(() {
                      if (!_minimizedIds.add(key)) _minimizedIds.remove(key);
                    });
                  },
                  onEdit: () => widget.onEditSection(widget.sections[i]),
                  onRemove: () => widget.onRemoveSection(widget.sections[i]),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDraggableWrapper({
    required String keyId,
    required Offset defaultPos,
    required double maxW,
    required double maxH,
    required double cardW,
    required Widget child,
  }) {
    final pos = _cardPositions[keyId] ?? defaultPos;
    final maxX = math.max(8.0, maxW - cardW - 8).toDouble();
    final maxY = math.max(68.0, maxH - 120).toDouble();
    final clampedX = pos.dx.clamp(8.0, maxX).toDouble();
    final clampedY = pos.dy.clamp(68.0, maxY).toDouble();

    return Positioned(
      left: clampedX,
      top: clampedY,
      child: GestureDetector(
        onPanUpdate: (details) {
          final current = _cardPositions[keyId] ?? Offset(clampedX, clampedY);
          setState(() {
            _cardPositions[keyId] = Offset(
              (current.dx + details.delta.dx).clamp(8.0, maxX).toDouble(),
              (current.dy + details.delta.dy).clamp(68.0, maxY).toDouble(),
            );
          });
        },
        child: child,
      ),
    );
  }
}

class _OnBoardQuestionCard extends StatelessWidget {
  const _OnBoardQuestionCard({
    required this.question,
    required this.index,
    required this.width,
    required this.minimized,
    this.detail,
    this.myResponse,
    required this.isTeacher,
    required this.isReadOnly,
    required this.onToggleMinimize,
    required this.onAnswer,
    required this.onResponses,
    required this.onRemove,
  });

  final BoardQuestion question;
  final int index;
  final double width;
  final bool minimized;
  final QuestionBankItem? detail;
  final StudentBoardResponse? myResponse;
  final bool isTeacher;
  final bool isReadOnly;
  final VoidCallback onToggleMinimize;
  final VoidCallback onAnswer;
  final VoidCallback onResponses;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final stem = question.question?.stem ??
        detail?.stem ??
        'Attached classwork prompt #${index + 1}';

    return Material(
      color: pallet.card.withValues(alpha: 0.96),
      elevation: 4,
      shadowColor: pallet.foreground.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: pallet.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.drag_indicator_rounded,
                  size: 15,
                  color: pallet.mutedForeground,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        EduviaBadge(
                          label: 'Q${index + 1}',
                          variant: EduviaBadgeVariant.secondary,
                        ),
                        const SizedBox(width: 6),
                        EduviaBadge(
                          label: '${question.maxMarks} pts',
                          variant: EduviaBadgeVariant.outline,
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: onToggleMinimize,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      minimized
                          ? Icons.expand_more_rounded
                          : Icons.expand_less_rounded,
                      size: 16,
                      color: pallet.mutedForeground,
                    ),
                  ),
                ),
                if (isTeacher)
                  InkWell(
                    onTap: onRemove,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ),
              ],
            ),
            if (!minimized) ...[
              const SizedBox(height: 8),
              Text(
                stem,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (myResponse != null) ...[
                const SizedBox(height: 8),
                EduviaBadge(
                  label: myResponse!.isMarked
                      ? 'Graded ${myResponse!.marksAwarded}/${myResponse!.maxMarks ?? question.maxMarks}'
                      : 'Answered',
                  variant: myResponse!.isMarked
                      ? EduviaBadgeVariant.primarySoft
                      : EduviaBadgeVariant.secondary,
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (isTeacher)
                    FilledButton.tonalIcon(
                      onPressed: onResponses,
                      icon: const Icon(Icons.assignment_turned_in_outlined, size: 15),
                      label: const Text('Responses'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: isReadOnly && myResponse == null ? null : onAnswer,
                      icon: const Icon(Icons.edit_note_rounded, size: 16),
                      label: Text(
                        myResponse == null ? 'Answer' : 'View / Edit',
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OnBoardSectionCard extends StatelessWidget {
  const _OnBoardSectionCard({
    required this.section,
    required this.width,
    required this.minimized,
    required this.isTeacher,
    required this.onToggleMinimize,
    required this.onEdit,
    required this.onRemove,
  });

  final BoardSection section;
  final double width;
  final bool minimized;
  final bool isTeacher;
  final VoidCallback onToggleMinimize;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pdfMeta = parseBoardPdfSection(section.content);
    final isPdf = pdfMeta != null;
    final isNote = !isPdf && (section.type == 'note' || section.type == 'text');
    final isImage = section.type == 'image';

    final cardColor = isNote
        ? (isDark
              ? BoardCanvasTokens.stickyNoteDarkBg
              : BoardCanvasTokens.stickyNoteLightBg)
        : pallet.card.withValues(alpha: 0.96);
    final borderColor = isNote
        ? (isDark
              ? BoardCanvasTokens.stickyNoteDarkBorder
              : BoardCanvasTokens.stickyNoteLightBorder)
        : pallet.border;
    final textColor = isNote
        ? (isDark
              ? BoardCanvasTokens.stickyNoteDarkText
              : BoardCanvasTokens.stickyNoteLightText)
        : pallet.foreground;

    return Material(
      color: cardColor,
      elevation: 4,
      shadowColor: pallet.foreground.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: borderColor.withValues(alpha: 0.6)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.drag_indicator_rounded,
                  size: 15,
                  color: textColor.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    isNote
                        ? (section.isTeacherOnly
                              ? 'Private Note'
                              : 'Sticky Note')
                        : isImage
                        ? 'Board Image'
                        : isPdf
                        ? 'PDF Document'
                        : 'Attachment',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: onToggleMinimize,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      minimized
                          ? Icons.expand_more_rounded
                          : Icons.expand_less_rounded,
                      size: 16,
                      color: textColor,
                    ),
                  ),
                ),
                if (isTeacher && isNote)
                  InkWell(
                    onTap: onEdit,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 15,
                        color: textColor,
                      ),
                    ),
                  ),
                if (isTeacher)
                  InkWell(
                    onTap: onRemove,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 15,
                        color: textColor,
                      ),
                    ),
                  ),
              ],
            ),
            if (!minimized) ...[
              const SizedBox(height: 6),
              if (isImage)
                GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      child: InteractiveViewer(
                        child: Image.network(section.content),
                      ),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Image.network(
                      section.content,
                      height: 130,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 64,
                        alignment: Alignment.center,
                        child: Text(
                          'Image unavailable',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
                )
              else if (isPdf)
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: pdfMeta.url));
                    showSnackBar(
                      context,
                      'PDF link copied: ${pdfMeta.name}',
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: pallet.muted.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: pallet.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.fileText,
                          size: 18,
                          color: pallet.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pdfMeta.name,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          LucideIcons.copy,
                          size: 14,
                          color: pallet.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  section.content,
                  style: theme.textTheme.bodySmall?.copyWith(color: textColor),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
