import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_dock/board_dock_buttons.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_dock/board_dock_popups.dart';
import 'package:flutter/material.dart';

export 'package:eduvia_mobile/features/lessons/presentation/widgets/board_dock/board_bottom_left_hud.dart';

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
  BoardDockPopupPanel _openPanel = BoardDockPopupPanel.none;
  String _popupToolKey = 'pen';

  void _onToolTap(BoardDockToolId tool) {
    final ctrl = widget.controller;
    final alreadyActive = ctrl.activeTool == tool;
    ctrl.selectTool(tool);

    if (tool == BoardDockToolId.eraser) {
      setState(() {
        _openPanel = alreadyActive && _openPanel == BoardDockPopupPanel.eraser
            ? BoardDockPopupPanel.none
            : (alreadyActive
                ? BoardDockPopupPanel.eraser
                : BoardDockPopupPanel.none);
      });
      return;
    }

    if (_isStrokeConfigurable(tool)) {
      final key = ctrl.strokeToolKeyFor(tool);
      if (alreadyActive) {
        setState(() {
          if (_openPanel == BoardDockPopupPanel.stroke &&
              _popupToolKey == key) {
            _openPanel = BoardDockPopupPanel.none;
          } else {
            _popupToolKey = key;
            _openPanel = BoardDockPopupPanel.stroke;
          }
        });
      } else if (_openPanel != BoardDockPopupPanel.none) {
        setState(() => _openPanel = BoardDockPopupPanel.none);
      }
      return;
    }

    if (_openPanel != BoardDockPopupPanel.none) {
      setState(() => _openPanel = BoardDockPopupPanel.none);
    }
  }

  void _onToolLongPress(BoardDockToolId tool) {
    final ctrl = widget.controller;
    ctrl.selectTool(tool);
    if (tool == BoardDockToolId.eraser) {
      setState(() => _openPanel = BoardDockPopupPanel.eraser);
    } else if (_isStrokeConfigurable(tool)) {
      setState(() {
        _popupToolKey = ctrl.strokeToolKeyFor(tool);
        _openPanel = BoardDockPopupPanel.stroke;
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
      BoardDockToolId.ellipse ||
      BoardDockToolId.triangle ||
      BoardDockToolId.rightTriangle => true,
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
            if (_openPanel != BoardDockPopupPanel.none)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BoardDockContextualPopupCard(
                  panel: _openPanel,
                  toolKey: _popupToolKey,
                  controller: ctrl,
                  onClose: () =>
                      setState(() => _openPanel = BoardDockPopupPanel.none),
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
                      BoardDockToolButton(
                        icon: Icons.near_me_outlined,
                        tooltip: 'Select',
                        selected: ctrl.activeTool == BoardDockToolId.select,
                        onTap: () => _onToolTap(BoardDockToolId.select),
                      ),
                      BoardDockToolButton(
                        icon: Icons.pan_tool_outlined,
                        tooltip: 'Pan',
                        selected: ctrl.activeTool == BoardDockToolId.pan,
                        onTap: () => _onToolTap(BoardDockToolId.pan),
                      ),
                      BoardDockDivider(color: pallet.border),
                      BoardDockToolButton(
                        icon: Icons.edit_outlined,
                        tooltip: 'Pen (tap again for ink & width)',
                        selected: ctrl.activeTool == BoardDockToolId.pen,
                        accentDot: penDot,
                        onTap: () => _onToolTap(BoardDockToolId.pen),
                        onLongPress: () => _onToolLongPress(BoardDockToolId.pen),
                      ),
                      BoardDockToolButton(
                        icon: Icons.create_outlined,
                        tooltip: 'Pencil',
                        selected: ctrl.activeTool == BoardDockToolId.pencil,
                        accentDot: pencilDot,
                        onTap: () => _onToolTap(BoardDockToolId.pencil),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.pencil),
                      ),
                      BoardDockToolButton(
                        icon: Icons.gesture_rounded,
                        tooltip: 'Fountain pen',
                        selected: ctrl.activeTool == BoardDockToolId.fountain,
                        accentDot: fountainDot,
                        onTap: () => _onToolTap(BoardDockToolId.fountain),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.fountain),
                      ),
                      BoardDockToolButton(
                        icon: Icons.highlight_outlined,
                        tooltip: 'Highlighter',
                        selected:
                            ctrl.activeTool == BoardDockToolId.highlighter,
                        accentDot: hiDot,
                        onTap: () => _onToolTap(BoardDockToolId.highlighter),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.highlighter),
                      ),
                      BoardDockToolButton(
                        icon: Icons.flare_rounded,
                        tooltip: 'Laser pointer',
                        selected: ctrl.activeTool == BoardDockToolId.laser,
                        onTap: () => _onToolTap(BoardDockToolId.laser),
                      ),
                      BoardDockToolButton(
                        icon: Icons.cleaning_services_outlined,
                        tooltip: 'Eraser (tap again for Partial / Whole)',
                        selected: ctrl.activeTool == BoardDockToolId.eraser,
                        onTap: () => _onToolTap(BoardDockToolId.eraser),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.eraser),
                      ),
                      BoardDockDivider(color: pallet.border),
                      BoardDockToolButton(
                        icon: Icons.horizontal_rule_rounded,
                        tooltip: 'Line',
                        selected: ctrl.activeTool == BoardDockToolId.line,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.line),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.line),
                      ),
                      BoardDockToolButton(
                        icon: Icons.north_east_rounded,
                        tooltip: 'Arrow',
                        selected: ctrl.activeTool == BoardDockToolId.arrow,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.arrow),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.arrow),
                      ),
                      BoardDockToolButton(
                        icon: Icons.crop_square_rounded,
                        tooltip: 'Rectangle',
                        selected: ctrl.activeTool == BoardDockToolId.rect,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.rect),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.rect),
                      ),
                      BoardDockToolButton(
                        icon: Icons.circle_outlined,
                        tooltip: 'Circle / Ellipse',
                        selected: ctrl.activeTool == BoardDockToolId.ellipse,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.ellipse),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.ellipse),
                      ),
                      BoardDockToolButton(
                        icon: Icons.change_history_rounded,
                        tooltip: 'Triangle',
                        selected: ctrl.activeTool == BoardDockToolId.triangle,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.triangle),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.triangle),
                      ),
                      BoardDockToolButton(
                        icon: Icons.signal_cellular_null_rounded,
                        tooltip: 'Right-angled triangle (Trig)',
                        selected:
                            ctrl.activeTool == BoardDockToolId.rightTriangle,
                        accentDot: shapeDot,
                        onTap: () => _onToolTap(BoardDockToolId.rightTriangle),
                        onLongPress: () =>
                            _onToolLongPress(BoardDockToolId.rightTriangle),
                      ),
                      BoardDockToolButton(
                        icon: Icons.title_rounded,
                        tooltip: 'Text annotation',
                        selected: ctrl.activeTool == BoardDockToolId.text,
                        onTap: () => _onToolTap(BoardDockToolId.text),
                      ),
                      BoardDockDivider(color: pallet.border),
                      BoardDockToolButton(
                        icon: Icons.palette_outlined,
                        tooltip: 'Canvas background preset',
                        selected: _openPanel == BoardDockPopupPanel.palette,
                        accentDot: ctrl.effectiveBgColor,
                        onTap: () {
                          setState(() {
                            _openPanel =
                                _openPanel == BoardDockPopupPanel.palette
                                    ? BoardDockPopupPanel.none
                                    : BoardDockPopupPanel.palette;
                          });
                        },
                      ),
                      if (ctrl.surfaceStyle.isNotebook)
                        BoardDockToolButton(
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
                      BoardDockToolButton(
                        icon: Icons.undo_rounded,
                        tooltip: 'Undo',
                        selected: false,
                        enabled: ctrl.canUndo,
                        onTap: ctrl.canUndo ? ctrl.undo : null,
                      ),
                      BoardDockToolButton(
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
