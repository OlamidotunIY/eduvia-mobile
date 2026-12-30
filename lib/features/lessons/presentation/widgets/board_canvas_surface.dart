import 'dart:async';
import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_canvas_controller.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_media_objects_layer.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_stroke_painter.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

export 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_canvas_controller.dart';

/// Interactive classroom drawing canvas supporting Blank 2D space, Multi-Page
/// Notebook sheets, zoom/pan, all web tools, eraser modes, inline text,
/// and spatial card overlays.
class BoardCanvasSurface extends StatefulWidget {
  const BoardCanvasSurface({
    super.key,
    required this.controller,
    required this.isReadOnly,
    required this.scrollController,
    this.objectsOverlay,
    this.emptyHint,
  });

  final BoardCanvasController controller;
  final bool isReadOnly;
  final ScrollController scrollController;
  final Widget? objectsOverlay;
  final Widget? emptyHint;

  @override
  State<BoardCanvasSurface> createState() => _BoardCanvasSurfaceState();
}

class _BoardCanvasSurfaceState extends State<BoardCanvasSurface> {
  BoardCanvasStroke? _activeStroke;
  Offset? _eraserCursorRef;
  Offset? _lastPanGlobal;
  Offset? _lastSelectDragRef;
  bool _selectDragPushedHistory = false;
  final List<BoardLaserPoint> _laserTrail = [];
  Timer? _laserTicker;
  final Set<int> _activePointers = <int>{};
  double? _pinchStartZoom;
  double? _pinchStartDistance;
  final Map<int, Offset> _pointerPositions = {};

  final HorizontalScrollFallback _horizontalScroll = HorizontalScrollFallback();

  // Inline text placement state (reference coordinates).
  Offset? _pendingTextRef;
  final TextEditingController _textController = TextEditingController();
  final FocusNode _textFocus = FocusNode();

  @override
  void dispose() {
    _laserTicker?.cancel();
    _horizontalScroll.dispose();
    _textController.dispose();
    _textFocus.dispose();
    super.dispose();
  }

  double _refScaleForViewport(double viewportWidth) {
    final surface = widget.controller.surfaceStyle;
    if (surface.isNotebook) {
      final pageCssW =
          widget.controller.notebookWidthMode == NotebookWidthMode.centered
          ? math.min(viewportWidth, BoardCanvasTokens.notebookMaxLogicalW)
          : viewportWidth;
      return (pageCssW / BoardCanvasTokens.coordRefW) * widget.controller.zoom;
    }
    return (viewportWidth / BoardCanvasTokens.coordRefW) *
        widget.controller.zoom;
  }

  Offset _toRef(Offset local, double scale) {
    return Offset(local.dx / scale, local.dy / scale);
  }

  void _startLaserDecay() {
    _laserTicker ??= Timer.periodic(const Duration(milliseconds: 36), (timer) {
      final cutoff = DateTime.now().subtract(const Duration(milliseconds: 1400));
      _laserTrail.removeWhere((p) => p.timestamp.isBefore(cutoff));
      if (_laserTrail.isEmpty) {
        timer.cancel();
        _laserTicker = null;
      }
      if (mounted) setState(() {});
    });
  }

