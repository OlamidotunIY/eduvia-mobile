import 'dart:async';
import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Mutable configuration for a single drawing tool family (ink, width, fill).
class BoardToolSettings {
  const BoardToolSettings({
    required this.colorIndex,
    this.customColorHex,
    required this.widthLevel,
    this.filled = false,
  });

  final int colorIndex;
  final String? customColorHex;
  final int widthLevel;
  final bool filled;

  BoardToolSettings copyWith({
    int? colorIndex,
    String? customColorHex,
    bool clearCustomHex = false,
    int? widthLevel,
    bool? filled,
  }) {
    return BoardToolSettings(
      colorIndex: colorIndex ?? this.colorIndex,
      customColorHex: clearCustomHex
          ? null
          : (customColorHex ?? this.customColorHex),
      widthLevel: (widthLevel ?? this.widthLevel).clamp(1, 10),
      filled: filled ?? this.filled,
    );
  }
}

/// Controller holding live drawing strokes, tool settings, undo/redo stacks,
/// surface mode (`Blank` vs `Notebook`), zoom, and debounced server persistence.
class BoardCanvasController extends ChangeNotifier {
  BoardCanvasController({
    required BoardCanvasState initialState,
    required bool initialIsDarkTheme,
    this.onPersist,
    this.onStrokeCommitted,
    this.onStrokesReplaced,
    this.onCanvasCleared,
  }) : _surfaceStyle = _normalizeSurfaceStyle(initialState.surfaceStyle),
       _boardBgHex = initialState.boardBgColor,
       _notebookWidthMode = initialState.notebookWidthMode,
       _notebookPages = math.max(
         BoardCanvasTokens.initialNotebookPages,
         initialState.notebookPages,
       ),
       _strokes = List<BoardCanvasStroke>.from(initialState.strokes),
       _isDarkTheme = initialIsDarkTheme {
    _applyLegacySurfacePresetIfNeeded(initialState.surfaceStyle);
  }

  static const _uuid = Uuid();

  final void Function(BoardCanvasState state)? onPersist;
  final void Function(BoardCanvasStroke stroke)? onStrokeCommitted;
  final void Function(List<BoardCanvasStroke> strokes)? onStrokesReplaced;
  final VoidCallback? onCanvasCleared;

  final Map<String, BoardToolSettings> _toolConfigs = {
    'pen': const BoardToolSettings(colorIndex: 0, widthLevel: 3),
    'pencil': const BoardToolSettings(colorIndex: 8, widthLevel: 2),
    'fountain': const BoardToolSettings(colorIndex: 1, widthLevel: 4),
    'highlighter': const BoardToolSettings(colorIndex: 2, widthLevel: 7),
    'shape': const BoardToolSettings(colorIndex: 0, widthLevel: 3),
  };

  BoardDockToolId _activeTool = BoardDockToolId.pen;
  BoardEraserMode _eraserMode = BoardEraserMode.partial;
  int _eraserSize = 4;
  double _zoom = 1.0;

  BoardSurfaceStyle _surfaceStyle;
  String? _boardBgHex;
  NotebookWidthMode _notebookWidthMode;
  int _notebookPages;
  double _blankWorldW = BoardCanvasTokens.initialWorldW;
  double _blankWorldH = BoardCanvasTokens.initialWorldH;

  List<BoardCanvasStroke> _strokes;
  final List<List<BoardCanvasStroke>> _undoStack = [];
  final List<List<BoardCanvasStroke>> _redoStack = [];
  String? _selectedStrokeId;
  bool _isDarkTheme;
  bool _stylusOnly = false;
  bool _hasPendingSave = false;
  Timer? _saveDebounce;

  bool get stylusOnly => _stylusOnly;

  void setStylusOnly(bool value) {
    if (_stylusOnly == value) return;
    _stylusOnly = value;
    notifyListeners();
  }

