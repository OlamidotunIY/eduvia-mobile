/// Purpose:
///   Complete typed `dart:ffi` binding wrapper over every `eduvia_board_*` C ABI symbol
///   exported by `crates/board-ffi` (`libboard_ffi.so`).
///
/// Responsibilities:
///   - Marshal UTF-8 Dart strings safely to/from Rust pointers.
///   - Always release Rust-allocated strings via `eduvia_board_free_string` in `finally`.
///   - Expose the exact same pure-engine capabilities consumed by `eduvia-web` WASM.
///
/// Non-responsibilities:
///   - Contains zero duplicated board algorithms (all logic executes inside Rust).
///   - Contains no Flutter widgets, Canvas painters, or state management.
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi_library.dart';

typedef _FreeStringC = Void Function(Pointer<Utf8>);
typedef _FreeStringDart = void Function(Pointer<Utf8>);
typedef _SchemaVersionC = Uint32 Function();
typedef _SchemaVersionDart = int Function();
typedef _Str0C = Pointer<Utf8> Function();
typedef _Str0Dart = Pointer<Utf8> Function();
typedef _Str1C = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _Str1Dart = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _Str2C = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _Str2Dart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _StrBoolC = Pointer<Utf8> Function(Pointer<Utf8>, Bool);
typedef _StrBoolDart = Pointer<Utf8> Function(Pointer<Utf8>, bool);
typedef _ResolveColorC = Pointer<Utf8> Function(Pointer<Utf8>, Size, Pointer<Utf8>, Bool);
typedef _ResolveColorDart = Pointer<Utf8> Function(Pointer<Utf8>, int, Pointer<Utf8>, bool);
typedef _ClampZoomC = Double Function(Double);
typedef _ClampZoomDart = double Function(double);
typedef _PaginateYC = Double Function(Size, Double, Double);
typedef _PaginateYDart = double Function(int, double, double);
typedef _PlaceVpC = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Double, Double, Double);
typedef _PlaceVpDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, double, double, double);
typedef _ErasePartialC = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Double, Pointer<Utf8>);
typedef _ErasePartialDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, double, Pointer<Utf8>);
typedef _BeautifyC = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Double);
typedef _BeautifyDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, double);
typedef _RecognizeSymC = Pointer<Utf8> Function(Pointer<Utf8>, Size);
typedef _RecognizeSymDart = Pointer<Utf8> Function(Pointer<Utf8>, int);
typedef _ComposeC = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Bool, Uint64);
typedef _ComposeDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, bool, int);
typedef _WriteStyledC = Pointer<Utf8> Function(
  Pointer<Utf8>,
  Double,
  Double,
  Double,
  Double,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Uint64,
  Pointer<Utf8>,
);
typedef _WriteStyledDart = Pointer<Utf8> Function(
  Pointer<Utf8>,
  double,
  double,
  double,
  double,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  int,
  Pointer<Utf8>,
);
typedef _GestureC = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Double);
typedef _GestureDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, double);
typedef _CanWriteC = Bool Function(Pointer<Utf8>, Pointer<Utf8>, Bool);
typedef _CanWriteDart = bool Function(Pointer<Utf8>, Pointer<Utf8>, bool);
typedef _MergeWsC = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>);
typedef _MergeWsDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>);