  void _handlePointerDown(PointerDownEvent event, double scale) {
    _activePointers.add(event.pointer);
    _pointerPositions[event.pointer] = event.position;

    if (_activePointers.length == 2) {
      _activeStroke = null;
      _eraserCursorRef = null;
      final pts = _pointerPositions.values.toList(growable: false);
      _pinchStartDistance = (pts[0] - pts[1]).distance;
      _pinchStartZoom = widget.controller.zoom;
      _lastPanGlobal = Offset(
        (pts[0].dx + pts[1].dx) / 2,
        (pts[0].dy + pts[1].dy) / 2,
      );
      setState(() {});
      return;
    }

    if (_activePointers.length > 2) return;

    final ctrl = widget.controller;
    final ref = _toRef(event.localPosition, scale);

    final isStylusBlocked = ctrl.stylusOnly &&
        event.kind != PointerDeviceKind.stylus &&
        event.kind != PointerDeviceKind.invertedStylus;

    if (widget.isReadOnly ||
        ctrl.activeTool == BoardDockToolId.pan ||
        isStylusBlocked) {
      _lastPanGlobal = event.position;
      return;
    }

    if (_pendingTextRef != null) {
      _commitPendingText();
      return;
    }

    switch (ctrl.activeTool) {
      case BoardDockToolId.text:
        setState(() {
          _pendingTextRef = ref;
          _textController.clear();
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _textFocus.requestFocus();
        });
        return;

      case BoardDockToolId.select:
      case BoardDockToolId.lasso:
        final hit = _hitTestStroke(ref);
        ctrl.selectStroke(hit?.id);
        _lastSelectDragRef = hit != null ? ref : null;
        _selectDragPushedHistory = false;
        return;

      case BoardDockToolId.laser:
        _laserTrail.add(BoardLaserPoint(ref, DateTime.now()));
        _startLaserDecay();
        setState(() {});
        return;

      case BoardDockToolId.eraser:
        setState(() => _eraserCursorRef = ref);
        _eraseAt(ref);
        return;

      case BoardDockToolId.pen:
      case BoardDockToolId.pencil:
      case BoardDockToolId.fountain:
      case BoardDockToolId.highlighter:
      case BoardDockToolId.line:
      case BoardDockToolId.arrow:
      case BoardDockToolId.rect:
      case BoardDockToolId.ellipse:
      case BoardDockToolId.triangle:
      case BoardDockToolId.rightTriangle:
        ctrl.selectStroke(null);
        final key = ctrl.strokeToolKeyFor(ctrl.activeTool);
        final settings = ctrl.settingsFor(key);
        final kind = switch (ctrl.activeTool) {
          BoardDockToolId.line => BoardStrokeKind.line,
          BoardDockToolId.arrow => BoardStrokeKind.arrow,
          BoardDockToolId.rect => BoardStrokeKind.rect,
          BoardDockToolId.ellipse => BoardStrokeKind.ellipse,
          BoardDockToolId.triangle => BoardStrokeKind.triangle,
          BoardDockToolId.rightTriangle => BoardStrokeKind.rightTriangle,
          _ => BoardStrokeKind.freehand,
        };
        final penStyle = switch (ctrl.activeTool) {
          BoardDockToolId.pencil => BoardPenStyle.pencil,
          BoardDockToolId.fountain => BoardPenStyle.fountain,
          BoardDockToolId.highlighter => BoardPenStyle.marker,
          _ => BoardPenStyle.ballpoint,
        };
        final pressure = event.pressure > 0 ? event.pressure : 0.5;
        final width = ctrl.activeTool == BoardDockToolId.highlighter
            ? BoardCanvasTokens.widthLevelToCanvasPx(settings.widthLevel) * 2.4
            : BoardCanvasTokens.widthLevelToCanvasPx(settings.widthLevel);

        setState(() {
          _activeStroke = BoardCanvasStroke(
            id: ctrl.newStrokeId(),
            points: [BoardCanvasPoint(x: ref.dx, y: ref.dy, p: pressure)],
            colorIndex: settings.colorIndex,
            colorHex: settings.customColorHex,
            strokeWidth: width,
            isHighlighter: ctrl.activeTool == BoardDockToolId.highlighter,
            kind: kind,
            penStyle: penStyle,
            fill:
                (kind == BoardStrokeKind.rect ||
                    kind == BoardStrokeKind.ellipse ||
                    kind == BoardStrokeKind.triangle ||
                    kind == BoardStrokeKind.rightTriangle) &&
                settings.filled,
          );
        });
      case BoardDockToolId.pan:
        break;
    }
  }

