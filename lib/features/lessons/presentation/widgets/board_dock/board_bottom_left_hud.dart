import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_dock/board_dock_buttons.dart';
import 'package:flutter/material.dart';

/// Floating bottom-left zoom, surface mode (`Blank` vs `Notebook`), and
/// back-to-top capsule mirroring `eduvia-web`.
class BoardBottomLeftHud extends StatelessWidget {
  const BoardBottomLeftHud({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.isReadOnly,
  });

  final BoardCanvasController controller;
  final ScrollController scrollController;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final zoomPct = (controller.zoom * 100).round();
        final isNotebook = controller.surfaceStyle.isNotebook;

        return Material(
          color: pallet.card.withValues(alpha: 0.94),
          elevation: 4,
          shadowColor: pallet.foreground.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isReadOnly) ...[
                  BoardMiniSegmentChip(
                    label: 'Blank',
                    selected: !isNotebook,
                    onTap: () =>
                        controller.setSurfaceStyle(BoardSurfaceStyle.blank),
                  ),
                  const SizedBox(width: 2),
                  BoardMiniSegmentChip(
                    label: isNotebook
                        ? 'Notebook (${controller.notebookPages}p)'
                        : 'Notebook',
                    selected: isNotebook,
                    onTap: () =>
                        controller.setSurfaceStyle(BoardSurfaceStyle.notebook),
                  ),
                  BoardDockDivider(color: pallet.border),
                ],
                IconButton(
                  onPressed: () => controller.setZoom(controller.zoom - 0.15),
                  tooltip: 'Zoom out',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.remove_rounded,
                    size: 16,
                    color: pallet.foreground,
                  ),
                ),
                InkWell(
                  onTap: () => controller.setZoom(1.0),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Text(
                      '$zoomPct%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => controller.setZoom(controller.zoom + 0.15),
                  tooltip: 'Zoom in',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: pallet.foreground,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (scrollController.hasClients) {
                      scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  tooltip: 'Back to top',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.vertical_align_top_rounded,
                    size: 16,
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
