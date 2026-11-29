import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:flutter/material.dart';

enum _PopupPanel { none, stroke, eraser, palette }

/// Floating bottom-center drawing dock and contextual tool settings overlay
/// mirroring `eduvia-web` (`board-canvas-panel.tsx`).
class BoardInstrumentDock extends StatefulWidget {
  const BoardInstrumentDock({
    super.key,
    required this.controller,
    required this.isReadOnly,
    this.isCompact = false,
  });

  final BoardCanvasController controller;
  final bool isReadOnly;
  final bool isCompact;

  @override
  State<BoardInstrumentDock> createState() => _BoardInstrumentDockState();
}

class _BoardInstrumentDockState extends State<BoardInstrumentDock> {
  _PopupPanel _openPanel = _PopupPanel.none;
  String _popupToolKey = 'pen';

  void _onToolTap(BoardDockToolId tool) {
    final ctrl = widget.controller;
    final alreadyActive = ctrl.activeTool == tool;
    ctrl.selectTool(tool);

    if (tool == BoardDockToolId.eraser) {
      setState(() {
        _openPanel = alreadyActive && _openPanel == _PopupPanel.eraser
            ? _PopupPanel.none
            : (alreadyActive ? _PopupPanel.eraser : _PopupPanel.none);
      });
      return;
    }

    if (_isStrokeConfigurable(tool)) {
      final key = ctrl.strokeToolKeyFor(tool);
      if (alreadyActive) {
        setState(() {
          if (_openPanel == _PopupPanel.stroke && _popupToolKey == key) {
            _openPanel = _PopupPanel.none;
          } else {
            _popupToolKey = key;
            _openPanel = _PopupPanel.stroke;
          }
        });
      } else if (_openPanel != _PopupPanel.none) {
        setState(() => _openPanel = _PopupPanel.none);
      }
      return;
    }

    if (_openPanel != _PopupPanel.none) {
      setState(() => _openPanel = _PopupPanel.none);
    }
  }

  void _onToolLongPress(BoardDockToolId tool) {
    final ctrl = widget.controller;
    ctrl.selectTool(tool);
    if (tool == BoardDockToolId.eraser) {
      setState(() => _openPanel = _PopupPanel.eraser);
    } else if (_isStrokeConfigurable(tool)) {
      setState(() {
        _popupToolKey = ctrl.strokeToolKeyFor(tool);
        _openPanel = _PopupPanel.stroke;
      });
    }
  }

