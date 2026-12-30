/// Purpose:
///   Bottom sheet controlling board surface style (`Whiteboard`, `Blackboard`,
///   `Notebook`, `Grid`), canvas zoom controls with reset, and horizontal scroll lock.
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'board_dock_primitives.dart';

void showBoardSettingsSheet(
  BuildContext context,
  BoardCanvasController controller,
) {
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
                  BoardSurfaceChoiceChip(
                    label: 'Whiteboard',
                    selected:
                        controller.surfaceStyle == BoardSurfaceStyle.whiteboard ||
                            controller.surfaceStyle == BoardSurfaceStyle.blank,
                    onTap: () => controller
                        .setSurfaceStyle(BoardSurfaceStyle.whiteboard),
                  ),
                  BoardSurfaceChoiceChip(
                    label: 'Blackboard',
                    selected:
                        controller.surfaceStyle == BoardSurfaceStyle.blackboard,
                    onTap: () => controller
                        .setSurfaceStyle(BoardSurfaceStyle.blackboard),
                  ),
                  BoardSurfaceChoiceChip(
                    label: 'Notebook',
                    selected:
                        controller.surfaceStyle == BoardSurfaceStyle.notebook,
                    onTap: () =>
                        controller.setSurfaceStyle(BoardSurfaceStyle.notebook),
                  ),
                  BoardSurfaceChoiceChip(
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
                    onPressed: () => controller.setZoom(controller.zoom - 0.15),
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
                    onPressed: () => controller.setZoom(controller.zoom + 0.15),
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
