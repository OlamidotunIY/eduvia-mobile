import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_dock/board_dock_popups.dart';
import 'package:flutter/material.dart';

/// Left-edge vertical floating drawing toolbar mirroring `eduvia-web`'s
/// `BoardFloatingToolbar` (`board-floating-toolbar.tsx`):
/// Select, Hand/Pan, Unified Pen (Normal / Fountain / Pencil / Highlighter),
/// Eraser, Unified Shapes, Text, divider, Undo, Redo, Clear.
class BoardVerticalToolbar extends StatefulWidget {
  const BoardVerticalToolbar({
    super.key,
    required this.controller,
    required this.isReadOnly,
  });

  final BoardCanvasController controller;
  final bool isReadOnly;

  @override
  State<BoardVerticalToolbar> createState() => _BoardVerticalToolbarState();
}

enum _VerticalPopover { none, pen, eraser, shapes }

class _BoardVerticalToolbarState extends State<BoardVerticalToolbar> {
  _VerticalPopover _popover = _VerticalPopover.none;

  static const _penTools = [
    (BoardDockToolId.pen, 'Pen', Icons.edit_outlined),
    (BoardDockToolId.fountain, 'Fountain', Icons.draw_outlined),
    (BoardDockToolId.pencil, 'Pencil', Icons.create_outlined),
    (BoardDockToolId.highlighter, 'Highlighter', Icons.border_color_outlined),
  ];

  static const _shapeTools = [
    (BoardDockToolId.line, 'Line', Icons.horizontal_rule_rounded),
    (BoardDockToolId.arrow, 'Arrow', Icons.north_east_rounded),
    (BoardDockToolId.rect, 'Rectangle', Icons.crop_square_rounded),
    (BoardDockToolId.ellipse, 'Circle', Icons.circle_outlined),
    (BoardDockToolId.triangle, 'Triangle', Icons.change_history_rounded),
    (BoardDockToolId.rightTriangle, 'Right Triangle', Icons.signal_cellular_null_rounded),
  ];

  bool _isPenActive(BoardDockToolId t) =>
      t == BoardDockToolId.pen ||
      t == BoardDockToolId.fountain ||
      t == BoardDockToolId.pencil ||
      t == BoardDockToolId.highlighter;

  bool _isShapeActive(BoardDockToolId t) =>
      t == BoardDockToolId.line ||
      t == BoardDockToolId.arrow ||
      t == BoardDockToolId.rect ||
      t == BoardDockToolId.ellipse ||
      t == BoardDockToolId.triangle ||
      t == BoardDockToolId.rightTriangle;