  void _handlePointerMove(PointerMoveEvent event, double scale) {
    _pointerPositions[event.pointer] = event.position;

    if (_activePointers.length >= 2 &&
        _pinchStartDistance != null &&
        _pinchStartZoom != null) {
      final pts = _pointerPositions.values.toList(growable: false);
      if (pts.length >= 2) {
        final dist = (pts[0] - pts[1]).distance;
        if (_pinchStartDistance! > 12) {
          widget.controller.setZoom(
            _pinchStartZoom! * (dist / _pinchStartDistance!),
          );
        }
        final mid = Offset(
          (pts[0].dx + pts[1].dx) / 2,
          (pts[0].dy + pts[1].dy) / 2,
        );
        if (_lastPanGlobal != null) {
          _scrollBy(_lastPanGlobal! - mid);
        }
        _lastPanGlobal = mid;
      }
      return;
    }

    if (_activePointers.length != 1) return;

    final ctrl = widget.controller;
    if (widget.isReadOnly || ctrl.activeTool == BoardDockToolId.pan) {
      if (_lastPanGlobal != null) {
        _scrollBy(_lastPanGlobal! - event.position);
      }
      _lastPanGlobal = event.position;
      return;
    }

    final ref = _toRef(event.localPosition, scale);

    if (ctrl.activeTool == BoardDockToolId.select) {
      final selectedId = ctrl.selectedStrokeId;
      final lastRef = _lastSelectDragRef;
      if (selectedId != null && lastRef != null) {
        final delta = ref - lastRef;
        if (delta.distance > 0.5) {
          if (!_selectDragPushedHistory) {
            ctrl.replaceStrokesWithHistory(ctrl.strokes);
            _selectDragPushedHistory = true;
          }
          ctrl.updateStrokeInPlace(
            selectedId,
            (s) => s.copyWith(
              points: s.points
                  .map(
                    (pt) => BoardCanvasPoint(
                      x: pt.x + delta.dx,
                      y: pt.y + delta.dy,
                      p: pt.p,
                    ),
                  )
                  .toList(growable: false),
            ),
          );
          _lastSelectDragRef = ref;
        }
      }
      return;
    }

    if (ctrl.activeTool == BoardDockToolId.laser) {
      _laserTrail.add(BoardLaserPoint(ref, DateTime.now()));
      _startLaserDecay();
      setState(() {});
      return;
    }

    if (ctrl.activeTool == BoardDockToolId.eraser) {
      setState(() => _eraserCursorRef = ref);
      _eraseAt(ref);
      return;
    }

    final active = _activeStroke;
    if (active == null) return;

    final pressure = event.pressure > 0 ? event.pressure : 0.5;
    if (active.kind == BoardStrokeKind.freehand) {
      final last = active.points.last;
      if ((ref.dx - last.x).abs() < 0.7 && (ref.dy - last.y).abs() < 0.7) {
        return;
      }
      setState(() {
        _activeStroke = active.copyWith(
          points: [
            ...active.points,
            BoardCanvasPoint(x: ref.dx, y: ref.dy, p: pressure),
          ],
        );
      });
    } else {
      setState(() {
        _activeStroke = active.copyWith(
          points: [
            active.points.first,
            BoardCanvasPoint(x: ref.dx, y: ref.dy, p: pressure),
          ],
        );
      });
    }
  }

  void _handlePointerUpOrCancel(int pointerId) {
    _activePointers.remove(pointerId);
    _pointerPositions.remove(pointerId);
    if (_activePointers.isEmpty) {
      _lastPanGlobal = null;
      _lastSelectDragRef = null;
      _selectDragPushedHistory = false;
      _pinchStartDistance = null;
      _pinchStartZoom = null;
      _eraserCursorRef = null;
    }

    final active = _activeStroke;
    if (active != null && _activePointers.isEmpty) {
      _activeStroke = null;
      final points = active.points.length == 1
          ? [
              active.points.first,
              BoardCanvasPoint(
                x: active.points.first.x + 0.5,
                y: active.points.first.y + 0.5,
                p: active.points.first.p,
              ),
            ]
          : active.points;
      widget.controller.commitStroke(active.copyWith(points: points));
    }
    if (mounted) setState(() {});
  }