class BoardEngineFfi {
  BoardEngineFfi._(this._lib) {
    _freeString = _lib.lookupFunction<_FreeStringC, _FreeStringDart>('eduvia_board_free_string');
    _schemaVersion = _lib.lookupFunction<_SchemaVersionC, _SchemaVersionDart>('eduvia_board_schema_version');
    _clampZoom = _lib.lookupFunction<_ClampZoomC, _ClampZoomDart>('eduvia_board_clamp_zoom');
    _paginateY = _lib.lookupFunction<_PaginateYC, _PaginateYDart>('eduvia_board_paginate_classwork_y');
    _resolveColor = _lib.lookupFunction<_ResolveColorC, _ResolveColorDart>('eduvia_board_resolve_color');
    _semanticInks = _lib.lookupFunction<_StrBoolC, _StrBoolDart>('eduvia_board_semantic_inks_json');
    _flattenMath = _lib.lookupFunction<_Str1C, _Str1Dart>('eduvia_board_flatten_math');
    _findPlacement = _lib.lookupFunction<_PlaceVpC, _PlaceVpDart>('eduvia_board_find_placement_in_viewport_json');
    _selectLasso = _lib.lookupFunction<_Str2C, _Str2Dart>('eduvia_board_select_in_lasso_json');
    _erasePartial = _lib.lookupFunction<_ErasePartialC, _ErasePartialDart>('eduvia_board_erase_partial_json');
    _beautify = _lib.lookupFunction<_BeautifyC, _BeautifyDart>('eduvia_board_beautify_handwriting_json');
    _alignLists = _lib.lookupFunction<_Str2C, _Str2Dart>('eduvia_board_align_lists_json');
    _optimizeStroke = _lib.lookupFunction<_Str1C, _Str1Dart>('eduvia_board_optimize_stroke_json');
    _recognizeShape = _lib.lookupFunction<_Str1C, _Str1Dart>('eduvia_board_recognize_shape_json');
    _recognizeSymbol = _lib.lookupFunction<_RecognizeSymC, _RecognizeSymDart>('eduvia_board_recognize_symbol_json');
    _evaluateGesture = _lib.lookupFunction<_GestureC, _GestureDart>('eduvia_board_evaluate_ink_gesture_json');
    _writeStyled = _lib.lookupFunction<_WriteStyledC, _WriteStyledDart>('eduvia_board_write_handwriting_styled_json');
    _composeQuestion = _lib.lookupFunction<_ComposeC, _ComposeDart>('eduvia_board_compose_question_json');
    _composeSolution = _lib.lookupFunction<_ComposeC, _ComposeDart>('eduvia_board_compose_solution_json');
    _canWriteWs = _lib.lookupFunction<_CanWriteC, _CanWriteDart>('eduvia_board_can_write_ws');
    _mergeWs = _lib.lookupFunction<_MergeWsC, _MergeWsDart>('eduvia_board_merge_workspace_json');
    _glyphPackInfo = _lib.lookupFunction<_Str0C, _Str0Dart>('eduvia_board_glyph_pack_info_json');
  }

  static BoardEngineFfi? _instance;
  static bool _resolved = false;

  /// Returns the singleton FFI bindings if `libboard_ffi.so` is available, else `null`.
  static BoardEngineFfi? get instance {
    if (_resolved) return _instance; // Cache lookup result once per process lifetime.
    _resolved = true; // Prevent repeated lookup attempts on unsupported platforms.
    final lib = BoardFfiLibrary.load(); // Attempt loading native shared library.
    if (lib != null) {
      _instance = BoardEngineFfi._(lib); // Bind all C symbols onto the loaded library.
    }
    return _instance; // Return bound instance or null fallback.
  }

  final DynamicLibrary _lib;
  late final _FreeStringDart _freeString;
  late final _SchemaVersionDart _schemaVersion;
  late final _ClampZoomDart _clampZoom;
  late final _PaginateYDart _paginateY;
  late final _ResolveColorDart _resolveColor;
  late final _StrBoolDart _semanticInks;
  late final _Str1Dart _flattenMath;
  late final _PlaceVpDart _findPlacement;
  late final _Str2Dart _selectLasso;
  late final _ErasePartialDart _erasePartial;
  late final _BeautifyDart _beautify;
  late final _Str2Dart _alignLists;
  late final _Str1Dart _optimizeStroke;
  late final _Str1Dart _recognizeShape;
  late final _RecognizeSymDart _recognizeSymbol;
  late final _GestureDart _evaluateGesture;
  late final _WriteStyledDart _writeStyled;
  late final _ComposeDart _composeQuestion;
  late final _ComposeDart _composeSolution;
  late final _CanWriteDart _canWriteWs;
  late final _MergeWsDart _mergeWs;
  late final _Str0Dart _glyphPackInfo;

  String _takeString(Pointer<Utf8> ptr) {
    if (ptr == nullptr) return ''; // Guard null C pointers safely.
    try {
      return ptr.toDartString(); // Copy UTF-8 bytes into managed Dart String.
    } finally {
      _freeString(ptr); // Always free Rust-owned CString to prevent native leaks.
    }
  }

  int schemaVersion() => _schemaVersion();
  double clampZoom(double zoom) => _clampZoom(zoom);
  double paginateClassworkY(int pageIndex, double pageHeight, double topPad) =>
      _paginateY(pageIndex, pageHeight, topPad);

  String resolveColor(String? colorHex, int colorIndex, String surface, bool hostDark) {
    final cPtr = (colorHex ?? '').toNativeUtf8(); // Allocate temporary UTF-8 color string.
    final sPtr = surface.toNativeUtf8(); // Allocate temporary UTF-8 surface identifier.
    try {
      return _takeString(_resolveColor(cPtr, colorIndex, sPtr, hostDark)); // Invoke Rust contrast resolver.
    } finally {
      calloc.free(cPtr); // Free temporary input buffer.
      calloc.free(sPtr); // Free temporary input buffer.
    }
  }