  void _togglePopover(_VerticalPopover target) {
    setState(() {
      _popover = _popover == target ? _VerticalPopover.none : target;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isReadOnly) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final isDark = ctrl.isDarkSurface;
        final pallet = context.pallet;
        final activeTool = ctrl.activeTool;
        final penActive = _isPenActive(activeTool);
        final shapeActive = _isShapeActive(activeTool);

        final shellBg = isDark
            ? const Color(0xFF141820).withValues(alpha: 0.94)
            : pallet.card.withValues(alpha: 0.96);
        final shellBorder = isDark
            ? Colors.white.withValues(alpha: 0.14)
            : pallet.border;
        final fg = isDark ? const Color(0xFFF3F4F6) : pallet.foreground;
        final mutedFg = isDark ? const Color(0xFF9CA3AF) : pallet.mutedForeground;
        final activePenKey = penActive ? ctrl.strokeToolKeyFor(activeTool) : 'pen';
        final penCfg = ctrl.settingsFor(activePenKey);
        final inkColor = ctrl.resolveInkColor(
          colorIndex: penCfg.colorIndex,
          customHex: penCfg.customColorHex,
        );

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Main Vertical Pill Rail (exact match to Web's left-edge vertical dock)
            Material(
              color: shellBg,
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: shellBorder),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.72,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RailIconBtn(
                        icon: Icons.near_me_outlined,
                        tooltip: 'Select',
                        active: activeTool == BoardDockToolId.select,
                        fg: fg,
                        primary: pallet.primary,
                        onTap: () {
                          ctrl.selectTool(BoardDockToolId.select);
                          setState(() => _popover = _VerticalPopover.none);
                        },
                      ),
                      _RailIconBtn(
                        icon: Icons.pan_tool_outlined,
                        tooltip: 'Pan',
                        active: activeTool == BoardDockToolId.pan,
                        fg: fg,
                        primary: pallet.primary,
                        onTap: () {
                          ctrl.selectTool(BoardDockToolId.pan);
                          setState(() => _popover = _VerticalPopover.none);
                        },
                      ),
                      _RailDivider(color: shellBorder),
                      // Unified Pen button with active ink color dot
                      _RailIconBtn(
                        icon: activeTool == BoardDockToolId.pencil
                            ? Icons.create_outlined
                            : activeTool == BoardDockToolId.fountain
                            ? Icons.draw_outlined
                            : activeTool == BoardDockToolId.highlighter
                            ? Icons.border_color_outlined
                            : Icons.edit_outlined,
                        tooltip: 'Pen (tap again for options)',
                        active: penActive,
                        fg: fg,
                        primary: pallet.primary,
                        colorDot: inkColor,
                        onTap: () {
                          if (!penActive) {
                            ctrl.selectTool(BoardDockToolId.pen);
                            setState(() => _popover = _VerticalPopover.none);
                          } else {
                            _togglePopover(_VerticalPopover.pen);
                          }
                        },
                        onLongPress: () {
                          if (!penActive) ctrl.selectTool(BoardDockToolId.pen);
                          _togglePopover(_VerticalPopover.pen);
                        },
                      ),
                      // Eraser button
                      _RailIconBtn(
                        icon: Icons.auto_fix_normal_outlined,
                        tooltip: 'Eraser (tap again for options)',
                        active: activeTool == BoardDockToolId.eraser,
                        fg: fg,
                        primary: pallet.primary,
                        onTap: () {
                          if (activeTool != BoardDockToolId.eraser) {
                            ctrl.selectTool(BoardDockToolId.eraser);
                            setState(() => _popover = _VerticalPopover.none);
                          } else {
                            _togglePopover(_VerticalPopover.eraser);
                          }
                        },
                        onLongPress: () {
                          ctrl.selectTool(BoardDockToolId.eraser);
                          _togglePopover(_VerticalPopover.eraser);
                        },
                      ),
                      // Unified Shapes button
                      _RailIconBtn(
                        icon: Icons.category_outlined,
                        tooltip: 'Shapes',
                        active: shapeActive,
                        fg: fg,
                        primary: pallet.primary,
                        onTap: () => _togglePopover(_VerticalPopover.shapes),
                      ),
                      // Text button
                      _RailIconBtn(
                        icon: Icons.text_fields_rounded,
                        tooltip: 'Text',
                        active: activeTool == BoardDockToolId.text,
                        fg: fg,
                        primary: pallet.primary,
                        onTap: () {
                          ctrl.selectTool(BoardDockToolId.text);
                          setState(() => _popover = _VerticalPopover.none);
                        },
                      ),
                      _RailDivider(color: shellBorder),
                      // Undo / Redo / Clear
                      _RailIconBtn(
                        icon: Icons.undo_rounded,
                        tooltip: 'Undo',
                        active: false,
                        fg: ctrl.canUndo ? fg : mutedFg.withValues(alpha: 0.4),
                        primary: pallet.primary,
                        onTap: ctrl.canUndo ? ctrl.undo : null,
                      ),
                      _RailIconBtn(
                        icon: Icons.redo_rounded,
                        tooltip: 'Redo',
                        active: false,
                        fg: ctrl.canRedo ? fg : mutedFg.withValues(alpha: 0.4),
                        primary: pallet.primary,
                        onTap: ctrl.canRedo ? ctrl.redo : null,
                      ),
                      _RailIconBtn(
                        icon: Icons.delete_outline_rounded,
                        tooltip: 'Clear canvas',
                        active: false,
                        fg: pallet.destructive,
                        primary: pallet.destructive,
                        onTap: () {
                          setState(() => _popover = _VerticalPopover.none);
                          ctrl.clearDrawing();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Contextual side popover (opens to the right of the vertical rail, matching Web)
            if (_popover != _VerticalPopover.none) ...[
              const SizedBox(width: 8),
              Material(
                color: shellBg,
                elevation: 10,
                shadowColor: Colors.black.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: shellBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: switch (_popover) {
                    _VerticalPopover.pen => SizedBox(
                      width: 248,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final (tool, label, icon) in _penTools)
                                ChoiceChip(
                                  avatar: Icon(icon, size: 15),
                                  label: Text(
                                    label,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  selected: activeTool == tool,
                                  onSelected: (_) => ctrl.selectTool(tool),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          BoardDockContextualPopupCard(
                            panel: BoardDockPopupPanel.stroke,
                            toolKey: activePenKey,
                            controller: ctrl,
                            onClose: () =>
                                setState(() => _popover = _VerticalPopover.none),
                          ),
                        ],
                      ),
                    ),
                    _VerticalPopover.eraser => BoardDockContextualPopupCard(
                      panel: BoardDockPopupPanel.eraser,
                      toolKey: 'eraser',
                      controller: ctrl,
                      onClose: () =>
                          setState(() => _popover = _VerticalPopover.none),
                    ),
                    _VerticalPopover.shapes => SizedBox(
                      width: 210,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final (tool, label, icon) in _shapeTools)
                            ChoiceChip(
                              avatar: Icon(icon, size: 15),
                              label: Text(
                                label,
                                style: const TextStyle(fontSize: 11),
                              ),
                              selected: activeTool == tool,
                              onSelected: (_) {
                                ctrl.selectTool(tool);
                                setState(() => _popover = _VerticalPopover.none);
                              },
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ),
                    _VerticalPopover.none => const SizedBox.shrink(),
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _RailIconBtn extends StatelessWidget {
  const _RailIconBtn({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.fg,
    required this.primary,
    this.colorDot,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final Color fg;
  final Color primary;
  final Color? colorDot;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.symmetric(vertical: 1.5),
          decoration: BoxDecoration(
            color: active ? primary.withValues(alpha: 0.16) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 19, color: active ? primary : fg),
              if (colorDot != null)
                Positioned(
                  right: 5,
                  bottom: 5,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: colorDot,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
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

class _RailDivider extends StatelessWidget {
  const _RailDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: color,
    );
  }
}
