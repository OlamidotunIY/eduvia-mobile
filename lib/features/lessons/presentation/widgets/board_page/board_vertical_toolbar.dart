import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_dock/board_dock_popups.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Left-edge vertical floating drawing toolbar mirroring `eduvia-web`'s
/// `BoardFloatingToolbar` 1:1 with Lucide icons:
/// Select (MousePointer2), Lasso (Lasso), Pan (Hand), Pen (PenTool/Feather/Pencil),
/// Eraser (Eraser), Shapes (Shapes), Text (Type), Undo (Undo2), Redo (Redo2), Clear (Trash2).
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
    (BoardDockToolId.pen, 'Pen', LucideIcons.penTool),
    (BoardDockToolId.fountain, 'Fountain', LucideIcons.feather),
    (BoardDockToolId.pencil, 'Pencil', LucideIcons.pencil),
    (BoardDockToolId.highlighter, 'Highlighter', LucideIcons.highlighter),
  ];

  static const _shapeTools = [
    (BoardDockToolId.line, 'Line', LucideIcons.minus),
    (BoardDockToolId.arrow, 'Arrow', LucideIcons.moveUpRight),
    (BoardDockToolId.rect, 'Rectangle', LucideIcons.square),
    (BoardDockToolId.ellipse, 'Circle', LucideIcons.circle),
    (BoardDockToolId.triangle, 'Triangle', LucideIcons.triangle),
    (BoardDockToolId.rightTriangle, 'Right Triangle', LucideIcons.triangleRight),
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

    // Clamp text scaler and compact button sizes on large-font / small-height phones
    final media = MediaQuery.of(context);
    final isCompactDevice =
        media.size.width < 430 || media.textScaler.scale(14) > 16;
    final btnSize = isCompactDevice ? 32.0 : 36.0;
    final iconSize = isCompactDevice ? 16.5 : 18.5;

    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: 1.05),
      ),
      child: ListenableBuilder(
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
          final mutedFg =
              isDark ? const Color(0xFF9CA3AF) : pallet.mutedForeground;
          final activePenKey =
              penActive ? ctrl.strokeToolKeyFor(activeTool) : 'pen';
          final penCfg = ctrl.settingsFor(activePenKey);
          final inkColor = ctrl.resolveInkColor(
            colorIndex: penCfg.colorIndex,
            customHex: penCfg.customColorHex,
          );

          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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
                    maxHeight: media.size.height * 0.68,
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompactDevice ? 4 : 5,
                      vertical: 5,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 1. Arrow / Pointer Select
                        _RailIconBtn(
                          icon: LucideIcons.mousePointer2,
                          tooltip: 'Select',
                          active: activeTool == BoardDockToolId.select,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: () {
                            ctrl.selectTool(BoardDockToolId.select);
                            setState(() => _popover = _VerticalPopover.none);
                          },
                        ),
                        // 2. Freehand Lasso Select
                        _RailIconBtn(
                          icon: LucideIcons.lasso,
                          tooltip: 'Lasso Select',
                          active: activeTool == BoardDockToolId.lasso,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: () {
                            ctrl.selectTool(BoardDockToolId.lasso);
                            setState(() => _popover = _VerticalPopover.none);
                          },
                        ),
                        // 3. Hand / Pan
                        _RailIconBtn(
                          icon: LucideIcons.hand,
                          tooltip: 'Pan',
                          active: activeTool == BoardDockToolId.pan,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: () {
                            ctrl.selectTool(BoardDockToolId.pan);
                            setState(() => _popover = _VerticalPopover.none);
                          },
                        ),
                        _RailDivider(color: shellBorder),
                        // 4. Pen
                        _RailIconBtn(
                          icon: activeTool == BoardDockToolId.pencil
                              ? LucideIcons.pencil
                              : activeTool == BoardDockToolId.fountain
                                  ? LucideIcons.feather
                                  : activeTool == BoardDockToolId.highlighter
                                      ? LucideIcons.highlighter
                                      : LucideIcons.penTool,
                          tooltip: 'Pen (tap again for options)',
                          active: penActive,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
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
                        // 5. Eraser
                        _RailIconBtn(
                          icon: LucideIcons.eraser,
                          tooltip: 'Eraser (tap again for options)',
                          active: activeTool == BoardDockToolId.eraser,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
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
                        // 6. Shapes
                        _RailIconBtn(
                          icon: LucideIcons.shapes,
                          tooltip: 'Shapes',
                          active: shapeActive,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: () => _togglePopover(_VerticalPopover.shapes),
                        ),
                        // 7. Text
                        _RailIconBtn(
                          icon: LucideIcons.type,
                          tooltip: 'Text',
                          active: activeTool == BoardDockToolId.text,
                          fg: fg,
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: () {
                            ctrl.selectTool(BoardDockToolId.text);
                            setState(() => _popover = _VerticalPopover.none);
                          },
                        ),
                        _RailDivider(color: shellBorder),
                        // 8. Undo
                        _RailIconBtn(
                          icon: LucideIcons.undo2,
                          tooltip: 'Undo',
                          active: false,
                          fg: ctrl.canUndo ? fg : mutedFg.withValues(alpha: 0.4),
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: ctrl.canUndo ? ctrl.undo : null,
                        ),
                        // 9. Redo
                        _RailIconBtn(
                          icon: LucideIcons.redo2,
                          tooltip: 'Redo',
                          active: false,
                          fg: ctrl.canRedo ? fg : mutedFg.withValues(alpha: 0.4),
                          primary: pallet.primary,
                          size: btnSize,
                          iconSize: iconSize,
                          onTap: ctrl.canRedo ? ctrl.redo : null,
                        ),
                        // 10. Clear
                        _RailIconBtn(
                          icon: LucideIcons.trash2,
                          tooltip: 'Clear canvas',
                          active: false,
                          fg: pallet.destructive,
                          primary: pallet.destructive,
                          size: btnSize,
                          iconSize: iconSize,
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
                                    avatar: Icon(icon, size: 14),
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
                              onClose: () => setState(
                                () => _popover = _VerticalPopover.none,
                              ),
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
                                avatar: Icon(icon, size: 14),
                                label: Text(
                                  label,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                selected: activeTool == tool,
                                onSelected: (_) {
                                  ctrl.selectTool(tool);
                                  setState(
                                    () => _popover = _VerticalPopover.none,
                                  );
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
      ),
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
    required this.size,
    required this.iconSize,
    this.colorDot,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final Color fg;
  final Color primary;
  final double size;
  final double iconSize;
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
          width: size,
          height: size,
          margin: const EdgeInsets.symmetric(vertical: 1.5),
          decoration: BoxDecoration(
            color: active ? primary.withValues(alpha: 0.16) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: iconSize, color: active ? primary : fg),
              if (colorDot != null)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    width: 6.5,
                    height: 6.5,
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
      width: 20,
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 3.5),
      color: color,
    );
  }
}
