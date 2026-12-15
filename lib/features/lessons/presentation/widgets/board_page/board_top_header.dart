import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:flutter/material.dart';

/// Top floating header bar for [LessonBoardPage] containing:
/// - [BoardTopLeftPill] (leave button, lesson title, status badge, saving indicator)
/// - [BoardTopRightActionsPill] (mode switcher, lock, attach question, notes/import, plan)
/// - Tablet Stylus-only toggle pill & live sync dot
class BoardTopHeaderBar extends StatelessWidget {
  const BoardTopHeaderBar({
    super.key,
    this.lesson,
    required this.board,
    required this.canvasController,
    required this.isTeacher,
    required this.isCompact,
    required this.isSavingCanvas,
    required this.isRealtimeConnected,
    required this.isPlanOpen,
    required this.isFullscreen,
    required this.cardsCollapsed,
    required this.totalPinnedCount,
    required this.onBack,
    required this.onSwitchMode,
    required this.onToggleLock,
    required this.onAttachQuestion,
    required this.onAddStickyNote,
    required this.onImportFromLesson,
    required this.onTogglePlan,
    required this.onToggleCards,
    required this.onToggleFullscreen,
  });

  final Lesson? lesson;
  final LessonBoard board;
  final BoardCanvasController canvasController;
  final bool isTeacher;
  final bool isCompact;
  final bool isSavingCanvas;
  final bool isRealtimeConnected;
  final bool isPlanOpen;
  final bool isFullscreen;
  final bool cardsCollapsed;
  final int totalPinnedCount;
  final VoidCallback onBack;
  final ValueChanged<BoardMode> onSwitchMode;
  final VoidCallback onToggleLock;
  final VoidCallback onAttachQuestion;
  final VoidCallback onAddStickyNote;
  final VoidCallback onImportFromLesson;
  final VoidCallback onTogglePlan;
  final VoidCallback onToggleCards;
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isCompact ? 120 : 260),
              child: BoardTopLeftPill(
                lesson: lesson,
                isSavingCanvas: isSavingCanvas,
                isCompact: isCompact,
                onBack: onBack,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: BoardTopRightActionsPill(
                    board: board,
                    isTeacher: isTeacher,
                    isCompact: isCompact,
                    isFullscreen: isFullscreen,
                    isPlanOpen: isPlanOpen,
                    cardsCollapsed: cardsCollapsed,
                    totalPinnedCount: totalPinnedCount,
                    onSwitchMode: onSwitchMode,
                    onToggleLock: onToggleLock,
                    onAttachQuestion: onAttachQuestion,
                    onAddStickyNote: onAddStickyNote,
                    onImportFromLesson: onImportFromLesson,
                    onTogglePlan: onTogglePlan,
                    onToggleCards: onToggleCards,
                    onToggleFullscreen: onToggleFullscreen,
                  ),
                ),
              ),
            ),
            if (context.isTabletDevice) ...[
              const SizedBox(width: 6),
              _BoardStylusTogglePill(controller: canvasController),
            ],
            const SizedBox(width: 6),
            Tooltip(
              message: isRealtimeConnected
                  ? 'Live sync connected'
                  : 'Connecting live sync…',
              child: Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isRealtimeConnected
                      ? const Color(0xFF10B981)
                      : const Color(0xFFF59E0B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardStylusTogglePill extends StatelessWidget {
  const _BoardStylusTogglePill({required this.controller});
  final BoardCanvasController controller;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Tooltip(
        message: controller.stylusOnly
            ? 'Stylus-only drawing ON (fingers pan)'
            : 'Enable Stylus-only drawing',
        child: Material(
          color: controller.stylusOnly
              ? pallet.primary
              : pallet.card.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => controller.setStylusOnly(!controller.stylusOnly),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_rounded,
                    size: 15,
                    color:
                        controller.stylusOnly ? Colors.white : pallet.foreground,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Stylus',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: controller.stylusOnly
                          ? Colors.white
                          : pallet.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-left floating pill showing close button, lesson title, status, and save state.
class BoardTopLeftPill extends StatelessWidget {
  const BoardTopLeftPill({
    super.key,
    this.lesson,
    required this.isSavingCanvas,
    required this.isCompact,
    required this.onBack,
  });

  final Lesson? lesson;
  final bool isSavingCanvas;
  final bool isCompact;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final dt = lesson?.scheduledAt.toLocal();
    final title = dt != null
        ? 'Board · ${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'
        : 'Lesson Board';

    return Material(
      color: pallet.card.withValues(alpha: 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: pallet.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onBack,
              tooltip: 'Leave board',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
            Flexible(
              child: Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!isCompact && lesson != null) ...[
              const SizedBox(width: 8),
              EduviaBadge(
                label: lesson!.status.label,
                variant: lesson!.status == LessonStatus.live
                    ? EduviaBadgeVariant.primarySoft
                    : EduviaBadgeVariant.secondary,
              ),
            ],
            if (!isCompact && isSavingCanvas) ...[
              const SizedBox(width: 6),
              Text(
                'Saving…',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
            ],
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

/// Top-right floating pill with mode switcher, teacher tools, plan toggle, and split/code toggle.
class BoardTopRightActionsPill extends StatelessWidget {
  const BoardTopRightActionsPill({
    super.key,
    required this.board,
    required this.isTeacher,
    required this.isCompact,
    required this.isFullscreen,
    required this.isPlanOpen,
    required this.cardsCollapsed,
    required this.totalPinnedCount,
    required this.onSwitchMode,
    required this.onToggleLock,
    required this.onAttachQuestion,
    required this.onAddStickyNote,
    required this.onImportFromLesson,
    required this.onTogglePlan,
    required this.onToggleCards,
    required this.onToggleFullscreen,
  });

  final LessonBoard board;
  final bool isTeacher;
  final bool isCompact;
  final bool isFullscreen;
  final bool isPlanOpen;
  final bool cardsCollapsed;
  final int totalPinnedCount;
  final ValueChanged<BoardMode> onSwitchMode;
  final VoidCallback onToggleLock;
  final VoidCallback onAttachQuestion;
  final VoidCallback onAddStickyNote;
  final VoidCallback onImportFromLesson;
  final VoidCallback onTogglePlan;
  final VoidCallback onToggleCards;
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final transitions = BoardMode.allowedTransitions(board.mode);

    return Material(
      color: pallet.card.withValues(alpha: 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: pallet.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isTeacher)
              PopupMenuButton<BoardMode>(
                tooltip: 'Switch board mode',
                onSelected: onSwitchMode,
                itemBuilder: (_) => [
                  for (final m in transitions)
                    PopupMenuItem(
                      value: m,
                      child: Text(m.label, style: theme.textTheme.bodyMedium),
                    ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        board.mode.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(board.mode.label, style: theme.textTheme.labelMedium),
              ),
            if (isTeacher && !isCompact) ...[
              IconButton(
                onPressed: onToggleLock,
                tooltip: board.isLocked ? 'Unlock board' : 'Lock board',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: Icon(
                  board.isLocked
                      ? Icons.lock_rounded
                      : Icons.lock_open_rounded,
                  size: 17,
                  color: board.isLocked ? pallet.destructive : pallet.foreground,
                ),
              ),
              IconButton(
                onPressed: onAttachQuestion,
                tooltip: 'Attach question',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.quiz_outlined, size: 18),
              ),
              PopupMenuButton<String>(
                tooltip: 'Add or import content',
                onSelected: (value) {
                  if (value == 'note') onAddStickyNote();
                  if (value == 'import') onImportFromLesson();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'note',
                    child: Text(
                      'Add sticky note',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'import',
                    child: Text(
                      'Import from another lesson',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.add_box_outlined, size: 18),
                ),
              ),
            ],
            TextButton.icon(
              onPressed: onTogglePlan,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                backgroundColor: isPlanOpen
                    ? pallet.primary.withValues(alpha: 0.12)
                    : null,
              ),
              icon: Icon(
                Icons.menu_book_outlined,
                size: 16,
                color: isPlanOpen ? pallet.primary : pallet.foreground,
              ),
              label: Text(
                'Plan',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isPlanOpen ? pallet.primary : pallet.foreground,
                ),
              ),
            ),
            if (totalPinnedCount > 0)
              InkWell(
                onTap: onToggleCards,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: cardsCollapsed
                        ? pallet.primary.withValues(alpha: 0.12)
                        : pallet.muted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    cardsCollapsed ? '+$totalPinnedCount' : '$totalPinnedCount',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cardsCollapsed ? pallet.primary : pallet.foreground,
                    ),
                  ),
                ),
              ),
            if (isTeacher && isCompact)
              PopupMenuButton<String>(
                tooltip: 'Board teacher tools',
                onSelected: (value) {
                  if (value == 'lock') onToggleLock();
                  if (value == 'question') onAttachQuestion();
                  if (value == 'note') onAddStickyNote();
                  if (value == 'import') onImportFromLesson();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'lock',
                    child: Text(
                      board.isLocked ? 'Unlock board' : 'Lock board',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'question',
                    child: Text(
                      'Attach question',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'note',
                    child: Text(
                      'Add sticky note',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'import',
                    child: Text(
                      'Import from another lesson',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.more_vert_rounded, size: 18),
                ),
              ),
            IconButton(
              onPressed: onToggleFullscreen,
              tooltip: isFullscreen ? 'Exit fullscreen' : 'Fullscreen board',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              padding: EdgeInsets.zero,
              icon: Icon(
                isFullscreen
                    ? Icons.fullscreen_exit_rounded
                    : Icons.fullscreen_rounded,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