  bool _isStrokeConfigurable(BoardDockToolId tool) {
    return switch (tool) {
      BoardDockToolId.pen ||
      BoardDockToolId.pencil ||
      BoardDockToolId.fountain ||
      BoardDockToolId.highlighter ||
      BoardDockToolId.line ||
      BoardDockToolId.arrow ||
      BoardDockToolId.rect ||
      BoardDockToolId.ellipse => true,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isReadOnly) {
      return const SizedBox.shrink();
    }

    final pallet = context.pallet;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final penDot = ctrl.resolveInkColor(
          colorIndex: ctrl.settingsFor('pen').colorIndex,
          customHex: ctrl.settingsFor('pen').customColorHex,
        );
        final pencilDot = ctrl.resolveInkColor(
          colorIndex: ctrl.settingsFor('pencil').colorIndex,
          customHex: ctrl.settingsFor('pencil').customColorHex,
        );
        final fountainDot = ctrl.resolveInkColor(
          colorIndex: ctrl.settingsFor('fountain').colorIndex,
          customHex: ctrl.settingsFor('fountain').customColorHex,
        );
        final hiDot = ctrl.resolveInkColor(
          colorIndex: ctrl.settingsFor('highlighter').colorIndex,
          customHex: ctrl.settingsFor('highlighter').customColorHex,
        );
        final shapeDot = ctrl.resolveInkColor(
          colorIndex: ctrl.settingsFor('shape').colorIndex,
          customHex: ctrl.settingsFor('shape').customColorHex,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_openPanel != _PopupPanel.none)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ContextualPopupCard(
                  panel: _openPanel,
                  toolKey: _popupToolKey,
                  controller: ctrl,
                  onClose: () => setState(() => _openPanel = _PopupPanel.none),
                ),
              ),
            Material(
              color: pallet.card.withValues(alpha: 0.96),
              elevation: 6,
              shadowColor: pallet.foreground.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: widget.isCompact
                      ? MediaQuery.sizeOf(context).width - 20
                      : 780,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: pallet.border.withValues(alpha: 0.85),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _DockToolButton(
                        icon: Icons.near_me_outlined,
                        tooltip: 'Select',
                        selected: ctrl.activeTool == BoardDockToolId.select,
                        onTap: () => _onToolTap(BoardDockToolId.select),
                      ),
                      _DockToolButton(
                        icon: Icons.pan_tool_outlined,
                        tooltip: 'Pan',
                        selected: ctrl.activeTool == BoardDockToolId.pan,
                        onTap: () => _onToolTap(BoardDockToolId.pan),
                      ),
                      _DockDivider(color: pallet.border),
                      _DockToolButton(
                        icon: Icons.edit_outlined,
                        tooltip: 'Pen (tap again for ink & width)',
                        selected: ctrl.activeTool == BoardDockToolId.pen,
                        accentDot: penDot,
                        onTap: () => _onToolTap(BoardDockToolId.pen),
                        onLongPress: () => _onToolLongPress(BoardDockToolId.pen),
                      ),
                      _DockToolButton(
                        icon: Icons.create_outlined,
                        tooltip: 'Pencil',
                        selected: ctrl.activeTool == BoardDockToolId.pencil,
                        accentDot: pencilDot,
                        onTap: () => _onToolTap(BoardDockToolId.pencil),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.pencil),
                      ),
                      _DockToolButton(
                        icon: Icons.gesture_rounded,
                        tooltip: 'Fountain pen',
                        selected: ctrl.activeTool == BoardDockToolId.fountain,
                        accentDot: fountainDot,
                        onTap: () => _onToolTap(BoardDockToolId.fountain),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.fountain),
                      ),
                      _DockToolButton(
                        icon: Icons.highlight_outlined,
                        tooltip: 'Highlighter',
                        selected:
                            ctrl.activeTool == BoardDockToolId.highlighter,
                        accentDot: hiDot,
                        onTap: () => _onToolTap(BoardDockToolId.highlighter),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.highlighter),
                      ),
                      _DockToolButton(
                        icon: Icons.flare_rounded,
                        tooltip: 'Laser pointer',
                        selected: ctrl.activeTool == BoardDockToolId.laser,
                        onTap: () => _onToolTap(BoardDockToolId.laser),
                      ),
                      _DockToolButton(
                        icon: Icons.cleaning_services_outlined,
                        tooltip: 'Eraser (tap again for Partial / Whole)',
                        selected: ctrl.activeTool == BoardDockToolId.eraser,
                        onTap: () => _onToolTap(BoardDockToolId.eraser),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.eraser),
                      ),
                      _DockDivider(color: pallet.border),
                      _DockToolButton(
                        icon: Icons.horizontal_rule_rounded,
                        tooltip: 'Line',
                        selected: ctrl.activeTool == BoardDockToolId.line,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.line),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.line),
                      ),
                      _DockToolButton(
                        icon: Icons.north_east_rounded,
                        tooltip: 'Arrow',
                        selected: ctrl.activeTool == BoardDockToolId.arrow,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.arrow),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.arrow),
                      ),
                      _DockToolButton(
                        icon: Icons.crop_square_rounded,
                        tooltip: 'Rectangle',
                        selected: ctrl.activeTool == BoardDockToolId.rect,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.rect),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.rect),
                      ),
                      _DockToolButton(
                        icon: Icons.circle_outlined,
                        tooltip: 'Circle / Ellipse',
                        selected: ctrl.activeTool == BoardDockToolId.ellipse,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.ellipse),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.ellipse),
                      ),
                      _DockToolButton(
                        icon: Icons.title_rounded,
                        tooltip: 'Text annotation',
                        selected: ctrl.activeTool == BoardDockToolId.text,
                        onTap: () => _onToolTap(BoardDockToolId.text),
                      ),
                      _DockDivider(color: pallet.border),
                      _DockToolButton(
                        icon: Icons.palette_outlined,
                        tooltip: 'Canvas background preset',
                        selected: _openPanel == _PopupPanel.palette,
                        accentDot: ctrl.effectiveBgColor,
                        onTap: () {
                          setState(() {
                            _openPanel = _openPanel == _PopupPanel.palette
                                ? _PopupPanel.none
                                : _PopupPanel.palette;
                          });
                        },
                      ),
                      if (ctrl.surfaceStyle.isNotebook)
                        _DockToolButton(
                          icon: ctrl.notebookWidthMode ==
                                  NotebookWidthMode.centered
                              ? Icons.fit_screen_outlined
                              : Icons.view_column_outlined,
                          tooltip: ctrl.notebookWidthMode ==
                                  NotebookWidthMode.centered
                              ? 'Switch to full-width paper'
                              : 'Switch to centered paper',
                          selected: false,
                          onTap: ctrl.toggleNotebookWidthMode,
                        ),
                      _DockToolButton(
                        icon: Icons.undo_rounded,
                        tooltip: 'Undo',
                        selected: false,
                        enabled: ctrl.canUndo,
                        onTap: ctrl.canUndo ? ctrl.undo : null,
                      ),
                      _DockToolButton(
                        icon: Icons.redo_rounded,
                        tooltip: 'Redo',
                        selected: false,
                        enabled: ctrl.canRedo,
                        onTap: ctrl.canRedo ? ctrl.redo : null,
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'More canvas options',
                        onSelected: (action) {
                          switch (action) {
                            case 'add':
                              ctrl.addSpaceOrPage();
                            case 'save':
                              ctrl.persistNow();
                            case 'reset':
                              ctrl.resetToolPreferences();
                            case 'clear':
                              ctrl.clearDrawing();
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'add',
                            child: Text(
                              ctrl.surfaceStyle.isNotebook
                                  ? 'Add notebook page'
                                  : 'Expand canvas space',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'save',
                            child: Text(
                              'Save board now',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'reset',
                            child: Text(
                              'Reset tool preferences',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'clear',
                            child: Text(
                              'Clear drawing layer',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: pallet.destructive,
                              ),
                            ),
                          ),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.more_horiz_rounded,
                            size: 20,
                            color: pallet.foreground,
                          ),
                        ),
                      ),
                    ],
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
                  _MiniSegmentChip(
                    label: 'Blank',
                    selected: !isNotebook,
                    onTap: () =>
                        controller.setSurfaceStyle(BoardSurfaceStyle.blank),
                  ),
                  const SizedBox(width: 2),
                  _MiniSegmentChip(
                    label: isNotebook
                        ? 'Notebook (${controller.notebookPages}p)'
                        : 'Notebook',
                    selected: isNotebook,
                    onTap: () =>
                        controller.setSurfaceStyle(BoardSurfaceStyle.notebook),
                  ),
                  _DockDivider(color: pallet.border),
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