  void _scrollBy(Offset delta) {
    final expandYNeeded =
        widget.scrollController.hasClients &&
        !widget.controller.surfaceStyle.isNotebook &&
        (widget.scrollController.position.pixels + delta.dy) >
            widget.scrollController.position.maxScrollExtent - 220;
    final hCtrl = _horizontalScroll.controller;
    final expandXNeeded =
        !widget.controller.lockBoardWidth &&
        hCtrl.hasClients &&
        !widget.controller.surfaceStyle.isNotebook &&
        (hCtrl.position.pixels + delta.dx) >
            hCtrl.position.maxScrollExtent - 220;

    if (expandXNeeded || expandYNeeded) {
      widget.controller.addSpaceOrPage(
        expandX: expandXNeeded,
        expandY: expandYNeeded,
      );
    }

    if (widget.scrollController.hasClients && delta.dy.abs() > 0.01) {
      final pos = widget.scrollController.position;
      final nextY = (pos.pixels + delta.dy).clamp(
        pos.minScrollExtent,
        pos.maxScrollExtent,
      );
      if ((nextY - pos.pixels).abs() > 0.01) {
        widget.scrollController.jumpTo(nextY);
      }
    }
    if (!widget.controller.lockBoardWidth &&
        hCtrl.hasClients &&
        delta.dx.abs() > 0.01) {
      final pos = hCtrl.position;
      final nextX = (pos.pixels + delta.dx).clamp(
        pos.minScrollExtent,
        pos.maxScrollExtent,
      );
      if ((nextX - pos.pixels).abs() > 0.01) {
        hCtrl.jumpTo(nextX);
      }
    }
  }

  BoardCanvasStroke? _hitTestStroke(Offset ref) {
    const threshold = 24.0;
    for (final stroke in widget.controller.strokes.reversed) {
      if (stroke.points.isEmpty) continue;
      if (stroke.kind == BoardStrokeKind.text) {
        final anchor = stroke.points.first;
        final rect = Rect.fromLTWH(
          anchor.x - 10,
          anchor.y - 26,
          math.max(90, (stroke.text?.length ?? 4) * 14.0),
          42,
        );
        if (rect.contains(ref)) return stroke;
      }
      for (final pt in stroke.points) {
        if ((Offset(pt.x, pt.y) - ref).distance <=
            threshold + stroke.strokeWidth) {
          return stroke;
        }
      }
    }
    return null;
  }

  void _eraseAt(Offset ref) {
    final ctrl = widget.controller;
    final radius = BoardCanvasTokens.eraserLevelToRadiusRef(ctrl.eraserSize);
    final strokes = ctrl.strokes;
    if (strokes.isEmpty) return;

    if (ctrl.eraserMode == BoardEraserMode.stroke) {
      final filtered = strokes.where((stroke) {
        return !stroke.points.any(
          (pt) =>
              (Offset(pt.x, pt.y) - ref).distance <=
              radius + stroke.strokeWidth * 0.5,
        );
      }).toList(growable: false);
      if (filtered.length != strokes.length) {
        ctrl.replaceStrokesWithHistory(filtered);
      }
      return;
    }

    // Partial eraser: splits freehand strokes into clean remaining runs.
    var changed = false;
    final nextStrokes = <BoardCanvasStroke>[];
    for (final stroke in strokes) {
      if (stroke.kind != BoardStrokeKind.freehand) {
        final touched = stroke.points.any(
          (pt) => (Offset(pt.x, pt.y) - ref).distance <= radius,
        );
        if (touched) {
          changed = true;
        } else {
          nextStrokes.add(stroke);
        }
        continue;
      }

      final segments = <List<BoardCanvasPoint>>[];
      var currentRun = <BoardCanvasPoint>[];
      var strokeHit = false;

      for (final pt in stroke.points) {
        final dist = (Offset(pt.x, pt.y) - ref).distance;
        if (dist <= radius + stroke.strokeWidth * 0.4) {
          strokeHit = true;
          if (currentRun.length >= 2) {
            segments.add(currentRun);
          }
          currentRun = <BoardCanvasPoint>[];
        } else {
          currentRun.add(pt);
        }
      }
      if (currentRun.length >= 2) {
        segments.add(currentRun);
      }

      if (!strokeHit) {
        nextStrokes.add(stroke);
      } else {
        changed = true;
        for (var i = 0; i < segments.length; i++) {
          nextStrokes.add(
            stroke.copyWith(
              id: i == 0 ? stroke.id : ctrl.newStrokeId(),
              points: segments[i],
            ),
          );
        }
      }
    }

    if (changed) {
      ctrl.replaceStrokesWithHistory(nextStrokes);
    }
  }