  Map<String, dynamic> semanticInks(String surface, bool hostDark) {
    final sPtr = surface.toNativeUtf8(); // Marshal surface name.
    try {
      return jsonDecode(_takeString(_semanticInks(sPtr, hostDark))) as Map<String, dynamic>; // Decode semantic palette map.
    } finally {
      calloc.free(sPtr); // Free input buffer.
    }
  }

  String flattenMath(String input) {
    final iPtr = input.toNativeUtf8(); // Marshal raw prose/math string.
    try {
      return _takeString(_flattenMath(iPtr)); // Return delimiter-free Unicode text from Rust.
    } finally {
      calloc.free(iPtr); // Free input buffer.
    }
  }

  Map<String, dynamic> findPlacementInViewport(
    List<Map<String, dynamic>> strokes,
    Map<String, dynamic> viewport,
    double canvasW,
    double canvasH, {
    double estimatedH = 260,
  }) {
    final stPtr = jsonEncode(strokes).toNativeUtf8(); // Serialize existing strokes to JSON.
    final vpPtr = jsonEncode(viewport).toNativeUtf8(); // Serialize viewport pan/zoom.
    try {
      final raw = _takeString(_findPlacement(stPtr, vpPtr, canvasW, canvasH, estimatedH)); // Query Rust open-space placement.
      return jsonDecode(raw) as Map<String, dynamic>; // Return {originX, originY, maxWidth, suggestedPanY?}.
    } finally {
      calloc.free(stPtr);
      calloc.free(vpPtr);
    }
  }

  List<String> selectInLasso(List<Map<String, dynamic>> strokes, List<Map<String, dynamic>> polygon) {
    final stPtr = jsonEncode(strokes).toNativeUtf8();
    final pgPtr = jsonEncode(polygon).toNativeUtf8();
    try {
      final decoded = jsonDecode(_takeString(_selectLasso(stPtr, pgPtr))) as List<dynamic>;
      return decoded.map((e) => e.toString()).toList(growable: false);
    } finally {
      calloc.free(stPtr);
      calloc.free(pgPtr);
    }
  }

  Map<String, dynamic> erasePartial(
    Map<String, dynamic> segStart,
    Map<String, dynamic> segEnd,
    double radius,
    List<Map<String, dynamic>> strokes,
  ) {
    final aPtr = jsonEncode(segStart).toNativeUtf8();
    final bPtr = jsonEncode(segEnd).toNativeUtf8();
    final sPtr = jsonEncode(strokes).toNativeUtf8();
    try {
      return jsonDecode(_takeString(_erasePartial(aPtr, bPtr, radius, sPtr))) as Map<String, dynamic>;
    } finally {
      calloc.free(aPtr);
      calloc.free(bPtr);
      calloc.free(sPtr);
    }
  }

  List<Map<String, dynamic>> beautifyHandwriting(
    List<Map<String, dynamic>> strokes, {
    List<String>? targetIds,
    String? surface,
    double blendStrength = 0.65,
  }) {
    final sPtr = jsonEncode(strokes).toNativeUtf8();
    final tPtr = (targetIds != null ? jsonEncode(targetIds) : '').toNativeUtf8();
    final sfPtr = (surface ?? '').toNativeUtf8();
    try {
      final decoded = jsonDecode(_takeString(_beautify(sPtr, tPtr, sfPtr, blendStrength))) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } finally {
      calloc.free(sPtr);
      calloc.free(tPtr);
      calloc.free(sfPtr);
    }
  }

  List<Map<String, dynamic>> alignLists(List<Map<String, dynamic>> strokes, {String? surface}) {
    final sPtr = jsonEncode(strokes).toNativeUtf8();
    final sfPtr = (surface ?? '').toNativeUtf8();
    try {
      final decoded = jsonDecode(_takeString(_alignLists(sPtr, sfPtr))) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } finally {
      calloc.free(sPtr);
      calloc.free(sfPtr);
    }
  }

  Map<String, dynamic> optimizeStroke(Map<String, dynamic> stroke) {
    final sPtr = jsonEncode(stroke).toNativeUtf8();
    try {
      return jsonDecode(_takeString(_optimizeStroke(sPtr))) as Map<String, dynamic>;
    } finally {
      calloc.free(sPtr);
    }
  }

  Map<String, dynamic>? recognizeShape(List<Map<String, dynamic>> points) {
    final pPtr = jsonEncode(points).toNativeUtf8();
    try {
      final decoded = jsonDecode(_takeString(_recognizeShape(pPtr)));
      return decoded is Map<String, dynamic> ? decoded : null;
    } finally {
      calloc.free(pPtr);
    }
  }

