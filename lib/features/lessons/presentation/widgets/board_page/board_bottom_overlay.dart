import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_instrument_dock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bottom HUD (zoom/pan/notebook controls), floating [BoardInstrumentDock],
/// and `eduvia-web`-parity compact action dock (`+` insert menu, Surface switcher,
/// LiveKit Mic/Camera toggles) positioned responsively for wide tablets vs phones.
class BoardBottomOverlay extends StatelessWidget {
  const BoardBottomOverlay({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.isReadOnly,
    required this.maxWidth,
    this.isTeacher = false,
    this.questionCount = 0,
    this.onAttachQuestion,
    this.onAddStickyNote,
    this.onImportFromLesson,
    this.onCycleSurfaceView,
    this.isCodeOrSplit = false,
  });

  final BoardCanvasController controller;
  final ScrollController scrollController;
  final bool isReadOnly;
  final double maxWidth;
  final bool isTeacher;
  final int questionCount;
  final VoidCallback? onAttachQuestion;
  final VoidCallback? onAddStickyNote;
  final VoidCallback? onImportFromLesson;
  final VoidCallback? onCycleSurfaceView;
  final bool isCodeOrSplit;

  @override
  Widget build(BuildContext context) {
    final actionDock = _BoardBottomActionDock(
      isTeacher: isTeacher,
      isReadOnly: isReadOnly,
      questionCount: questionCount,
      isCodeOrSplit: isCodeOrSplit,
      onAttachQuestion: onAttachQuestion,
      onAddStickyNote: onAddStickyNote,
      onImportFromLesson: onImportFromLesson,
      onCycleSurfaceView: onCycleSurfaceView,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : maxWidth;
        if (effectiveWidth >= 760) {
          return Stack(
            children: [
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      BoardBottomLeftHud(
                        controller: controller,
                        scrollController: scrollController,
                        isReadOnly: isReadOnly,
                      ),
                      if (!isReadOnly) ...[
                        const SizedBox(width: 12),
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
                      actionDock,
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Stack(
          children: [
            Positioned(
              left: 10,
              bottom: isReadOnly ? 14 : 74,
              child: SafeArea(
                top: false,
                child: BoardBottomLeftHud(
                  controller: controller,
                  scrollController: scrollController,
                  isReadOnly: isReadOnly,
                ),
              ),
            ),
            Positioned(
              right: 10,
              bottom: isReadOnly ? 14 : 74,
              child: SafeArea(top: false, child: actionDock),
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

class _BoardBottomActionDock extends StatelessWidget {
  const _BoardBottomActionDock({
    required this.isTeacher,
    required this.isReadOnly,
    required this.questionCount,
    required this.isCodeOrSplit,
    this.onAttachQuestion,
    this.onAddStickyNote,
    this.onImportFromLesson,
    this.onCycleSurfaceView,
  });

  final bool isTeacher;
  final bool isReadOnly;
  final int questionCount;
  final bool isCodeOrSplit;
  final VoidCallback? onAttachQuestion;
  final VoidCallback? onAddStickyNote;
  final VoidCallback? onImportFromLesson;
  final VoidCallback? onCycleSurfaceView;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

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
              itemBuilder: (ctx) => [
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
                PopupMenuItem(
                  value: 'note',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sticky_note_2_outlined,
                        size: 18,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 10),
                      const Text('Sticky note'),
                    ],
                  ),
                ),
                if (isTeacher)
                  PopupMenuItem(
                    value: 'import',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.download_for_offline_outlined,
                          size: 18,
                          color: Color(0xFF0EA5E9),
                        ),
                        const SizedBox(width: 10),
                        const Text('Import from lesson'),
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
          if (onCycleSurfaceView != null) ...[
            const SizedBox(width: 4),
            Tooltip(
              message: isCodeOrSplit ? 'Board view' : 'Code Studio / Split',
              child: InkWell(
                onTap: onCycleSurfaceView,
                borderRadius: BorderRadius.circular(11),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isCodeOrSplit
                        ? pallet.primary.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    isCodeOrSplit
                        ? Icons.draw_outlined
                        : Icons.code_rounded,
                    size: 18,
                    color: isCodeOrSplit ? pallet.primary : pallet.foreground,
                  ),
                ),
              ),
            ),
          ],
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
        ],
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