  void _commitPendingText() {
    final pos = _pendingTextRef;
    final text = _textController.text.trim();
    setState(() => _pendingTextRef = null);
    if (pos == null || text.isEmpty) return;

    final ctrl = widget.controller;
    final settings = ctrl.settingsFor('pen');
    ctrl.commitStroke(
      BoardCanvasStroke(
        id: ctrl.newStrokeId(),
        points: [BoardCanvasPoint(x: pos.dx, y: pos.dy)],
        colorIndex: settings.colorIndex,
        colorHex: settings.customColorHex,
        strokeWidth: BoardCanvasTokens.widthLevelToCanvasPx(settings.widthLevel),
        kind: BoardStrokeKind.text,
        text: text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    widget.controller.updateThemeDark(isDark);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final pallet = context.pallet;
        final bgColor = ctrl.effectiveBgColor;
        final isDarkSurf = ctrl.isDarkSurface;

        return LayoutBuilder(
          builder: (context, constraints) {
            final vw = math.max(320.0, constraints.maxWidth);
            final vh = math.max(320.0, constraints.maxHeight);
            final scale = _refScaleForViewport(vw);
            final isNotebook = ctrl.surfaceStyle.isNotebook;

            final double canvasW;
            final double canvasH;
            if (isNotebook) {
              canvasW = BoardCanvasTokens.coordRefW * scale;
              final pagesTotalRef =
                  ctrl.notebookPages * BoardCanvasTokens.notebookPageHRef +
                  (ctrl.notebookPages - 1) *
                      BoardCanvasTokens.notebookPageGapRef +
                  180;
              canvasH = math.max(vh, pagesTotalRef * scale);
            } else {
              canvasW = math.max(vw, ctrl.blankWorldW * scale);
              canvasH = math.max(vh, ctrl.blankWorldH * scale);
            }

            final canvasWidget = Container(
              width: canvasW,
              height: canvasH,
              decoration: isNotebook
                  ? BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: pallet.border.withValues(alpha: 0.7),
                      ),
                    )
                  : BoxDecoration(color: bgColor),
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) => _handlePointerDown(e, scale),
                onPointerMove: (e) => _handlePointerMove(e, scale),
                onPointerUp: (e) => _handlePointerUpOrCancel(e.pointer),
                onPointerCancel: (e) => _handlePointerUpOrCancel(e.pointer),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Pinned borderless PDFs/images sit directly on the board beneath ink so
                    // teachers can annotate straight on top of them.
                    BoardMediaObjectsLayer(
                      objects: ctrl.mediaObjects.where((o) => o.pinned).toList(growable: false),
                      scale: scale,
                      canEdit: !widget.isReadOnly,
                      onUpdateObject: ctrl.updateMediaObject,
                      onRemoveObject: ctrl.removeMediaObject,
                    ),
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: BoardCanvasPainter(
                            controller: ctrl,
                            activeStroke: _activeStroke,
                            eraserCursorRef: _eraserCursorRef,
                            laserTrail: _laserTrail,
                            scale: scale,
                            isDarkSurface: isDarkSurf,
                          ),
                        ),
                      ),
                    ),
                    // Unpinned borderless PDFs/images sit above ink for drag, resize, page flip & pin.
                    BoardMediaObjectsLayer(
                      objects: ctrl.mediaObjects.where((o) => !o.pinned).toList(growable: false),
                      scale: scale,
                      canEdit: !widget.isReadOnly,
                      onUpdateObject: ctrl.updateMediaObject,
                      onRemoveObject: ctrl.removeMediaObject,
                    ),
                    if (!widget.isReadOnly)
                      for (final pinnedObj in ctrl.mediaObjects.where((o) => o.pinned))
                        Positioned(
                          left: (pinnedObj.x + pinnedObj.width - 36) * scale,
                          top: (pinnedObj.y + 6) * scale,
                          child: Material(
                            color: pallet.card.withValues(alpha: 0.85),
                            elevation: 2,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => ctrl.updateMediaObject(
                                pinnedObj.copyWith(pinned: false),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Icon(
                                  LucideIcons.pin,
                                  size: 13,
                                  color: pallet.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    if (ctrl.strokes.isEmpty &&
                        _activeStroke == null &&
                        widget.emptyHint != null)
                      Positioned.fill(
                        child: IgnorePointer(child: widget.emptyHint!),
                      ),
                    if (_pendingTextRef != null)
                      _PendingTextOverlay(
                        left: (_pendingTextRef!.dx * scale).clamp(
                          12.0,
                          math.max(12.0, canvasW - 230),
                        ),
                        top: (_pendingTextRef!.dy * scale).clamp(
                          12.0,
                          math.max(12.0, canvasH - 72),
                        ),
                        controller: _textController,
                        focusNode: _textFocus,
                        onCommit: _commitPendingText,
                      ),
                    if (ctrl.selectedStrokeId != null)
                      _SelectedStrokePill(
                        canWriteSolution:
                            ctrl.selectedRecognizedQuestion != null,
                        onWriteSolution:
                            ctrl.selectedRecognizedQuestion != null
                                ? () {
                                    final q = ctrl.selectedRecognizedQuestion!;
                                    ctrl.writeSolutionToBoard(q);
                                    ctrl.selectStroke(null);
                                  }
                                : null,
                        onDelete: ctrl.deleteSelectedStroke,
                      ),
                  ],
                ),
              ),
            );

