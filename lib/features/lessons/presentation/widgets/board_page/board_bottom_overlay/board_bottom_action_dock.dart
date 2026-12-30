/// Purpose:
///   Right-side floating action dock inside [BoardBottomOverlay]: `+` Insert menu,
///   Lesson Guide, Board/Code/Split layout switcher, Chat, Lock Board Width, Settings,
///   LiveKit Mic/Cam controls, and Leave button.
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'board_dock_primitives.dart';
import 'board_settings_sheet.dart';

class BoardBottomActionDock extends StatelessWidget {
  const BoardBottomActionDock({
    super.key,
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
            if (isTeacher || isPlanOpen) ...[
              const SizedBox(width: 3),
              BoardDockIconButton(
                icon: LucideIcons.bookOpenText,
                tooltip: 'Lesson Guide',
                active: isPlanOpen,
                size: btnSize,
                iconSize: iconSize,
                onTap: onTogglePlan ?? () {},
              ),
            ],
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
            if (onToggleChat != null) ...[
              const SizedBox(width: 3),
              BoardDockIconButton(
                icon: LucideIcons.messageSquare,
                tooltip: 'Classroom Chat',
                active: isChatOpen,
                size: btnSize,
                iconSize: iconSize,
                onTap: onToggleChat!,
              ),
            ],
            const SizedBox(width: 3),
            BoardDockIconButton(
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
            const SizedBox(width: 3),
            BoardDockIconButton(
              icon: LucideIcons.settings,
              tooltip: 'Board settings & zoom',
              active: false,
              size: btnSize,
              iconSize: iconSize,
              onTap: () => showBoardSettingsSheet(context, controller),
            ),
            Container(
              width: 1,
              height: 18,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: pallet.border.withValues(alpha: 0.8),
            ),
            BlocBuilder<BoardLiveKitCubit, BoardLiveKitState>(
              builder: (context, lkState) {
                final cubit = context.read<BoardLiveKitCubit>();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BoardLiveMediaButton(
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
                    BoardLiveMediaButton(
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
