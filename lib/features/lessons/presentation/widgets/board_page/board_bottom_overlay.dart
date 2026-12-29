import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_vertical_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Exact 2-Panel Web-Parity Board Overlay:
/// 1. Left-Edge Vertical Drawing Toolbar ([BoardVerticalToolbar])
/// 2. Bottom Bar justified space-between:
///    - Left: Mode Switcher (`Teach` | `Classwork` | `Assignment`)
///    - Right: Action Dock (`+` Insert menu opening ABOVE toolbar, Lesson Guide,
///      Workspace Layout [Board / Code / Split], Classroom Chat, Lock Board Width,
///      Settings [4 surfaces + Zoom w/ Reset + Lock Board Width], LiveKit Mic/Cam, Leave).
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
    this.isChatOpen = false,
    this.surfaceViewKey = 'board',
    this.onSwitchMode,
    this.onTogglePlan,
    this.onToggleChat,
    this.onAttachQuestion,
    this.onInsertImage,
    this.onInsertPdf,
    this.onInsertCodeBlock,
    this.onInsertGraph,
    this.onSelectSurfaceView,
    this.onLeaveSession,
  });

  final BoardCanvasController controller;
  final ScrollController scrollController;
  final LessonBoard board;
  final bool isReadOnly;
  final double maxWidth;
  final bool isTeacher;
  final bool isPlanOpen;
  final bool isChatOpen;
  final String surfaceViewKey; // 'board' | 'code' | 'split'
  final ValueChanged<BoardMode>? onSwitchMode;
  final VoidCallback? onTogglePlan;
  final VoidCallback? onToggleChat;
  final VoidCallback? onAttachQuestion;
  final VoidCallback? onInsertImage;
  final VoidCallback? onInsertPdf;
  final VoidCallback? onInsertCodeBlock;
  final VoidCallback? onInsertGraph;
  final ValueChanged<String>? onSelectSurfaceView;
  final VoidCallback? onLeaveSession;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isLargeFontOrCompact =
        maxWidth < 600 || media.textScaler.scale(14) > 16;

    final modeSwitcher = _BoardModeSwitcherPill(
      board: board,
      isTeacher: isTeacher,
      compact: isLargeFontOrCompact,
      onSwitchMode: onSwitchMode,
    );

    final actionBar = _BoardBottomActionDock(
      controller: controller,
      board: board,
      isTeacher: isTeacher,
      isReadOnly: isReadOnly,
      isPlanOpen: isPlanOpen,
      isChatOpen: isChatOpen,
      surfaceViewKey: surfaceViewKey,
      compact: isLargeFontOrCompact,
      onTogglePlan: onTogglePlan,
      onToggleChat: onToggleChat,
      onAttachQuestion: onAttachQuestion,
      onInsertImage: onInsertImage,
      onInsertPdf: onInsertPdf,
      onInsertCodeBlock: onInsertCodeBlock,
      onInsertGraph: onInsertGraph,
      onSelectSurfaceView: onSelectSurfaceView,
      onLeaveSession: onLeaveSession,
    );

    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: 1.05),
      ),
      child: Stack(
        children: [
          if (!isReadOnly)
            Positioned(
              left: 10,
              top: 0,
              bottom: 64,
              child: SafeArea(
                right: false,
                bottom: false,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BoardVerticalToolbar(
                    controller: controller,
                    isReadOnly: isReadOnly,
                  ),
                ),
              ),
            ),

          // Bottom toolbar sits strictly ON TOP of board with full SafeArea bottom inset
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: SafeArea(
              top: false,
              child: maxWidth >= 600
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        modeSwitcher,
                        const SizedBox(width: 12),
                        Flexible(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: actionBar,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: modeSwitcher,
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: actionBar,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardModeSwitcherPill extends StatelessWidget {
  const _BoardModeSwitcherPill({
    required this.board,
    required this.isTeacher,
    required this.compact,
    this.onSwitchMode,
  });

  final LessonBoard board;
  final bool isTeacher;
  final bool compact;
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
      padding: EdgeInsets.all(compact ? 3 : 4),
      decoration: BoxDecoration(
        color: pallet.card.withValues(alpha: 0.95),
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
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 11,
                        vertical: compact ? 5 : 6,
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
                          fontSize: compact ? 11 : 11.5,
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
    required this.isChatOpen,
    required this.surfaceViewKey,
    required this.compact,
    this.onTogglePlan,
    this.onToggleChat,
    this.onAttachQuestion,
    this.onInsertImage,
    this.onInsertPdf,
    this.onInsertCodeBlock,
    this.onInsertGraph,
    this.onSelectSurfaceView,
    this.onLeaveSession,
  });

  final BoardCanvasController controller;
  final LessonBoard board;
  final bool isTeacher;
  final bool isReadOnly;
  final bool isPlanOpen;
  final bool isChatOpen;
  final String surfaceViewKey;
  final bool compact;
  final VoidCallback? onTogglePlan;
  final VoidCallback? onToggleChat;
  final VoidCallback? onAttachQuestion;
  final VoidCallback? onInsertImage;
  final VoidCallback? onInsertPdf;
  final VoidCallback? onInsertCodeBlock;
  final VoidCallback? onInsertGraph;
  final ValueChanged<String>? onSelectSurfaceView;
  final VoidCallback? onLeaveSession;

  void _openSettingsSheet(BuildContext context) {
    final pallet = context.pallet;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.52,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (ctx, scrollCtrl) => ListenableBuilder(
          listenable: controller,
          builder: (ctx, _) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Board Settings',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Board Surface',
                  style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.1,
                  children: [
                    _SurfaceChoiceChip(
                      label: 'Whiteboard',
                      selected:
                          controller.surfaceStyle == BoardSurfaceStyle.whiteboard ||
                              controller.surfaceStyle == BoardSurfaceStyle.blank,
                      onTap: () => controller
                          .setSurfaceStyle(BoardSurfaceStyle.whiteboard),
                    ),
                    _SurfaceChoiceChip(
                      label: 'Blackboard',
                      selected:
                          controller.surfaceStyle == BoardSurfaceStyle.blackboard,
                      onTap: () => controller
                          .setSurfaceStyle(BoardSurfaceStyle.blackboard),
                    ),
                    _SurfaceChoiceChip(
                      label: 'Notebook',
                      selected:
                          controller.surfaceStyle == BoardSurfaceStyle.notebook,
                      onTap: () =>
                          controller.setSurfaceStyle(BoardSurfaceStyle.notebook),
                    ),
                    _SurfaceChoiceChip(
                      label: 'Grid',
                      selected: controller.surfaceStyle == BoardSurfaceStyle.grid,
                      onTap: () =>
                          controller.setSurfaceStyle(BoardSurfaceStyle.grid),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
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
                      tooltip: 'Zoom out',
                      onPressed: () =>
                          controller.setZoom(controller.zoom - 0.15),
                      icon: const Icon(LucideIcons.minus, size: 16),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          '${(controller.zoom * 100).round()}%',
                          style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: 'Zoom in',
                      onPressed: () =>
                          controller.setZoom(controller.zoom + 0.15),
                      icon: const Icon(LucideIcons.plus, size: 16),
                    ),
                    const SizedBox(width: 6),
                    IconButton.outlined(
                      tooltip: 'Reset zoom',
                      onPressed: () => controller.setZoom(1.0),
                      icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: controller.toggleLockBoardWidth,
                  icon: Icon(
                    controller.lockBoardWidth
                        ? LucideIcons.lock
                        : LucideIcons.lockOpen,
                    size: 16,
                  ),
                  label: Text(
                    controller.lockBoardWidth
                        ? 'Board Width Locked (Unlock)'
                        : 'Lock Board Width',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Locks horizontal scrolling so you only scroll vertically.',
                  style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                ),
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
    final btnSize = compact ? 31.0 : 34.0;
    final iconSize = compact ? 16.0 : 17.5;

    final layoutIcon = switch (surfaceViewKey) {
      'code' => LucideIcons.terminal,
      'split' => LucideIcons.columns2,
      _ => LucideIcons.penLine,
    };

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 6, vertical: 4),
        decoration: BoxDecoration(
          color: pallet.card.withValues(alpha: 0.96),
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
            // 1. Insert (+) popup — positioned ABOVE the toolbar
            if (isTeacher || !isReadOnly)
              PopupMenuButton<String>(
                tooltip: 'Insert onto board',
                position: PopupMenuPosition.over,
                offset: const Offset(0, -255),
                onSelected: (value) {
                  switch (value) {
                    case 'question':
                      onAttachQuestion?.call();
                    case 'image':
                      onInsertImage?.call();
                    case 'pdf':
                      onInsertPdf?.call();
                    case 'code':
                      onInsertCodeBlock?.call();
                    case 'graph':
                      onInsertGraph?.call();
                  }
                },
                itemBuilder: (_) => [
                  if (isTeacher)
                    PopupMenuItem(
                      value: 'question',
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.fileQuestionMark,
                            size: 16,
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
                    value: 'image',
                    child: Row(
                      children: [
                        Icon(LucideIcons.imagePlus, size: 16),
                        SizedBox(width: 10),
                        Text('Image'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'pdf',
                    child: Row(
                      children: [
                        Icon(LucideIcons.fileText, size: 16),
                        SizedBox(width: 10),
                        Text('PDF document'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'code',
                    child: Row(
                      children: [
                        Icon(LucideIcons.codeXml, size: 16),
                        SizedBox(width: 10),
                        Text('Code block'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'graph',
                    child: Row(
                      children: [
                        Icon(LucideIcons.chartLine, size: 16),
                        SizedBox(width: 10),
                        Text('Interactive graph'),
                      ],
                    ),
                  ),
                ],
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: btnSize,
                      height: btnSize,
                      decoration: BoxDecoration(
                        color: pallet.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        LucideIcons.plus,
                        size: iconSize,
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

            // 2. Teacher's Lesson Guide drawer
            if (isTeacher || isPlanOpen) ...[
              const SizedBox(width: 3),
              _ActionIconBtn(
                icon: LucideIcons.bookOpenText,
                tooltip: 'Lesson Guide',
                active: isPlanOpen,
                size: btnSize,
                iconSize: iconSize,
                onTap: onTogglePlan ?? () {},
              ),
            ],

            // 3. Layout mode popup (Board Only / Code Studio / Split Screen) ABOVE toolbar
            if (onSelectSurfaceView != null) ...[
              const SizedBox(width: 3),
              PopupMenuButton<String>(
                tooltip: 'Workspace layout',
                position: PopupMenuPosition.over,
                offset: const Offset(0, -165),
                initialValue: surfaceViewKey,
                onSelected: onSelectSurfaceView,
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                    value: 'board',
                    checked: surfaceViewKey == 'board',
                    child: const Row(
                      children: [
                        Icon(LucideIcons.penLine, size: 15),
                        SizedBox(width: 8),
                        Text('Board Only'),
                      ],
                    ),
                  ),
                  CheckedPopupMenuItem(
                    value: 'code',
                    checked: surfaceViewKey == 'code',
                    child: const Row(
                      children: [
                        Icon(LucideIcons.terminal, size: 15),
                        SizedBox(width: 8),
                        Text('Code Studio'),
                      ],
                    ),
                  ),
                  CheckedPopupMenuItem(
                    value: 'split',
                    checked: surfaceViewKey == 'split',
                    child: const Row(
                      children: [
                        Icon(LucideIcons.columns2, size: 15),
                        SizedBox(width: 8),
                        Text('Split Screen'),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  width: btnSize,
                  height: btnSize,
                  decoration: BoxDecoration(
                    color: surfaceViewKey != 'board'
                        ? pallet.primary.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    layoutIcon,
                    size: iconSize,
                    color: surfaceViewKey != 'board'
                        ? pallet.primary
                        : pallet.foreground,
                  ),
                ),
              ),
            ],

            // 4. Classroom Chat drawer
            if (onToggleChat != null) ...[
              const SizedBox(width: 3),
              _ActionIconBtn(
                icon: LucideIcons.messageSquare,
                tooltip: 'Classroom Chat',
                active: isChatOpen,
                size: btnSize,
                iconSize: iconSize,
                onTap: onToggleChat!,
              ),
            ],

            // 5. Lock Board Width (horizontal scroll lock only)
            const SizedBox(width: 3),
            _ActionIconBtn(
              icon: controller.lockBoardWidth
                  ? LucideIcons.lock
                  : LucideIcons.lockOpen,
              tooltip: controller.lockBoardWidth
                  ? 'Unlock horizontal scroll'
                  : 'Lock horizontal scroll',
              active: controller.lockBoardWidth,
              size: btnSize,
              iconSize: iconSize,
              onTap: controller.toggleLockBoardWidth,
            ),

            // 6. Settings gear
            const SizedBox(width: 3),
            _ActionIconBtn(
              icon: LucideIcons.settings,
              tooltip: 'Board settings & zoom',
              active: false,
              size: btnSize,
              iconSize: iconSize,
              onTap: () => _openSettingsSheet(context),
            ),

            Container(
              width: 1,
              height: 18,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: pallet.border.withValues(alpha: 0.8),
            ),

            // 7. LiveKit Mic & Camera
            BlocBuilder<BoardLiveKitCubit, BoardLiveKitState>(
              builder: (context, lkState) {
                final cubit = context.read<BoardLiveKitCubit>();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LiveMediaButton(
                      icon: lkState.isMicEnabled
                          ? LucideIcons.mic
                          : LucideIcons.micOff,
                      active: lkState.isMicEnabled,
                      tooltip: lkState.isMicEnabled
                          ? 'Mute microphone'
                          : 'Unmute microphone',
                      size: btnSize,
                      iconSize: iconSize,
                      onTap: cubit.toggleMic,
                    ),
                    const SizedBox(width: 3),
                    _LiveMediaButton(
                      icon: lkState.isCameraEnabled
                          ? LucideIcons.video
                          : LucideIcons.videoOff,
                      active: lkState.isCameraEnabled,
                      tooltip: lkState.isCameraEnabled
                          ? 'Turn off camera'
                          : 'Turn on camera',
                      size: btnSize,
                      iconSize: iconSize,
                      onTap: cubit.toggleCamera,
                    ),
                  ],
                );
              },
            ),

            // 8. Leave session
            if (onLeaveSession != null) ...[
              const SizedBox(width: 3),
              Tooltip(
                message: 'Leave board',
                child: InkWell(
                  onTap: onLeaveSession,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    width: btnSize,
                    height: btnSize,
                    decoration: BoxDecoration(
                      color: pallet.destructive.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      LucideIcons.phoneOff,
                      size: iconSize - 1,
                      color: pallet.destructive,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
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
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final double size;
  final double iconSize;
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
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: active
                ? pallet.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: iconSize,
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
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final String tooltip;
  final double size;
  final double iconSize;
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
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF10B981).withValues(alpha: 0.14)
                : pallet.muted.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: iconSize - 0.5,
            color: active ? const Color(0xFF10B981) : pallet.mutedForeground,
          ),
        ),
      ),
    );
  }
}