  BoardDockToolId get activeTool => _activeTool;
  BoardEraserMode get eraserMode => _eraserMode;
  int get eraserSize => _eraserSize;
  double get zoom => _zoom;
  BoardSurfaceStyle get surfaceStyle => _surfaceStyle;
  String? get boardBgHex => _boardBgHex;
  NotebookWidthMode get notebookWidthMode => _notebookWidthMode;
  int get notebookPages => _notebookPages;
  double get blankWorldW => _blankWorldW;
  double get blankWorldH => _blankWorldH;
  List<BoardCanvasStroke> get strokes => List.unmodifiable(_strokes);
  String? get selectedStrokeId => _selectedStrokeId;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  bool get isDarkSurface => BoardCanvasTokens.isDarkHex(
    effectiveBgHex,
    fallbackDark: _isDarkTheme,
  );

  String get effectiveBgHex =>
      _boardBgHex ??
      (_isDarkTheme
          ? BoardCanvasTokens.defaultDarkBgHex
          : BoardCanvasTokens.defaultLightBgHex);

  Color get effectiveBgColor => BoardCanvasTokens.colorFromHex(
    effectiveBgHex,
    fallback: _isDarkTheme
        ? BoardCanvasTokens.blackboardSurface
        : BoardCanvasTokens.whiteboardSurface,
  );

  static BoardSurfaceStyle _normalizeSurfaceStyle(BoardSurfaceStyle raw) {
    return raw == BoardSurfaceStyle.notebook
        ? BoardSurfaceStyle.notebook
        : BoardSurfaceStyle.blank;
  }

  void _applyLegacySurfacePresetIfNeeded(BoardSurfaceStyle raw) {
    if (_boardBgHex != null) return;
    if (raw == BoardSurfaceStyle.blackboard) {
      _boardBgHex = BoardCanvasTokens.defaultDarkBgHex;
    } else if (raw == BoardSurfaceStyle.whiteboard) {
      _boardBgHex = BoardCanvasTokens.defaultLightBgHex;
    }
  }

  void updateThemeDark(bool isDark) {
    if (_isDarkTheme == isDark) return;
    _isDarkTheme = isDark;
    notifyListeners();
  }

  String strokeToolKeyFor(BoardDockToolId tool) {
    switch (tool) {
      case BoardDockToolId.pencil:
        return 'pencil';
      case BoardDockToolId.fountain:
        return 'fountain';
      case BoardDockToolId.highlighter:
        return 'highlighter';
      case BoardDockToolId.line:
      case BoardDockToolId.arrow:
      case BoardDockToolId.rect:
      case BoardDockToolId.ellipse:
        return 'shape';
      case BoardDockToolId.pen:
      case BoardDockToolId.text:
      case BoardDockToolId.select:
      case BoardDockToolId.pan:
      case BoardDockToolId.laser:
      case BoardDockToolId.eraser:
        return 'pen';
    }
  }

  BoardToolSettings settingsFor(String toolKey) {
    return _toolConfigs[toolKey] ?? _toolConfigs['pen']!;
  }

  Color resolveInkColor({
    required int colorIndex,
    String? customHex,
  }) {
    if (customHex != null && customHex.isNotEmpty) {
      return BoardCanvasTokens.colorFromHex(customHex);
    }
    final palette = isDarkSurface
        ? BoardCanvasTokens.darkInks
        : BoardCanvasTokens.lightInks;
    return palette[colorIndex.clamp(0, palette.length - 1)];
  }

  String resolveInkHex({
    required int colorIndex,
    String? customHex,
  }) {
    if (customHex != null && customHex.isNotEmpty) return customHex;
    final palette = isDarkSurface
        ? BoardCanvasTokens.darkInkHexes
        : BoardCanvasTokens.lightInkHexes;
    return palette[colorIndex.clamp(0, palette.length - 1)];
  }

  BoardCanvasState toCanvasState() {
    return BoardCanvasState(
      strokes: List<BoardCanvasStroke>.from(_strokes),
      surfaceStyle: _surfaceStyle,
      boardBgColor: _boardBgHex,
      notebookWidthMode: _notebookWidthMode,
      notebookPages: _notebookPages,
    );
  }

