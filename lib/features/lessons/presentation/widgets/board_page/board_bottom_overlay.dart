import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_instrument_dock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bottom Dock mirroring `eduvia-web`'s `lesson-board.page.tsx`:
/// - Left: [BoardModeSwitcher] (`Teach` | `Classwork` | `Assignment`)
/// - Center: [BoardInstrumentDock] (drawing tools)
/// - Right: [BoardBottomActionBar] (`+` insert menu, Guide, Surface Switcher,
///   Lock, Settings gear [Blank/Notebook + Zoom], LiveKit Mic/Cam, Leave)
class BoardBottomOverlay extends StatelessWidget {
  const BoardBottomOverlay({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.board,
    required this.isReadOnly,
    required this.maxWidth,
    this.isTeacher = false,
    this.isPlanOpen = false,
    this.isCodeOrSplit = false,
    this.onSwitchMode,
    this.onTogglePlan,
    this.onToggleLock,
    this.onAttachQuestion,
    this.onAddStickyNote,
    this.onImportFromLesson,
    this.onCycleSurfaceView,
    this.onLeaveSession,
  });

  final BoardCanvasController controller;
  final ScrollController scrollController;
  final LessonBoard board;
  final bool isReadOnly;
  final double maxWidth;
  final bool isTeacher;
  final bool isPlanOpen;
  final bool isCodeOrSplit;
  final ValueChanged<BoardMode>? onSwitchMode;
  final VoidCallback? onTogglePlan;
  final VoidCallback? onToggleLock;
  final VoidCallback? onAttachQuestion;
  final VoidCallback? onAddStickyNote;
  final VoidCallback? onImportFromLesson;
  final VoidCallback? onCycleSurfaceView;
  final VoidCallback? onLeaveSession;

