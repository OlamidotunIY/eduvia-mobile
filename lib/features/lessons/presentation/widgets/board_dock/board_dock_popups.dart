import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:flutter/material.dart';

enum BoardDockPopupPanel { none, stroke, eraser, palette }

/// Contextual popover card above [BoardInstrumentDock] for stroke settings,
/// eraser mode/size, and canvas background presets.
class BoardDockContextualPopupCard extends StatelessWidget {
  const BoardDockContextualPopupCard({
    super.key,
    required this.panel,
    required this.toolKey,
    required this.controller,
    required this.onClose,
  });

  final BoardDockPopupPanel panel;
  final String toolKey;
  final BoardCanvasController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final width = math.min(316.0, MediaQuery.sizeOf(context).width - 28);

    return Material(
      color: pallet.card,
      elevation: 8,
      shadowColor: pallet.foreground.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: pallet.border),
        ),
        child: switch (panel) {
          BoardDockPopupPanel.palette => _buildPalettePopup(theme, pallet),
          BoardDockPopupPanel.eraser => _buildEraserPopup(theme, pallet),
          BoardDockPopupPanel.stroke => _buildStrokePopup(theme, pallet),
          BoardDockPopupPanel.none => const SizedBox.shrink(),
        },
      ),
    );
  }

  Widget _buildPalettePopup(ThemeData theme, AppPallet pallet) {
    final currentHex = controller.boardBgHex;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Board background',
                style: theme.textTheme.labelLarge,
              ),
            ),
            IconButton(
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in BoardCanvasTokens.bgPresets)
              InkWell(
                onTap: () => controller.setBoardBgHex(preset.hex),
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: currentHex == preset.hex
                        ? pallet.primary.withValues(alpha: 0.12)
                        : pallet.muted,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: currentHex == preset.hex
                          ? pallet.primary
                          : pallet.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: preset.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: pallet.border),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(preset.label, style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEraserPopup(ThemeData theme, AppPallet pallet) {
    final previewDiameter =
        (BoardCanvasTokens.eraserLevelToRadiusRef(controller.eraserSize) *
                0.75)
            .clamp(12.0, 52.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Eraser settings', style: theme.textTheme.labelLarge),
            ),
            IconButton(
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _ModeChoiceButton(
                label: 'Partial',
                selected: controller.eraserMode == BoardEraserMode.partial,
                onTap: () => controller.setEraserMode(BoardEraserMode.partial),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModeChoiceButton(
                label: 'Whole stroke',
                selected: controller.eraserMode == BoardEraserMode.stroke,
                onTap: () => controller.setEraserMode(BoardEraserMode.stroke),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Container(
              width: previewDiameter,
              height: previewDiameter,
              decoration: BoxDecoration(
                color: BoardCanvasTokens.dusterFill,
                shape: BoxShape.circle,
                border: Border.all(
                  color: BoardCanvasTokens.dusterBorder,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Size', style: theme.textTheme.labelSmall),
            Expanded(
              child: Slider(
                value: controller.eraserSize.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (v) => controller.setEraserSize(v.round()),
              ),
            ),
            Text('${controller.eraserSize}', style: theme.textTheme.labelSmall),
          ],
        ),
      ],
    );
  }

  Widget _buildStrokePopup(ThemeData theme, AppPallet pallet) {
    final settings = controller.settingsFor(toolKey);
    final isDark = controller.isDarkSurface;
    final inks = isDark
        ? BoardCanvasTokens.darkInks
        : BoardCanvasTokens.lightInks;
    final inkHexes = isDark
        ? BoardCanvasTokens.darkInkHexes
        : BoardCanvasTokens.lightInkHexes;
    final activeColor = controller.resolveInkColor(
      colorIndex: settings.colorIndex,
      customHex: settings.customColorHex,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${toolKey[0].toUpperCase()}${toolKey.substring(1)} settings',
                style: theme.textTheme.labelLarge,
              ),
            ),
            if (toolKey == 'shape')
              FilterChip(
                label: const Text('Fill'),
                selected: settings.filled,
                onSelected: (v) => controller.setToolSettings(
                  toolKey,
                  settings.copyWith(filled: v),
                ),
              ),
            IconButton(
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 46,
          width: double.infinity,
          decoration: BoxDecoration(
            color: controller.effectiveBgColor,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: pallet.border),
          ),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _SCurvePreviewPainter(
                color: toolKey == 'highlighter'
                    ? activeColor.withValues(alpha: 0.4)
                    : activeColor,
                strokeWidth: BoardCanvasTokens.widthLevelToCanvasPx(
                  settings.widthLevel,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < inks.length; i++)
              GestureDetector(
                onTap: () => controller.setToolSettings(
                  toolKey,
                  settings.copyWith(
                    colorIndex: i,
                    customColorHex: inkHexes[i],
                  ),
                ),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: inks[i],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: settings.colorIndex == i &&
                              (settings.customColorHex == null ||
                                  settings.customColorHex == inkHexes[i])
                          ? pallet.primary
                          : pallet.border,
                      width: settings.colorIndex == i ? 2.5 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('Width', style: theme.textTheme.labelSmall),
            Expanded(
              child: Slider(
                value: settings.widthLevel.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (v) => controller.setToolSettings(
                  toolKey,
                  settings.copyWith(widthLevel: v.round()),
                ),
              ),
            ),
            Text(
              '${settings.widthLevel}',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ],
    );
  }
}

class _ModeChoiceButton extends StatelessWidget {
  const _ModeChoiceButton({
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
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? pallet.primary : pallet.muted,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? pallet.primaryForeground : pallet.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SCurvePreviewPainter extends CustomPainter {
  const _SCurvePreviewPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(16, size.height * 0.68)
      ..cubicTo(
        size.width * 0.34,
        size.height * 0.14,
        size.width * 0.66,
        size.height * 0.86,
        size.width - 16,
        size.height * 0.32,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = strokeWidth.clamp(1.5, 16.0)
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _SCurvePreviewPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