            final outerBg = isNotebook
                ? (isDark ? pallet.background : pallet.muted)
                : bgColor;

            return Container(
              width: vw,
              height: vh,
              color: outerBg,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    controller: widget.scrollController,
                    physics: const NeverScrollableScrollPhysics(),
                    child: SingleChildScrollView(
                      controller: _horizontalScroll.controller,
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      child: Padding(
                        padding: isNotebook
                            ? EdgeInsets.only(
                                top: BoardCanvasTokens.notebookTopPad,
                                bottom: BoardCanvasTokens.notebookBottomPad,
                                left: canvasW < vw ? (vw - canvasW) / 2 : 0,
                                right: canvasW < vw ? (vw - canvasW) / 2 : 0,
                              )
                            : EdgeInsets.zero,
                        child: canvasWidget,
                      ),
                    ),
                  ),
                  if (widget.objectsOverlay != null)
                    Positioned.fill(child: widget.objectsOverlay!),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PendingTextOverlay extends StatelessWidget {
  const _PendingTextOverlay({
    required this.left,
    required this.top,
    required this.controller,
    required this.focusNode,
    required this.onCommit,
  });

  final double left;
  final double top;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return Positioned(
      left: left,
      top: top,
      child: Material(
        color: pallet.card,
        elevation: 4,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: 220,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: pallet.primary),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    hintText: 'Type annotation…',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: theme.textTheme.bodyMedium,
                  onSubmitted: (_) => onCommit(),
                ),
              ),
              IconButton(
                onPressed: onCommit,
                tooltip: 'Place text',
                icon: const Icon(Icons.check_rounded, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedStrokePill extends StatelessWidget {
  const _SelectedStrokePill({
    required this.onDelete,
    this.canWriteSolution = false,
    this.onWriteSolution,
  });

  final VoidCallback onDelete;
  final bool canWriteSolution;
  final VoidCallback? onWriteSolution;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return Positioned(
      top: 90,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          color: pallet.card.withValues(alpha: 0.96),
          elevation: 4,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  canWriteSolution ? 'Recognized question' : 'Selected',
                  style: theme.textTheme.labelSmall,
                ),
                if (canWriteSolution && onWriteSolution != null) ...[
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                    onPressed: onWriteSolution,
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 15),
                    label: const Text(
                      'Write Solution',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: pallet.destructive,
                  ),
                  label: Text(
                    'Delete',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: pallet.destructive,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HorizontalScrollFallback {
  final ScrollController controller = ScrollController();

  void dispose() => controller.dispose();
}