  @override
  Widget build(BuildContext context) {
    final modeSwitcher = _BoardModeSwitcherPill(
      board: board,
      isTeacher: isTeacher,
      onSwitchMode: onSwitchMode,
    );

    final actionBar = _BoardBottomActionDock(
      controller: controller,
      board: board,
      isTeacher: isTeacher,
      isReadOnly: isReadOnly,
      isPlanOpen: isPlanOpen,
      isCodeOrSplit: isCodeOrSplit,
      onTogglePlan: onTogglePlan,
      onToggleLock: onToggleLock,
      onAttachQuestion: onAttachQuestion,
      onAddStickyNote: onAddStickyNote,
      onImportFromLesson: onImportFromLesson,
      onCycleSurfaceView: onCycleSurfaceView,
      onLeaveSession: onLeaveSession,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : maxWidth;

        if (effectiveWidth >= 820) {
          return Stack(
            children: [
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: SafeArea(
                  top: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      modeSwitcher,
                      if (!isReadOnly) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: BoardInstrumentDock(
                              controller: controller,
                              isReadOnly: isReadOnly,
                              isCompact: false,
                            ),
                          ),
                        ),
                      ] else
                        const Spacer(),
                      const SizedBox(width: 10),
                      actionBar,
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        // Compact phone / narrow landscape layout
        return Stack(
          children: [
            Positioned(
              left: 10,
              bottom: isReadOnly ? 12 : 70,
              child: SafeArea(top: false, child: modeSwitcher),
            ),
            Positioned(
              right: 10,
              bottom: isReadOnly ? 12 : 70,
              child: SafeArea(top: false, child: actionBar),
            ),
            if (!isReadOnly)
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: BoardInstrumentDock(
                      controller: controller,
                      isReadOnly: isReadOnly,
                      isCompact: true,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BoardModeSwitcherPill extends StatelessWidget {
  const _BoardModeSwitcherPill({
    required this.board,
    required this.isTeacher,
    this.onSwitchMode,
  });

  final LessonBoard board;
  final bool isTeacher;
  final ValueChanged<BoardMode>? onSwitchMode;

  static const _tabs = [
    BoardMode.teach,
    BoardMode.classwork,
    BoardMode.assignment,
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: pallet.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isTeacher
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final m in _tabs)
                  GestureDetector(
                    onTap: () => onSwitchMode?.call(m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: board.mode == m
                            ? pallet.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: board.mode == m
                              ? Colors.white
                              : pallet.mutedForeground,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pallet.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                board.mode.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: pallet.primary,
                ),
              ),
            ),
    );
  }
}

class _BoardBottomActionDock extends StatelessWidget {
  const _BoardBottomActionDock({
    required this.controller,
    required this.board,
    required this.isTeacher,
    required this.isReadOnly,
    required this.isPlanOpen,
    required this.isCodeOrSplit,
    this.onTogglePlan,
    this.onToggleLock,
    this.onAttachQuestion,
    this.onAddStickyNote,
    this.onImportFromLesson,
    this.onCycleSurfaceView,
    this.onLeaveSession,
  });

  final BoardCanvasController controller;
  final LessonBoard board;
  final bool isTeacher;
  final bool isReadOnly;
  final bool isPlanOpen;
  final bool isCodeOrSplit;
  final VoidCallback? onTogglePlan;
  final VoidCallback? onToggleLock;
  final VoidCallback? onAttachQuestion;
  final VoidCallback? onAddStickyNote;
  final VoidCallback? onImportFromLesson;
  final VoidCallback? onCycleSurfaceView;
  final VoidCallback? onLeaveSession;

  void _openSettingsSheet(BuildContext context) {
    final pallet = context.pallet;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: controller,
        builder: (ctx, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Board Settings',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Board Surface',
                  style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SurfaceChoiceChip(
                        label: 'Whiteboard / Blank',
                        selected: !controller.surfaceStyle.isNotebook,
                        onTap: () =>
                            controller.setSurfaceStyle(BoardSurfaceStyle.blank),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SurfaceChoiceChip(
                        label: 'Notebook',
                        selected: controller.surfaceStyle.isNotebook,
                        onTap: () => controller
                            .setSurfaceStyle(BoardSurfaceStyle.notebook),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Canvas Zoom (${(controller.zoom * 100).round()}%)',
                  style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: () =>
                          controller.setZoom(controller.zoom - 0.15),
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Expanded(
                      child: Center(
                        child: TextButton(
                          onPressed: () => controller.setZoom(1.0),
                          child: Text('${(controller.zoom * 100).round()}% · Reset'),
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: () =>
                          controller.setZoom(controller.zoom + 0.15),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                if (isTeacher && onToggleLock != null) ...[
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onToggleLock!();
                    },
                    icon: Icon(
                      board.isLocked
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded,
                    ),
                    label: Text(
                      board.isLocked ? 'Unlock Board' : 'Lock Board',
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

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final questionCount = board.questions.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: pallet.card.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isTeacher || !isReadOnly)
            PopupMenuButton<String>(
              tooltip: 'Add to board',
              onSelected: (value) {
                if (value == 'question') onAttachQuestion?.call();
                if (value == 'note') onAddStickyNote?.call();
                if (value == 'import') onImportFromLesson?.call();
                if (value == 'code') onCycleSurfaceView?.call();
              },
              itemBuilder: (_) => [
                if (isTeacher)
                  PopupMenuItem(
                    value: 'question',
                    child: Row(
                      children: [
                        Icon(
                          Icons.quiz_outlined,
                          size: 18,
                          color: pallet.primary,
                        ),
                        const SizedBox(width: 10),
                        const Text('Question bank'),
                        if (questionCount > 0) ...[
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: pallet.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$questionCount',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: pallet.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'note',
                  child: Row(
                    children: [
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 18,
                        color: Color(0xFFF59E0B),
                      ),
                      SizedBox(width: 10),
                      Text('Sticky note'),
                    ],
                  ),
                ),
                if (isTeacher)
                  const PopupMenuItem(
                    value: 'import',
                    child: Row(
                      children: [
                        Icon(
                          Icons.download_for_offline_outlined,
                          size: 18,
                          color: Color(0xFF0EA5E9),
                        ),
                        SizedBox(width: 10),
                        Text('Import from lesson'),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'code',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.code_rounded,
                        size: 18,
                        color: Color(0xFF8B5CF6),
                      ),
                      const SizedBox(width: 10),
                      Text(isCodeOrSplit ? 'Back to Board' : 'Code Studio'),
                    ],
                  ),
                ),
              ],
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: pallet.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: pallet.primary,
                    ),
                  ),
                  if (questionCount > 0 && isTeacher)
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: pallet.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$questionCount',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (isTeacher || isPlanOpen) ...[
            const SizedBox(width: 4),
            _ActionIconBtn(
              icon: Icons.menu_book_outlined,
              tooltip: 'Lesson Guide',
              active: isPlanOpen,
              onTap: onTogglePlan ?? () {},
            ),
          ],
          if (onCycleSurfaceView != null) ...[
            const SizedBox(width: 4),
            _ActionIconBtn(
              icon: isCodeOrSplit ? Icons.draw_outlined : Icons.code_rounded,
              tooltip: isCodeOrSplit ? 'Board view' : 'Code Studio / Split',
              active: isCodeOrSplit,
              onTap: onCycleSurfaceView!,
            ),
          ],
          const SizedBox(width: 4),
          _ActionIconBtn(
            icon: Icons.tune_rounded,
            tooltip: 'Board settings & zoom',
            active: false,
            onTap: () => _openSettingsSheet(context),
          ),
          Container(
            width: 1,
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            color: pallet.border.withValues(alpha: 0.8),
          ),
          BlocBuilder<BoardLiveKitCubit, BoardLiveKitState>(
            builder: (context, lkState) {
              final cubit = context.read<BoardLiveKitCubit>();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LiveMediaButton(
                    icon: lkState.isMicEnabled
                        ? Icons.mic_rounded
                        : Icons.mic_off_rounded,
                    active: lkState.isMicEnabled,
                    tooltip: lkState.isMicEnabled
                        ? 'Mute microphone'
                        : 'Unmute microphone',
                    onTap: cubit.toggleMic,
                  ),
                  const SizedBox(width: 4),
                  _LiveMediaButton(
                    icon: lkState.isCameraEnabled
                        ? Icons.videocam_rounded
                        : Icons.videocam_off_rounded,
                    active: lkState.isCameraEnabled,
                    tooltip: lkState.isCameraEnabled
                        ? 'Turn off camera'
                        : 'Turn on camera',
                    onTap: cubit.toggleCamera,
                  ),
                ],
              );
            },
          ),
          if (onLeaveSession != null) ...[
            const SizedBox(width: 4),
            Tooltip(
              message: 'Leave board',
              child: InkWell(
                onTap: onLeaveSession,
                borderRadius: BorderRadius.circular(11),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: pallet.destructive.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.call_end_rounded,
                    size: 17,
                    color: pallet.destructive,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SurfaceChoiceChip extends StatelessWidget {
  const _SurfaceChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? pallet.primary.withValues(alpha: 0.12)
              : pallet.muted.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? pallet.primary : pallet.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? pallet.primary : pallet.foreground,
          ),
        ),
      ),
    );
  }
}

class _ActionIconBtn extends StatelessWidget {
  const _ActionIconBtn({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: active
                ? pallet.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 18,
            color: active ? pallet.primary : pallet.foreground,
          ),
        ),
      ),
    );
  }
}

class _LiveMediaButton extends StatelessWidget {
  const _LiveMediaButton({
    required this.icon,
    required this.active,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF10B981).withValues(alpha: 0.14)
                : pallet.muted.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 17,
            color: active ? const Color(0xFF10B981) : pallet.mutedForeground,
          ),
        ),
      ),
    );
  }
}