  void syncFromServer(BoardCanvasState? next) {
    if (next == null) return;
    if (_hasPendingSave) return;
    _surfaceStyle = _normalizeSurfaceStyle(next.surfaceStyle);
    _boardBgHex = next.boardBgColor;
    _notebookWidthMode = next.notebookWidthMode;
    _notebookPages = math.max(
      BoardCanvasTokens.initialNotebookPages,
      next.notebookPages,
    );
    _strokes = List<BoardCanvasStroke>.from(next.strokes);
    notifyListeners();
  }

  void selectTool(BoardDockToolId tool) {
    if (_activeTool == tool) return;
    _activeTool = tool;
    if (tool != BoardDockToolId.select) {
      _selectedStrokeId = null;
    }
    notifyListeners();
  }

  void setToolSettings(String key, BoardToolSettings next) {
    _toolConfigs[key] = next;
    notifyListeners();
  }

  void setEraserMode(BoardEraserMode mode) {
    if (_eraserMode == mode) return;
    _eraserMode = mode;
    notifyListeners();
  }

  void setEraserSize(int size) {
    final clamped = size.clamp(1, 10);
    if (_eraserSize == clamped) return;
    _eraserSize = clamped;
    notifyListeners();
  }

  void setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(0.5, 2.5);
    if ((_zoom - clamped).abs() < 0.001) return;
    _zoom = clamped;
    notifyListeners();
  }

  void setSurfaceStyle(BoardSurfaceStyle style) {
    final normalized = _normalizeSurfaceStyle(style);
    if (_surfaceStyle == normalized) return;
    _surfaceStyle = normalized;
    notifyListeners();
    _scheduleSave();
  }

  void setBoardBgHex(String? hex) {
    if (_boardBgHex == hex) return;
    _boardBgHex = hex;
    notifyListeners();
    _scheduleSave();
  }

  void toggleNotebookWidthMode() {
    _notebookWidthMode = _notebookWidthMode == NotebookWidthMode.centered
        ? NotebookWidthMode.full
        : NotebookWidthMode.centered;
    notifyListeners();
    _scheduleSave();
  }

  void addSpaceOrPage() {
    if (_surfaceStyle.isNotebook) {
      _notebookPages = (_notebookPages + 1).clamp(1, 30);
    } else {
      _blankWorldH = math.min(
        BoardCanvasTokens.maxWorldH,
        _blankWorldH + 1400,
      );
      _blankWorldW = math.min(
        BoardCanvasTokens.maxWorldW,
        _blankWorldW + 600,
      );
    }
    notifyListeners();
    _scheduleSave();
  }

  void resetToolPreferences() {
    _toolConfigs['pen'] = const BoardToolSettings(colorIndex: 0, widthLevel: 3);
    _toolConfigs['pencil'] =
        const BoardToolSettings(colorIndex: 8, widthLevel: 2);
    _toolConfigs['fountain'] =
        const BoardToolSettings(colorIndex: 1, widthLevel: 4);
    _toolConfigs['highlighter'] =
        const BoardToolSettings(colorIndex: 2, widthLevel: 7);
    _toolConfigs['shape'] =
        const BoardToolSettings(colorIndex: 0, widthLevel: 3);
    _eraserMode = BoardEraserMode.partial;
    _eraserSize = 4;
    _zoom = 1.0;
    notifyListeners();
  }

  void _pushUndoSnapshot() {
    _undoStack.add(List<BoardCanvasStroke>.from(_strokes));
    if (_undoStack.length > 60) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void commitStroke(BoardCanvasStroke stroke) {
    _pushUndoSnapshot();
    _strokes = [..._strokes, stroke];
    notifyListeners();
    onStrokeCommitted?.call(stroke);
    _scheduleSave();
  }

  void replaceStrokesWithHistory(List<BoardCanvasStroke> next) {
    _pushUndoSnapshot();
    _strokes = List<BoardCanvasStroke>.from(next);
    notifyListeners();
    onStrokesReplaced?.call(_strokes);
    _scheduleSave();
  }

  /// Apply a remote real-time stroke without re-broadcasting or pushing local undo.
  void applyRemoteStroke(BoardCanvasStroke stroke) {
    if (stroke.id.isNotEmpty && _strokes.any((s) => s.id == stroke.id)) return;
    _strokes = [..._strokes, stroke];
    notifyListeners();
  }

  /// Apply a remote full-canvas stroke replacement (e.g. remote undo/erase).
  void applyRemoteCanvasReplace(List<BoardCanvasStroke> next) {
    _strokes = List<BoardCanvasStroke>.from(next);
    notifyListeners();
  }

  /// Apply a remote clear-canvas event.
  void applyRemoteClear() {
    if (_strokes.isEmpty) return;
    _strokes = const [];
    _selectedStrokeId = null;
    notifyListeners();
  }

  void updateStrokeInPlace(
    String strokeId,
    BoardCanvasStroke Function(BoardCanvasStroke current) updater,
  ) {
    final idx = _strokes.indexWhere((s) => s.id == strokeId);
    if (idx < 0) return;
    final next = List<BoardCanvasStroke>.from(_strokes);
    next[idx] = updater(next[idx]);
    _strokes = next;
    notifyListeners();
    _scheduleSave();
  }

  void selectStroke(String? id) {
    if (_selectedStrokeId == id) return;
    _selectedStrokeId = id;
    notifyListeners();
  }

  void deleteSelectedStroke() {
    if (_selectedStrokeId == null) return;
    _pushUndoSnapshot();
    _strokes = _strokes.where((s) => s.id != _selectedStrokeId).toList();
    _selectedStrokeId = null;
    notifyListeners();
    _scheduleSave();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(List<BoardCanvasStroke>.from(_strokes));
    _strokes = _undoStack.removeLast();
    _selectedStrokeId = null;
    notifyListeners();
    onStrokesReplaced?.call(_strokes);
    _scheduleSave();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(List<BoardCanvasStroke>.from(_strokes));
    _strokes = _redoStack.removeLast();
    _selectedStrokeId = null;
    notifyListeners();
    onStrokesReplaced?.call(_strokes);
    _scheduleSave();
  }

  void clearDrawing() {
    if (_strokes.isEmpty) return;
    _pushUndoSnapshot();
    _strokes = const [];
    _selectedStrokeId = null;
    notifyListeners();
    onCanvasCleared?.call();
    persistNow();
  }

  String newStrokeId() => _uuid.v4();

  void _scheduleSave() {
    _hasPendingSave = true;
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 750), persistNow);
  }

  void persistNow() {
    _saveDebounce?.cancel();
    _hasPendingSave = false;
    onPersist?.call(toCanvasState());
  }

  @override
  void dispose() {
    if (_hasPendingSave) {
      persistNow();
    }
    _saveDebounce?.cancel();
    super.dispose();
  }
}