class _DockToolButton extends StatelessWidget {
  const _DockToolButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    this.enabled = true,
    this.accentDot,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final bool enabled;
  final Color? accentDot;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final fg = !enabled
        ? pallet.mutedForeground.withValues(alpha: 0.45)
        : selected
        ? pallet.primaryForeground
        : pallet.foreground;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        onLongPress: enabled ? onLongPress : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: selected ? pallet.primary : AppPallet.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 18, color: fg),
              if (accentDot != null)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accentDot,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? pallet.primary : pallet.card,
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniSegmentChip extends StatelessWidget {
  const _MiniSegmentChip({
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
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? pallet.primary : AppPallet.transparent,
          borderRadius: BorderRadius.circular(999),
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

class _DockDivider extends StatelessWidget {
  const _DockDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: color.withValues(alpha: 0.7),
    );
  }
}

class _ContextualPopupCard extends StatelessWidget {
  const _ContextualPopupCard({
    required this.panel,
    required this.toolKey,
    required this.controller,
    required this.onClose,
  });

  final _PopupPanel panel;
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
          _PopupPanel.palette => _buildPalettePopup(theme, pallet),
          _PopupPanel.eraser => _buildEraserPopup(theme, pallet),
          _PopupPanel.stroke => _buildStrokePopup(theme, pallet),
          _PopupPanel.none => const SizedBox.shrink(),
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
