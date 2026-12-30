/// Purpose:
///   Exact 2-panel Web-parity board overlay combining [BoardVerticalToolbar] on the
///   left edge and the space-between bottom bar ([BoardModeSwitcherPill] +
///   [BoardBottomActionDock]).
library;

import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_vertical_toolbar.dart';
import 'package:flutter/material.dart';

import 'board_bottom_overlay/board_bottom_action_dock.dart';
import 'board_bottom_overlay/board_mode_switcher_pill.dart';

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
  final String surfaceViewKey;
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
    final isCompact = maxWidth < 600 || media.textScaler.scale(14) > 16;

    final modeSwitcher = BoardModeSwitcherPill(
      board: board,
      isTeacher: isTeacher,
      compact: isCompact,
      onSwitchMode: onSwitchMode,
    );

    final actionBar = BoardBottomActionDock(
      controller: controller,
      board: board,
      isTeacher: isTeacher,
      isReadOnly: isReadOnly,
      isPlanOpen: isPlanOpen,
      isChatOpen: isChatOpen,
      surfaceViewKey: surfaceViewKey,
      compact: isCompact,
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