/// Ephemeral fading laser trail segment.
class _LaserPoint {
  const _LaserPoint(this.refOffset, this.timestamp);

  final Offset refOffset;
  final DateTime timestamp;
}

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
  final List<_LaserPoint> _laserTrail = [];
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
        final hit = _hitTestStroke(ref);
        ctrl.selectStroke(hit?.id);
        _lastSelectDragRef = hit != null ? ref : null;
        _selectDragPushedHistory = false;
        return;

      case BoardDockToolId.laser:
        _laserTrail.add(_LaserPoint(ref, DateTime.now()));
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
        ctrl.selectStroke(null);
        final key = ctrl.strokeToolKeyFor(ctrl.activeTool);
        final settings = ctrl.settingsFor(key);
        final kind = switch (ctrl.activeTool) {
          BoardDockToolId.line => BoardStrokeKind.line,
          BoardDockToolId.arrow => BoardStrokeKind.arrow,
          BoardDockToolId.rect => BoardStrokeKind.rect,
          BoardDockToolId.ellipse => BoardStrokeKind.ellipse,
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
                    kind == BoardStrokeKind.ellipse) &&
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
          widget.controller.setZoom(_pinchStartZoom! * (dist / _pinchStartDistance!));
        }
        final mid = Offset((pts[0].dx + pts[1].dx) / 2, (pts[0].dy + pts[1].dy) / 2);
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
      _laserTrail.add(_LaserPoint(ref, DateTime.now()));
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
    if (widget.scrollController.hasClients) {
      final pos = widget.scrollController.position;
      final nextY = (pos.pixels + delta.dy).clamp(
        pos.minScrollExtent,
        pos.maxScrollExtent,
      );
      widget.scrollController.jumpTo(nextY);
    }
    final hCtrl = _horizontalScroll.controller;
    if (hCtrl.hasClients) {
      final pos = hCtrl.position;
      final nextX = (pos.pixels + delta.dx).clamp(
        pos.minScrollExtent,
        pos.maxScrollExtent,
      );
      hCtrl.jumpTo(nextX);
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
          (pt) => (Offset(pt.x, pt.y) - ref).distance <= radius + stroke.strokeWidth * 0.5,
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
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _BoardCanvasPainter(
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
                    if (ctrl.strokes.isEmpty &&
                        _activeStroke == null &&
                        widget.emptyHint != null)
                      Positioned.fill(
                        child: IgnorePointer(child: widget.emptyHint!),
                      ),
                    if (_pendingTextRef != null)
                      Positioned(
                        left: (_pendingTextRef!.dx * scale).clamp(
                          12.0,
                          math.max(12.0, canvasW - 230),
                        ),
                        top: (_pendingTextRef!.dy * scale).clamp(
                          12.0,
                          math.max(12.0, canvasH - 72),
                        ),
                        child: Material(
                          color: pallet.card,
                          elevation: 4,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            width: 220,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: pallet.primary),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _textController,
                                    focusNode: _textFocus,
                                    decoration: const InputDecoration(
                                      hintText: 'Type annotation…',
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                    style: theme.textTheme.bodyMedium,
                                    onSubmitted: (_) => _commitPendingText(),
                                  ),
                                ),
                                IconButton(
                                  onPressed: _commitPendingText,
                                  tooltip: 'Place text',
                                  icon: const Icon(Icons.check_rounded, size: 18),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (ctrl.selectedStrokeId != null)
                      Positioned(
                        top: 90,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Material(
                            color: pallet.card.withValues(alpha: 0.95),
                            elevation: 3,
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Selected stroke',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: ctrl.deleteSelectedStroke,
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                      color: pallet.destructive,
                                    ),
                                    label: Text(
                                      'Delete',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: pallet.destructive),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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

class HorizontalScrollFallback {
  final ScrollController controller = ScrollController();

  void dispose() => controller.dispose();
}

class _BoardCanvasPainter extends CustomPainter {
  _BoardCanvasPainter({
    required this.controller,
    required this.activeStroke,
    required this.eraserCursorRef,
    required this.laserTrail,
    required this.scale,
    required this.isDarkSurface,
  });

  final BoardCanvasController controller;
  final BoardCanvasStroke? activeStroke;
  final Offset? eraserCursorRef;
  final List<_LaserPoint> laserTrail;
  final double scale;
  final bool isDarkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.surfaceStyle.isNotebook) {
      _paintNotebookRulings(canvas, size);
    }

    for (final stroke in controller.strokes) {
      _paintStroke(
        canvas,
        stroke,
        isSelected: stroke.id == controller.selectedStrokeId,
      );
    }
    if (activeStroke != null) {
      _paintStroke(canvas, activeStroke!, isSelected: false);
    }

    _paintLaser(canvas);
    _paintDusterCursor(canvas);
  }

  void _paintNotebookRulings(Canvas canvas, Size size) {
    final rulePaint = Paint()
      ..color = isDarkSurface
          ? BoardCanvasTokens.notebookRuleDark
          : BoardCanvasTokens.notebookRuleLight
      ..strokeWidth = math.max(1.0, 1.1 * scale);
    final marginPaint = Paint()
      ..color = isDarkSurface
          ? BoardCanvasTokens.notebookMarginDark
          : BoardCanvasTokens.notebookMarginLight
      ..strokeWidth = math.max(1.2, 1.5 * scale);
    final gapPaint = Paint()
      ..color = isDarkSurface
          ? BoardCanvasTokens.charcoalSurface.withValues(alpha: 0.9)
          : BoardCanvasTokens.coolSlateSurface
      ..style = PaintingStyle.fill;

    final pageH = BoardCanvasTokens.notebookPageHRef * scale;
    final pageGap = BoardCanvasTokens.notebookPageGapRef * scale;
    final step = 44.0 * scale;
    final marginX = 96.0 * scale;

    for (var page = 0; page < controller.notebookPages; page++) {
      final pageTop = page * (pageH + pageGap);
      final pageBottom = pageTop + pageH;

      // Vertical margin rule on each sheet.
      canvas.drawLine(
        Offset(marginX, pageTop + 28 * scale),
        Offset(marginX, pageBottom - 20 * scale),
        marginPaint,
      );

      for (var y = pageTop + 88 * scale; y < pageBottom - 24 * scale; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
      }

      // Page divider band between pages.
      if (page < controller.notebookPages - 1) {
        canvas.drawRect(
          Rect.fromLTWH(0, pageBottom, size.width, pageGap),
          gapPaint,
        );
      }
    }
  }

  void _paintStroke(
    Canvas canvas,
    BoardCanvasStroke stroke, {
    required bool isSelected,
  }) {
    if (stroke.points.isEmpty) return;

    final color = controller.resolveInkColor(
      colorIndex: stroke.colorIndex,
      customHex: stroke.colorHex,
    );
    final scaledWidth = math.max(1.0, stroke.strokeWidth * scale);

    if (stroke.kind == BoardStrokeKind.text &&
        stroke.text != null &&
        stroke.text!.isNotEmpty) {
      final fontSize = math.max(14.0, (16.0 + stroke.strokeWidth * 1.4) * scale);
      final tp = TextPainter(
        text: TextSpan(
          text: stroke.text,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(
        stroke.points.first.x * scale,
        stroke.points.first.y * scale - fontSize * 0.8,
      );
      tp.paint(canvas, pos);
      if (isSelected) {
        _paintSelectionBox(
          canvas,
          Rect.fromLTWH(pos.dx - 6, pos.dy - 4, tp.width + 12, tp.height + 8),
        );
      }
      return;
    }

    final pts = stroke.points
        .map((p) => Offset(p.x * scale, p.y * scale))
        .toList(growable: false);

    final paint = Paint()
      ..color = stroke.isHighlighter
          ? color.withValues(alpha: 0.36)
          : stroke.penStyle == BoardPenStyle.pencil
          ? color.withValues(alpha: 0.84)
          : color
      ..strokeWidth = scaledWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = stroke.fill ? PaintingStyle.fill : PaintingStyle.stroke;

    if (stroke.kind == BoardStrokeKind.line && pts.length >= 2) {
      canvas.drawLine(pts.first, pts.last, paint);
    } else if (stroke.kind == BoardStrokeKind.arrow && pts.length >= 2) {
      final start = pts.first;
      final end = pts.last;
      canvas.drawLine(start, end, paint);
      final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
      final headLen = math.max(12.0, scaledWidth * 3.6);
      const spread = 0.45;
      final p1 = Offset(
        end.dx - headLen * math.cos(angle - spread),
        end.dy - headLen * math.sin(angle - spread),
      );
      final p2 = Offset(
        end.dx - headLen * math.cos(angle + spread),
        end.dy - headLen * math.sin(angle + spread),
      );
      canvas.drawLine(end, p1, paint);
      canvas.drawLine(end, p2, paint);
    } else if (stroke.kind == BoardStrokeKind.rect && pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      if (stroke.fill) {
        canvas.drawRect(
          rect,
          Paint()
            ..color = color.withValues(alpha: 0.22)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawRect(rect, paint..style = PaintingStyle.stroke);
    } else if (stroke.kind == BoardStrokeKind.ellipse && pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      if (stroke.fill) {
        canvas.drawOval(
          rect,
          Paint()
            ..color = color.withValues(alpha: 0.22)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawOval(rect, paint..style = PaintingStyle.stroke);
    } else if (stroke.penStyle == BoardPenStyle.fountain && pts.length >= 2) {
      // Variable velocity calligraphy width matching web fountain pen.
      for (var i = 1; i < pts.length; i++) {
        final a = pts[i - 1];
        final b = pts[i];
        final dist = (b - a).distance;
        final t = (1.0 - (dist / (32 * scale)).clamp(0.0, 0.72));
        final w = math.max(1.2, scaledWidth * (0.45 + 0.85 * t));
        canvas.drawLine(a, b, paint..strokeWidth = w);
      }
    } else {
      if (pts.length == 1) {
        canvas.drawCircle(
          pts.first,
          scaledWidth * 0.5,
          paint..style = PaintingStyle.fill,
        );
      } else {
        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (var i = 1; i < pts.length - 1; i++) {
          final mid = Offset(
            (pts[i].dx + pts[i + 1].dx) / 2,
            (pts[i].dy + pts[i + 1].dy) / 2,
          );
          path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
        }
        path.lineTo(pts.last.dx, pts.last.dy);
        canvas.drawPath(path, paint);
      }
    }

    if (isSelected && pts.isNotEmpty) {
      var minX = pts.first.dx;
      var maxX = pts.first.dx;
      var minY = pts.first.dy;
      var maxY = pts.first.dy;
      for (final p in pts) {
        minX = math.min(minX, p.dx);
        maxX = math.max(maxX, p.dx);
        minY = math.min(minY, p.dy);
        maxY = math.max(maxY, p.dy);
      }
      _paintSelectionBox(
        canvas,
        Rect.fromLTRB(minX - 10, minY - 10, maxX + 10, maxY + 10),
      );
    }
  }

  void _paintSelectionBox(Canvas canvas, Rect rect) {
    final boxPaint = Paint()
      ..color = BoardCanvasTokens.selectionAccent
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      boxPaint,
    );
  }

  void _paintLaser(Canvas canvas) {
    if (laserTrail.length < 2) return;
    final now = DateTime.now();
    for (var i = 1; i < laserTrail.length; i++) {
      final a = laserTrail[i - 1];
      final b = laserTrail[i];
      final ageMs = now.difference(b.timestamp).inMilliseconds;
      final opacity = (1.0 - ageMs / 1400.0).clamp(0.0, 1.0);
      if (opacity <= 0) continue;

      final pA = Offset(a.refOffset.dx * scale, a.refOffset.dy * scale);
      final pB = Offset(b.refOffset.dx * scale, b.refOffset.dy * scale);
      canvas.drawLine(
        pA,
        pB,
        Paint()
          ..color = BoardCanvasTokens.laserGlow.withValues(alpha: opacity * 0.45)
          ..strokeWidth = 11 * scale
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        pA,
        pB,
        Paint()
          ..color = BoardCanvasTokens.laserCore.withValues(alpha: opacity)
          ..strokeWidth = 3.5 * scale
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintDusterCursor(Canvas canvas) {
    final cursor = eraserCursorRef;
    if (cursor == null) return;
    final radius =
        BoardCanvasTokens.eraserLevelToRadiusRef(controller.eraserSize) * scale;
    final center = Offset(cursor.dx * scale, cursor.dy * scale);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = BoardCanvasTokens.dusterFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = BoardCanvasTokens.dusterBorder
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _BoardCanvasPainter oldDelegate) => true;
}
