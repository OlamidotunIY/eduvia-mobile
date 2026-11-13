import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Visual surface preset for [BoardCanvasSurface].
enum BoardSurfaceStyle { whiteboard, blackboard, notebook }

/// Active drawing instrument on [BoardCanvasSurface].
enum BoardDrawingTool { pen, highlighter, eraser }

/// Immutable ink stroke stored with normalized [0..1] canvas coordinates so
/// sketches scale cleanly across device widths without overflow or clipping.
class BoardCanvasStroke {
  const BoardCanvasStroke({
    required this.points,
    required this.colorIndex,
    required this.strokeWidth,
    this.isHighlighter = false,
  });

  final List<Offset> points;
  final int colorIndex;
  final double strokeWidth;
  final bool isHighlighter;

  BoardCanvasStroke copyWithPoint(Offset normalizedPoint) => BoardCanvasStroke(
    points: [...points, normalizedPoint],
    colorIndex: colorIndex,
    strokeWidth: strokeWidth,
    isHighlighter: isHighlighter,
  );
}

/// Interactive whiteboard, blackboard, and ruled-notebook drawing studio.
///
/// Isolates stroke repaints inside a [RepaintBoundary] and bounds pointer hit
/// targets cleanly so gestures never conflict with ancestor scrollables or
/// semantics updates.
class BoardCanvasSurface extends StatefulWidget {
  const BoardCanvasSurface({
    super.key,
    required this.isReadOnly,
    required this.surfaceStyle,
    required this.onSurfaceStyleChanged,
    this.initialNote = '',
    this.onAddBoardNote,
    this.onOpenClasswork,
  });

  final bool isReadOnly;
  final BoardSurfaceStyle surfaceStyle;
  final ValueChanged<BoardSurfaceStyle> onSurfaceStyleChanged;
  final String initialNote;
  final ValueChanged<String>? onAddBoardNote;
  final VoidCallback? onOpenClasswork;

  @override
  State<BoardCanvasSurface> createState() => _BoardCanvasSurfaceState();
}

class _BoardCanvasSurfaceState extends State<BoardCanvasSurface> {
  final List<BoardCanvasStroke> _strokes = [];
  BoardCanvasStroke? _activeStroke;
  BoardDrawingTool _tool = BoardDrawingTool.pen;
  int _selectedColorIndex = 0;
  double _strokeWeight = 3.0;

  List<Color> _inkPalette(AppPallet pallet) {
    final isDarkSurface = widget.surfaceStyle == BoardSurfaceStyle.blackboard;
    final defaultInk = isDarkSurface
        ? AppPallet.dark.foreground
        : AppPallet.light.foreground;
    return [
      defaultInk,
      AppPallet.light.primary,
      pallet.ring,
      pallet.destructive,
    ];
  }

  Color _surfaceBackground(AppPallet pallet) => switch (widget.surfaceStyle) {
    BoardSurfaceStyle.whiteboard => AppPallet.light.card,
    BoardSurfaceStyle.blackboard => AppPallet.dark.card,
    BoardSurfaceStyle.notebook => AppPallet.light.background,
  };

  Color _surfaceForeground(AppPallet pallet) => switch (widget.surfaceStyle) {
    BoardSurfaceStyle.blackboard => AppPallet.dark.foreground,
    BoardSurfaceStyle.whiteboard ||
    BoardSurfaceStyle.notebook => AppPallet.light.foreground,
  };

  Offset _normalize(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return Offset.zero;
    return Offset(
      (localPosition.dx / size.width).clamp(0.0, 1.0),
      (localPosition.dy / size.height).clamp(0.0, 1.0),
    );
  }

  void _eraseNear(Offset normalized) {
    const threshold = 0.045;
    setState(() {
      _strokes.removeWhere((stroke) {
        return stroke.points.any((pt) => (pt - normalized).distance <= threshold);
      });
    });
  }