  List<Map<String, dynamic>> recognizeSymbol(List<List<Map<String, dynamic>>> strokesPoints, {int topK = 5}) {
    final pPtr = jsonEncode(strokesPoints).toNativeUtf8();
    try {
      final decoded = jsonDecode(_takeString(_recognizeSymbol(pPtr, topK))) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } finally {
      calloc.free(pPtr);
    }
  }

  Map<String, dynamic> evaluateInkGesture(
    Map<String, dynamic> newStroke,
    List<Map<String, dynamic>> existing, {
    Map<String, dynamic>? pending,
    required double nowMs,
  }) {
    final nPtr = jsonEncode(newStroke).toNativeUtf8();
    final ePtr = jsonEncode(existing).toNativeUtf8();
    final pPtr = (pending != null ? jsonEncode(pending) : '').toNativeUtf8();
    try {
      return jsonDecode(_takeString(_evaluateGesture(nPtr, ePtr, pPtr, nowMs))) as Map<String, dynamic>;
    } finally {
      calloc.free(nPtr);
      calloc.free(ePtr);
      calloc.free(pPtr);
    }
  }

  Map<String, dynamic> writeHandwritingStyled({
    required List<String> lines,
    required double originX,
    required double originY,
    required double fontSize,
    required double maxWidth,
    required String colorHex,
    String? questionId,
    String? workspaceKey,
    int seed = 42,
    Map<String, dynamic>? style,
  }) {
    final lPtr = jsonEncode(lines).toNativeUtf8();
    final cPtr = colorHex.toNativeUtf8();
    final qPtr = (questionId ?? '').toNativeUtf8();
    final wPtr = (workspaceKey ?? '').toNativeUtf8();
    final stPtr = (style != null ? jsonEncode(style) : '').toNativeUtf8();
    try {
      final raw = _takeString(_writeStyled(lPtr, originX, originY, fontSize, maxWidth, cPtr, qPtr, wPtr, seed, stPtr));
      return jsonDecode(raw) as Map<String, dynamic>;
    } finally {
      calloc.free(lPtr);
      calloc.free(cPtr);
      calloc.free(qPtr);
      calloc.free(wPtr);
      calloc.free(stPtr);
    }
  }

  Map<String, dynamic> composeQuestion(
    Map<String, dynamic> question,
    List<Map<String, dynamic>> existingStrokes,
    String surface,
    bool hostDark, {
    int seed = 42,
  }) {
    final qPtr = jsonEncode(question).toNativeUtf8();
    final sPtr = jsonEncode(existingStrokes).toNativeUtf8();
    final sfPtr = surface.toNativeUtf8();
    try {
      return jsonDecode(_takeString(_composeQuestion(qPtr, sPtr, sfPtr, hostDark, seed))) as Map<String, dynamic>;
    } finally {
      calloc.free(qPtr);
      calloc.free(sPtr);
      calloc.free(sfPtr);
    }
  }

  Map<String, dynamic> composeSolution(
    Map<String, dynamic> question,
    List<Map<String, dynamic>> existingStrokes,
    String surface,
    bool hostDark, {
    int seed = 42,
  }) {
    final qPtr = jsonEncode(question).toNativeUtf8();
    final sPtr = jsonEncode(existingStrokes).toNativeUtf8();
    final sfPtr = surface.toNativeUtf8();
    try {
      return jsonDecode(_takeString(_composeSolution(qPtr, sPtr, sfPtr, hostDark, seed))) as Map<String, dynamic>;
    } finally {
      calloc.free(qPtr);
      calloc.free(sPtr);
      calloc.free(sfPtr);
    }
  }

  bool canWriteWorkspace(String workspaceKey, String userId, bool isClassManager) {
    final wsPtr = workspaceKey.toNativeUtf8();
    final uPtr = userId.toNativeUtf8();
    try {
      return _canWriteWs(wsPtr, uPtr, isClassManager);
    } finally {
      calloc.free(wsPtr);
      calloc.free(uPtr);
    }
  }

  List<Map<String, dynamic>> mergeWorkspace(
    List<Map<String, dynamic>> existing,
    List<Map<String, dynamic>> nextWorkspaceStrokes,
    String workspaceKey,
  ) {
    final ePtr = jsonEncode(existing).toNativeUtf8();
    final nPtr = jsonEncode(nextWorkspaceStrokes).toNativeUtf8();
    final wsPtr = workspaceKey.toNativeUtf8();
    try {
      final decoded = jsonDecode(_takeString(_mergeWs(ePtr, nPtr, wsPtr))) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } finally {
      calloc.free(ePtr);
      calloc.free(nPtr);
      calloc.free(wsPtr);
    }
  }

  Map<String, dynamic> glyphPackInfo() {
    return jsonDecode(_takeString(_glyphPackInfo())) as Map<String, dynamic>;
  }
}
