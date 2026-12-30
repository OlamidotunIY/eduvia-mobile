/// Purpose:
///   Single runtime switch routing Eduvia Mobile board operations to the shared pure-Rust
///   engine (`libboard_ffi.so` via `dart:ffi`) when available and enabled, or cleanly back
///   to legacy Dart behavior on unsupported platforms / rollback.
///
/// Responsibilities:
///   - Mirror the Web `engine-switch.ts` pattern so Mobile and Web share identical Rust
///     handwriting, math flattening, contrast inversion, placement, and recognition logic.
///   - Convert Rust-emitted JSON strokes directly into `BoardCanvasStroke` entities.
library;

import 'package:eduvia_board_engine/eduvia_board_engine.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';

enum MobileBoardEngineMode { rust, legacy }

abstract final class MobileBoardEngineSwitch {
  static MobileBoardEngineMode mode = MobileBoardEngineMode.rust;

  static bool get isUsingRust =>
      mode == MobileBoardEngineMode.rust && BoardEngineFfi.instance != null;

  /// Converts a stroke to the shared Rust `board-model` JSON format.
  static Map<String, dynamic> strokeToRustJson(BoardCanvasStroke stroke) {
    return <String, dynamic>{
      'id': stroke.id,
      'kind': stroke.kind.apiValue,
      'points': stroke.points
          .map((pt) => <String, dynamic>{
                'x': pt.x,
                'y': pt.y,
                'pressure': pt.p ?? 0.5,
              })
          .toList(growable: false),
      'colorIndex': stroke.colorIndex,
      if (stroke.colorHex != null) 'color': stroke.colorHex,
      'strokeWidth': stroke.strokeWidth,
      'isHighlighter': stroke.isHighlighter,
      if (stroke.text != null) 'text': stroke.text,
      if (stroke.workspaceKey != null) 'workspaceKey': stroke.workspaceKey,
      if (stroke.questionId != null) 'questionId': stroke.questionId,
      if (stroke.revealAtMs != null) 'revealAtMs': stroke.revealAtMs,
    };
  }

  /// Parses a Rust-emitted stroke JSON map back into a Mobile `BoardCanvasStroke`.
  static BoardCanvasStroke strokeFromRustJson(Map<String, dynamic> json) {
    final rawPoints = (json['points'] as List<dynamic>? ?? const []);
    final points = rawPoints.map((raw) {
      final m = raw as Map<String, dynamic>;
      final pressure = (m['pressure'] as num?)?.toDouble();
      return BoardCanvasPoint(
        x: (m['x'] as num).toDouble(),
        y: (m['y'] as num).toDouble(),
        p: pressure,
      );
    }).toList(growable: false);

    return BoardCanvasStroke(
      id: json['id']?.toString() ?? '',
      points: points,
      colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
      colorHex: json['color']?.toString(),
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 1.85,
      isHighlighter: json['isHighlighter'] == true,
      kind: BoardStrokeKind.fromString(json['kind']?.toString()),
      penStyle: BoardPenStyle.handwriting,
      text: json['text']?.toString(),
      workspaceKey: json['workspaceKey']?.toString(),
      questionId: json['questionId']?.toString(),
      revealAtMs: (json['revealAtMs'] as num?)?.toInt(),
    );
  }

  /// Uses Rust `board-math` to strip `$...$` / `\(...\)` delimiters identically to Web.
  static String? flattenMathOrNull(String input) {
    final engine = BoardEngineFfi.instance;
    if (!isUsingRust || engine == null) return null;
    return engine.flattenMath(input);
  }

  /// Uses Rust `board-theme` to invert slate/chalk contrast identically to Web.
  static String? resolveColorOrNull({
    required String? colorHex,
    required int colorIndex,
    required BoardSurfaceStyle surfaceStyle,
    required bool isDarkTheme,
  }) {
    final engine = BoardEngineFfi.instance;
    if (!isUsingRust || engine == null) return null;
    return engine.resolveColor(colorHex, colorIndex, surfaceStyle.apiValue, isDarkTheme);
  }

  /// Uses Rust `board-placement` to compute the next non-overlapping anchor Y.
  static double? findNextOpenAnchorYOrNull(
    List<BoardCanvasStroke> existingStrokes, {
    double fallbackY = 120,
    double canvasWidth = 1080,
    double canvasHeight = 720,
  }) {
    final engine = BoardEngineFfi.instance;
    if (!isUsingRust || engine == null) return null;
    final res = engine.findPlacementInViewport(
      existingStrokes.map(strokeToRustJson).toList(growable: false),
      const {'panX': 0.0, 'panY': 0.0, 'zoom': 1.0},
      canvasWidth,
      canvasHeight,
      estimatedH: 220,
    );
    final y = (res['originY'] as num?)?.toDouble();
    if (y == null) return null;
    return y < fallbackY ? fallbackY : y;
  }

  /// Uses Rust `board-handwriting` to synthesize real vector Freehand handwriting strokes
  /// (identical glyph pack `teacher-print-v1` used by Web).
  static List<BoardCanvasStroke>? synthesizeHandwritingOrNull({
    required List<String> lines,
    required double originX,
    required double originY,
    required String colorHex,
    double fontSize = 21,
    double maxWidth = 720,
    String? questionId,
    int seed = 42,
  }) {
    final engine = BoardEngineFfi.instance;
    if (!isUsingRust || engine == null) return null;
    final res = engine.writeHandwritingStyled(
      lines: lines,
      originX: originX,
      originY: originY,
      fontSize: fontSize,
      maxWidth: maxWidth,
      colorHex: colorHex,
      questionId: questionId,
      seed: seed,
    );
    final rawStrokes = (res['strokes'] as List<dynamic>? ?? const []);
    return rawStrokes
        .map((item) => strokeFromRustJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