  void _handlePanStart(DragStartDetails details, Size size) {
    if (widget.isReadOnly) return;
    final norm = _normalize(details.localPosition, size);
    if (_tool == BoardDrawingTool.eraser) {
      _eraseNear(norm);
      return;
    }
    setState(() {
      _activeStroke = BoardCanvasStroke(
        points: [norm],
        colorIndex: _selectedColorIndex,
        strokeWidth: _tool == BoardDrawingTool.highlighter
            ? _strokeWeight * 3.4
            : _strokeWeight,
        isHighlighter: _tool == BoardDrawingTool.highlighter,
      );
    });
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (widget.isReadOnly) return;
    final norm = _normalize(details.localPosition, size);
    if (_tool == BoardDrawingTool.eraser) {
      _eraseNear(norm);
      return;
    }
    if (_activeStroke == null) return;
    setState(() {
      _activeStroke = _activeStroke!.copyWithPoint(norm);
    });
  }

  void _handlePanEnd() {
    if (_activeStroke == null) return;
    final finished = _activeStroke!;
    setState(() {
      _strokes.add(finished);
      _activeStroke = null;
    });
  }

  Future<void> _promptBoardNote() async {
    if (widget.onAddBoardNote == null || widget.isReadOnly) return;
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _PinBoardNoteSheet(),
    );
    if (note != null && mounted) {
      widget.onAddBoardNote!(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final inkColors = _inkPalette(pallet);
    final surfaceBg = _surfaceBackground(pallet);
    final surfaceFg = _surfaceForeground(pallet);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Surface style & status strip
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _SurfaceChip(
                  label: 'Whiteboard',
                  icon: Icons.crop_landscape_rounded,
                  selected: widget.surfaceStyle == BoardSurfaceStyle.whiteboard,
                  onTap: () => widget.onSurfaceStyleChanged(
                    BoardSurfaceStyle.whiteboard,
                  ),
                ),
                _SurfaceChip(
                  label: 'Blackboard',
                  icon: Icons.cast_for_education_outlined,
                  selected: widget.surfaceStyle == BoardSurfaceStyle.blackboard,
                  onTap: () => widget.onSurfaceStyleChanged(
                    BoardSurfaceStyle.blackboard,
                  ),
                ),
                _SurfaceChip(
                  label: 'Notebook',
                  icon: Icons.menu_book_outlined,
                  selected: widget.surfaceStyle == BoardSurfaceStyle.notebook,
                  onTap: () =>
                      widget.onSurfaceStyleChanged(BoardSurfaceStyle.notebook),
                ),
              ],
            ),
            if (widget.isReadOnly)
              const EduviaBadge(
                label: 'Locked · View only',
                variant: EduviaBadgeVariant.destructive,
                icon: Icons.lock_outline,
              ),
          ],
        ),
        const SizedBox(height: 10),
        // Interactive Canvas Frame
        DecoratedBox(
          decoration: BoxDecoration(
            color: surfaceBg,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: widget.surfaceStyle == BoardSurfaceStyle.blackboard
                  ? AppPallet.dark.border
                  : pallet.border,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: pallet.foreground.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: SizedBox(
              height: 310,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final canvasSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  return Stack(
                    children: [
                      RawGestureDetector(
                        behavior: HitTestBehavior.opaque,
                        gestures: widget.isReadOnly
                            ? const <Type, GestureRecognizerFactory>{}
                            : <Type, GestureRecognizerFactory>{
                                _EagerPanGestureRecognizer:
                                    GestureRecognizerFactoryWithHandlers<
                                      _EagerPanGestureRecognizer
                                    >(_EagerPanGestureRecognizer.new, (
                                      instance,
                                    ) {
                                      instance.onStart = (d) {
                                        _handlePanStart(d, canvasSize);
                                      };
                                      instance.onUpdate = (d) {
                                        _handlePanUpdate(d, canvasSize);
                                      };
                                      instance.onEnd = (_) {
                                        _handlePanEnd();
                                      };
                                      instance.onCancel = _handlePanEnd;
                                    }),
                              },
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: canvasSize,
                            painter: _BoardCanvasPainter(
                              surfaceStyle: widget.surfaceStyle,
                              strokes: [
                                ..._strokes,
                                ?_activeStroke,
                              ],
                              inkColors: inkColors,
                              backgroundColor: surfaceBg,
                              gridColor:
                                  widget.surfaceStyle ==
                                      BoardSurfaceStyle.blackboard
                                  ? AppPallet.dark.mutedForeground.withValues(
                                      alpha: 0.16,
                                    )
                                  : AppPallet.light.border.withValues(
                                      alpha: 0.75,
                                    ),
                              marginRuleColor: pallet.destructive.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_strokes.isEmpty && _activeStroke == null)
                        IgnorePointer(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.surfaceStyle ==
                                            BoardSurfaceStyle.notebook
                                        ? Icons.edit_note_rounded
                                        : Icons.gesture_rounded,
                                    size: 32,
                                    color: surfaceFg.withValues(alpha: 0.3),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    widget.isReadOnly
                                        ? 'Board is locked'
                                        : 'Draw freely with pen or highlighter',
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: surfaceFg.withValues(alpha: 0.5),
                                      fontWeight: FontWeight.w500,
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
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Floating-style docked tool bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: pallet.card,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: pallet.border),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Tool buttons
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _ToolButton(
                    icon: Icons.edit_rounded,
                    label: 'Pen',
                    selected: _tool == BoardDrawingTool.pen,
                    disabled: widget.isReadOnly,
                    onTap: () => setState(() => _tool = BoardDrawingTool.pen),
                  ),
                  _ToolButton(
                    icon: Icons.brush_rounded,
                    label: 'Highlight',
                    selected: _tool == BoardDrawingTool.highlighter,
                    disabled: widget.isReadOnly,
                    onTap: () => setState(
                      () => _tool = BoardDrawingTool.highlighter,
                    ),
                  ),
                  _ToolButton(
                    icon: Icons.auto_fix_normal_rounded,
                    label: 'Eraser',
                    selected: _tool == BoardDrawingTool.eraser,
                    disabled: widget.isReadOnly,
                    onTap: () =>
                        setState(() => _tool = BoardDrawingTool.eraser),
                  ),
                ],
              ),
              // Ink swatches + stroke weights + Undo/Clear
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (var i = 0; i < inkColors.length; i++)
                    Semantics(
                      button: true,
                      selected: _selectedColorIndex == i,
                      label: 'Ink color ${i + 1}',
                      child: InkWell(
                        onTap: widget.isReadOnly
                            ? null
                            : () => setState(() {
                                _selectedColorIndex = i;
                                if (_tool == BoardDrawingTool.eraser) {
                                  _tool = BoardDrawingTool.pen;
                                }
                              }),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: inkColors[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColorIndex == i
                                  ? pallet.primary
                                  : pallet.border,
                              width: _selectedColorIndex == i ? 2.5 : 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 2),
                  _StrokeWeightChip(
                    size: 4,
                    selected: _strokeWeight == 3.0,
                    onTap: widget.isReadOnly
                        ? null
                        : () => setState(() => _strokeWeight = 3.0),
                  ),
                  _StrokeWeightChip(
                    size: 7,
                    selected: _strokeWeight == 5.5,
                    onTap: widget.isReadOnly
                        ? null
                        : () => setState(() => _strokeWeight = 5.5),
                  ),
                  IconButton(
                    tooltip: 'Undo stroke',
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.isReadOnly || _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.removeLast()),
                    icon: const Icon(Icons.undo_rounded, size: 19),
                  ),
                  IconButton(
                    tooltip: 'Clear canvas',
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.isReadOnly || _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.clear()),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 19),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!widget.isReadOnly &&
            (widget.onAddBoardNote != null || widget.onOpenClasswork != null)) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.onAddBoardNote != null)
                ActionChip(
                  avatar: Icon(
                    Icons.note_add_outlined,
                    size: 16,
                    color: pallet.primary,
                  ),
                  label: const Text('Pin notebook entry'),
                  onPressed: _promptBoardNote,
                ),
              if (widget.onOpenClasswork != null)
                ActionChip(
                  avatar: Icon(
                    Icons.assignment_add,
                    size: 16,
                    color: pallet.primary,
                  ),
                  label: const Text('Classwork & Questions'),
                  onPressed: widget.onOpenClasswork,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SurfaceChip extends StatelessWidget {
  const _SurfaceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? pallet.primary.withValues(alpha: 0.12)
                : pallet.card,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? pallet.primary : pallet.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? pallet.primary : pallet.mutedForeground,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? pallet.primary : pallet.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? pallet.primary.withValues(alpha: 0.14)
                : AppPallet.transparent,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(
            icon,
            size: 18,
            color: disabled
                ? pallet.mutedForeground.withValues(alpha: 0.45)
                : (selected ? pallet.primary : pallet.foreground),
          ),
        ),
      ),
    );
  }
}

