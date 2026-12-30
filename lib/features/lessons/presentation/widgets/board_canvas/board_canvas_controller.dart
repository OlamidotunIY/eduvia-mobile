import 'dart:async';
import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_engine_rust/board_engine_switch.dart';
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
       _mediaObjects = List<BoardMediaObject>.from(initialState.objects),
       _preservedRawObjects = List<Map<String, dynamic>>.from(
         initialState.preservedRawObjects,
       ),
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
  List<BoardMediaObject> _mediaObjects;
  List<Map<String, dynamic>> _preservedRawObjects;
  final List<List<BoardCanvasStroke>> _undoStack = [];
  final List<List<BoardCanvasStroke>> _redoStack = [];
  String? _selectedStrokeId;
  bool _isDarkTheme;
  bool _stylusOnly = false;
  bool _lockBoardWidth = false;
  final Map<String, QuestionBankItem> _writtenQuestionByStrokeId = {};
  bool _hasPendingSave = false;
  Timer? _saveDebounce;

  bool get stylusOnly => _stylusOnly;
  bool get lockBoardWidth => _lockBoardWidth;

  void setStylusOnly(bool value) {
    if (_stylusOnly == value) return;
    _stylusOnly = value;
    notifyListeners();
  }

  void setLockBoardWidth(bool value) {
    if (_lockBoardWidth == value) return;
    _lockBoardWidth = value;
    notifyListeners();
  }

  void toggleLockBoardWidth() => setLockBoardWidth(!_lockBoardWidth);

  QuestionBankItem? get selectedRecognizedQuestion {
    final sid = _selectedStrokeId;
    if (sid == null) return null;
    return _writtenQuestionByStrokeId[sid];
  }

  double findNextOpenAnchorY({double fallbackY = 120}) {
    final fromRust = MobileBoardEngineSwitch.findNextOpenAnchorYOrNull(
      _strokes,
      fallbackY: fallbackY,
    );
    if (fromRust != null) return fromRust;
    if (_strokes.isEmpty) return fallbackY;
    var maxY = 0.0;
    for (final stroke in _strokes) {
      for (final pt in stroke.points) {
        if (pt.y > maxY) maxY = pt.y;
      }
      if (stroke.kind == BoardStrokeKind.text && stroke.points.isNotEmpty) {
        final lines = (stroke.text ?? '').split('\n').length;
        final textBottom = stroke.points.first.y + (lines * 28.0);
        if (textBottom > maxY) maxY = textBottom;
      }
    }
    return math.max(fallbackY, maxY + 64.0);
  }

  static String _cleanMathText(String raw) {
    final fromRust = MobileBoardEngineSwitch.flattenMathOrNull(raw);
    if (fromRust != null) return fromRust.trim();
    var out = raw
        .replaceAll(r'$$', '')
        .replaceAll(r'\[', '')
        .replaceAll(r'\]', '')
        .replaceAll(r'\(', '')
        .replaceAll(r'\)', '')
        .replaceAll(r'$', '')
        .replaceAll(r'\times', '×')
        .replaceAll(r'\div', '÷')
        .replaceAll(r'\cdot', '·')
        .replaceAll(r'\pm', '±')
        .replaceAll(r'\leq', '≤')
        .replaceAll(r'\le', '≤')
        .replaceAll(r'\geq', '≥')
        .replaceAll(r'\ge', '≥')
        .replaceAll(r'\neq', '≠')
        .replaceAll(r'\pi', 'π')
        .replaceAll(r'\theta', 'θ')
        .replaceAll(r'\alpha', 'α')
        .replaceAll(r'\beta', 'β')
        .replaceAll(r'^\circ', '°')
        .replaceAll(r'\degree', '°')
        .replaceAll('^2', '²')
        .replaceAll('^3', '³');
    out = out.replaceAllMapped(
      RegExp(r'\\frac\{([^}]+)\}\{([^}]+)\}'),
      (m) => '${m.group(1)}/${m.group(2)}',
    );
    out = out.replaceAllMapped(
      RegExp(r'\\sqrt\{([^}]+)\}'),
      (m) => '√(${m.group(1)})',
    );
    return out.trim();
  }

  void writeQuestionToBoard(QuestionBankItem item, {double? anchorY}) {
    final resolvedY = anchorY ?? findNextOpenAnchorY();
    final ink = isDarkSurface ? '#F8FAFC' : '#0F172A';
    final lines = <String>[
      'Q: ${_cleanMathText(item.stem)}',
      if (item.options.isNotEmpty)
        ...item.options.map((o) => '  ${o.key}) ${_cleanMathText(o.text)}'),
    ];
    final rustStrokes = MobileBoardEngineSwitch.synthesizeHandwritingOrNull(
      lines: lines,
      originX: 96,
      originY: resolvedY,
      colorHex: ink,
      questionId: item.id,
      seed: item.id.hashCode.abs(),
    );
    if (rustStrokes != null && rustStrokes.isNotEmpty) {
      _writtenQuestionByStrokeId[rustStrokes.first.id] = item;
      replaceStrokesWithHistory([..._strokes, ...rustStrokes]);
      return;
    }
    final text = lines.join('\n');
    final stroke = BoardCanvasStroke(
      id: _uuid.v4(),
      kind: BoardStrokeKind.text,
      points: [BoardCanvasPoint(x: 96, y: resolvedY)],
      colorIndex: 0,
      colorHex: ink,
      strokeWidth: 2,
      text: text,
    );
    _writtenQuestionByStrokeId[stroke.id] = item;
    commitStroke(stroke);
  }

  void writeSolutionToBoard(QuestionBankItem item, {double? anchorY}) {
    final resolvedY = anchorY ?? findNextOpenAnchorY(fallbackY: 220);
    final accent = isDarkSurface ? '#34D399' : '#047857';
    final solutionLines = <String>[
      'Solution (${item.subject} · ${item.maxMarks} marks):',
      'Review key steps for: ${_cleanMathText(item.stem)}',
    ];
    final rustStrokes = MobileBoardEngineSwitch.synthesizeHandwritingOrNull(
      lines: solutionLines,
      originX: 96,
      originY: resolvedY,
      colorHex: accent,
      questionId: item.id,
      seed: (item.id.hashCode.abs() + 31),
    );
    if (rustStrokes != null && rustStrokes.isNotEmpty) {
      replaceStrokesWithHistory([..._strokes, ...rustStrokes]);
      return;
    }
    final solutionText = solutionLines.join('\n');
    final stroke = BoardCanvasStroke(
      id: _uuid.v4(),
      kind: BoardStrokeKind.text,
      points: [BoardCanvasPoint(x: 96, y: resolvedY)],
      colorIndex: 0,
      colorHex: accent,
      strokeWidth: 2,
      text: solutionText,
    );
    commitStroke(stroke);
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
    return raw == BoardSurfaceStyle.blank ? BoardSurfaceStyle.whiteboard : raw;
  }

  void _applyLegacySurfacePresetIfNeeded(BoardSurfaceStyle raw) {
    if (_boardBgHex != null) return;
    if (raw == BoardSurfaceStyle.blackboard) {
      _boardBgHex = BoardCanvasTokens.defaultDarkBgHex;
    } else if (raw == BoardSurfaceStyle.whiteboard ||
        raw == BoardSurfaceStyle.grid ||
        raw == BoardSurfaceStyle.notebook) {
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
      case BoardDockToolId.triangle:
      case BoardDockToolId.rightTriangle:
        return 'shape';
      case BoardDockToolId.pen:
      case BoardDockToolId.text:
      case BoardDockToolId.select:
      case BoardDockToolId.lasso:
      case BoardDockToolId.pan:
      case BoardDockToolId.laser:
      case BoardDockToolId.eraser:
        return 'pen';
    }
  }

  BoardToolSettings settingsFor(String toolKey) {
    return _toolConfigs[toolKey] ?? _toolConfigs['pen']!;
  }

  String _contrastSafeHex(String rawHex) {
    final fromRust = MobileBoardEngineSwitch.resolveColorOrNull(
      colorHex: rawHex,
      colorIndex: 0,
      surfaceStyle: _surfaceStyle,
      isDarkTheme: _isDarkTheme,
    );
    if (fromRust != null && fromRust.isNotEmpty) return fromRust;
    final color = BoardCanvasTokens.colorFromHex(rawHex);
    final lum = color.computeLuminance();
    if (isDarkSurface && lum < 0.14) {
      return '#F8FAFC';
    }
    if (!isDarkSurface && lum > 0.86) {
      return '#0F172A';
    }
    return rawHex;
  }

  Color resolveInkColor({
    required int colorIndex,
    String? customHex,
  }) {
    if (customHex != null && customHex.isNotEmpty) {
      return BoardCanvasTokens.colorFromHex(_contrastSafeHex(customHex));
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
    if (customHex != null && customHex.isNotEmpty) {
      return _contrastSafeHex(customHex);
    }
    final palette = isDarkSurface
        ? BoardCanvasTokens.darkInkHexes
        : BoardCanvasTokens.lightInkHexes;
    return palette[colorIndex.clamp(0, palette.length - 1)];
  }

  List<BoardMediaObject> get mediaObjects => List.unmodifiable(_mediaObjects);

  void addMediaObject(BoardMediaObject obj) {
    _mediaObjects = [..._mediaObjects, obj];
    notifyListeners();
    _scheduleSave();
  }

  void updateMediaObject(BoardMediaObject updated) {
    final idx = _mediaObjects.indexWhere((o) => o.id == updated.id);
    if (idx < 0) return;
    final next = List<BoardMediaObject>.from(_mediaObjects);
    next[idx] = updated;
    _mediaObjects = next;
    notifyListeners();
    _scheduleSave();
  }

  void removeMediaObject(String id) {
    final next = _mediaObjects.where((o) => o.id != id).toList();
    if (next.length == _mediaObjects.length) return;
    _mediaObjects = next;
    notifyListeners();
    _scheduleSave();
  }

  BoardCanvasState toCanvasState() {
    return BoardCanvasState(
      strokes: List<BoardCanvasStroke>.from(_strokes),
      objects: List<BoardMediaObject>.from(_mediaObjects),
      preservedRawObjects: List<Map<String, dynamic>>.from(_preservedRawObjects),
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
    _mediaObjects = List<BoardMediaObject>.from(next.objects);
    _preservedRawObjects = List<Map<String, dynamic>>.from(
      next.preservedRawObjects,
    );
    notifyListeners();
  }

  void selectTool(BoardDockToolId tool) {
    if (_activeTool == tool) return;
    _activeTool = tool;
    if (tool != BoardDockToolId.select && tool != BoardDockToolId.lasso) {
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
    if (normalized == BoardSurfaceStyle.blackboard) {
      _boardBgHex = BoardCanvasTokens.defaultDarkBgHex;
    } else {
      _boardBgHex = BoardCanvasTokens.defaultLightBgHex;
    }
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

  void addSpaceOrPage({bool expandX = true, bool expandY = true}) {
    if (_surfaceStyle.isNotebook) {
      _notebookPages = (_notebookPages + 1).clamp(1, 30);
      notifyListeners();
      _scheduleSave();
      return;
    }
    var changed = false;
    if (expandY && _blankWorldH < BoardCanvasTokens.maxWorldH) {
      _blankWorldH = math.min(
        BoardCanvasTokens.maxWorldH,
        _blankWorldH + 1400,
      );
      changed = true;
    }
    if (expandX && _blankWorldW < BoardCanvasTokens.maxWorldW) {
      _blankWorldW = math.min(
        BoardCanvasTokens.maxWorldW,
        _blankWorldW + 1200,
      );
      changed = true;
    }
    if (changed) notifyListeners();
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