class _StrokeWeightChip extends StatelessWidget {
  const _StrokeWeightChip({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final double size;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? pallet.primary.withValues(alpha: 0.14) : null,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? pallet.primary : pallet.border,
          ),
        ),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: pallet.foreground,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _BoardCanvasPainter extends CustomPainter {
  const _BoardCanvasPainter({
    required this.surfaceStyle,
    required this.strokes,
    required this.inkColors,
    required this.backgroundColor,
    required this.gridColor,
    required this.marginRuleColor,
  });

  final BoardSurfaceStyle surfaceStyle;
  final List<BoardCanvasStroke> strokes;
  final List<Color> inkColors;
  final Color backgroundColor;
  final Color gridColor;
  final Color marginRuleColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    switch (surfaceStyle) {
      case BoardSurfaceStyle.whiteboard:
      case BoardSurfaceStyle.blackboard:
        const step = 28.0;
        for (var x = step; x < size.width; x += step) {
          for (var y = step; y < size.height; y += step) {
            canvas.drawCircle(Offset(x, y), 1.1, gridPaint);
          }
        }
      case BoardSurfaceStyle.notebook:
        const lineSpacing = 28.0;
        for (var y = lineSpacing; y < size.height; y += lineSpacing) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
        }
        final marginPaint = Paint()
          ..color = marginRuleColor
          ..strokeWidth = 1.4;
        canvas.drawLine(
          const Offset(36, 0),
          Offset(36, size.height),
          marginPaint,
        );
    }

    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final baseColor = inkColors[stroke.colorIndex.clamp(0, inkColors.length - 1)];
      final paint = Paint()
        ..color = stroke.isHighlighter
            ? baseColor.withValues(alpha: 0.34)
            : baseColor
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        final pt = Offset(
          stroke.points.first.dx * size.width,
          stroke.points.first.dy * size.height,
        );
        canvas.drawCircle(
          pt,
          stroke.strokeWidth / 2,
          Paint()
            ..color = paint.color
            ..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = Path();
      final first = Offset(
        stroke.points.first.dx * size.width,
        stroke.points.first.dy * size.height,
      );
      path.moveTo(first.dx, first.dy);

      for (var i = 1; i < stroke.points.length; i++) {
        final prev = Offset(
          stroke.points[i - 1].dx * size.width,
          stroke.points[i - 1].dy * size.height,
        );
        final curr = Offset(
          stroke.points[i].dx * size.width,
          stroke.points[i].dy * size.height,
        );
        final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
        path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
      }

      final last = Offset(
        stroke.points.last.dx * size.width,
        stroke.points.last.dy * size.height,
      );
      path.lineTo(last.dx, last.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardCanvasPainter oldDelegate) {
    return oldDelegate.surfaceStyle != surfaceStyle ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.strokes != strokes;
  }
}

class _EagerPanGestureRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _PinBoardNoteSheet extends StatefulWidget {
  const _PinBoardNoteSheet();

  @override
  State<_PinBoardNoteSheet> createState() => _PinBoardNoteSheetState();
}

class _PinBoardNoteSheetState extends State<_PinBoardNoteSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pin notebook entry', style: textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Add worked steps, formulas, or key takeaways below the board canvas.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Write a board note or example...',
            ),
          ),
          const SizedBox(height: 16),
          EduviaButton(
            label: 'Pin to board',
            onPressed: () {
              final text = _controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.of(context).pop(text);
              }
            },
          ),
        ],
      ),
    );
  }
}
