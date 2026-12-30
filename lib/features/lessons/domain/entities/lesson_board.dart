enum BoardMode {
  teach('teach', 'Teach'),
  classwork('classwork', 'Classwork'),
  assignment('assignment', 'Assignment'),
  review('review', 'Review'),
  locked('locked', 'Locked');

  const BoardMode(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static BoardMode fromString(String value) {
    return BoardMode.values.firstWhere(
      (mode) => mode.apiValue == value.toLowerCase(),
      orElse: () => BoardMode.teach,
    );
  }

  static List<BoardMode> allowedTransitions(BoardMode current) {
    switch (current) {
      case BoardMode.teach:
        return const [
          BoardMode.classwork,
          BoardMode.assignment,
          BoardMode.review,
          BoardMode.locked,
        ];
      case BoardMode.classwork:
        return const [
          BoardMode.teach,
          BoardMode.assignment,
          BoardMode.review,
          BoardMode.locked,
        ];
      case BoardMode.assignment:
        return const [
          BoardMode.teach,
          BoardMode.classwork,
          BoardMode.review,
          BoardMode.locked,
        ];
      case BoardMode.review:
        return const [
          BoardMode.teach,
          BoardMode.classwork,
          BoardMode.assignment,
          BoardMode.locked,
        ];
      case BoardMode.locked:
        return const [
          BoardMode.teach,
          BoardMode.classwork,
          BoardMode.assignment,
          BoardMode.review,
        ];
    }
  }
}

enum BoardSurfaceStyle {
  blank('blank'),
  notebook('notebook'),
  whiteboard('whiteboard'),
  blackboard('blackboard'),
  grid('grid');

  const BoardSurfaceStyle(this.apiValue);

  final String apiValue;

  bool get isNotebook => this == BoardSurfaceStyle.notebook;

  static BoardSurfaceStyle fromString(String? value) {
    if (value == null || value.isEmpty) return BoardSurfaceStyle.blank;
    return BoardSurfaceStyle.values.firstWhere(
      (style) => style.apiValue == value.toLowerCase(),
      orElse: () => BoardSurfaceStyle.blank,
    );
  }
}

enum NotebookWidthMode {
  centered('centered'),
  full('full');

  const NotebookWidthMode(this.apiValue);

  final String apiValue;

  static NotebookWidthMode fromString(String? value) {
    return value?.toLowerCase() == 'full'
        ? NotebookWidthMode.full
        : NotebookWidthMode.centered;
  }
}

enum BoardStrokeKind {
  freehand('freehand'),
  line('line'),
  dashedLine('dashedLine'),
  arrow('arrow'),
  doubleArrow('doubleArrow'),
  rect('rect'),
  roundedRect('roundedRect'),
  ellipse('ellipse'),
  triangle('triangle'),
  rightTriangle('rightTriangle'),
  diamond('diamond'),
  pentagon('pentagon'),
  hexagon('hexagon'),
  star('star'),
  axes('axes'),
  symbol('symbol'),
  text('text');

  const BoardStrokeKind(this.apiValue);

  final String apiValue;

  static BoardStrokeKind fromString(String? value) {
    if (value == null || value.isEmpty) return BoardStrokeKind.freehand;
    final lower = value.toLowerCase();
    return BoardStrokeKind.values.firstWhere(
      (kind) => kind.apiValue.toLowerCase() == lower,
      orElse: () => BoardStrokeKind.freehand,
    );
  }
}

enum BoardPenStyle {
  ballpoint('ballpoint'),
  pencil('pencil'),
  fountain('fountain'),
  marker('marker'),
  dashed('dashed'),
  handwriting('handwriting');

  const BoardPenStyle(this.apiValue);

  final String apiValue;

  static BoardPenStyle fromString(String? value) {
    if (value == null || value.isEmpty) return BoardPenStyle.ballpoint;
    return BoardPenStyle.values.firstWhere(
      (style) => style.apiValue == value.toLowerCase(),
      orElse: () => BoardPenStyle.ballpoint,
    );
  }
}

enum BoardDockToolId {
  select,
  lasso,
  pan,
  pen,
  pencil,
  fountain,
  highlighter,
  laser,
  eraser,
  line,
  arrow,
  rect,
  ellipse,
  triangle,
  rightTriangle,
  text,
}

enum BoardEraserMode { partial, stroke }

class BoardCanvasPoint {
  const BoardCanvasPoint({required this.x, required this.y, this.p});

  final double x;
  final double y;
  final double? p;

  Map<String, dynamic> toJson() => {
    'x': double.parse(x.toStringAsFixed(2)),
    'y': double.parse(y.toStringAsFixed(2)),
    if (p != null) 'p': double.parse(p!.toStringAsFixed(3)),
  };
}

class BoardDiagramMeta {
  const BoardDiagramMeta({
    required this.diagramType,
    this.contextId,
    this.rightAngleVertexIndex = 1,
    this.angleSymbols = const ['θ', 'φ'],
    this.variables = const {},
    this.defaultUnit = 'cm',
    this.showLabels = true,
    this.showTrigRoles = true,
  });

  final String diagramType;
  final String? contextId;
  final int rightAngleVertexIndex;
  final List<String> angleSymbols;
  final Map<String, String> variables;
  final String defaultUnit;
  final bool showLabels;
  final bool showTrigRoles;

  factory BoardDiagramMeta.fromJson(Map<String, dynamic> json) {
    final rawVars = json['variables'];
    final vars = <String, String>{};
    if (rawVars is Map) {
      rawVars.forEach((k, v) {
        if (k != null && v != null) vars[k.toString()] = v.toString();
      });
    }
    final rawSyms = json['angleSymbols'];
    final syms = rawSyms is List
        ? rawSyms.map((e) => e.toString()).toList(growable: false)
        : const ['θ', 'φ'];

    return BoardDiagramMeta(
      diagramType: json['diagramType']?.toString() ?? 'rightTriangle',
      contextId: json['contextId']?.toString(),
      rightAngleVertexIndex:
          (json['rightAngleVertexIndex'] as num?)?.toInt() ?? 1,
      angleSymbols: syms.length >= 2 ? syms : const ['θ', 'φ'],
      variables: vars,
      defaultUnit: json['defaultUnit']?.toString() ?? 'cm',
      showLabels: json['showLabels'] != false,
      showTrigRoles: json['showTrigRoles'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
    'diagramType': diagramType,
    if (contextId != null) 'contextId': contextId,
    'rightAngleVertexIndex': rightAngleVertexIndex,
    'angleSymbols': angleSymbols,
    'variables': variables,
    'defaultUnit': defaultUnit,
    'showLabels': showLabels,
    'showTrigRoles': showTrigRoles,
  };
}

class BoardCanvasStroke {
  const BoardCanvasStroke({
    required this.id,
    required this.points,
    required this.colorIndex,
    this.colorHex,
    required this.strokeWidth,
    this.isHighlighter = false,
    this.kind = BoardStrokeKind.freehand,
    this.penStyle = BoardPenStyle.ballpoint,
    this.text,
    this.symbol,
    this.fill = false,
    this.diagramMeta,
    this.workspaceKey,
    this.questionId,
    this.revealAtMs,
  });

  final String id;
  final List<BoardCanvasPoint> points;
  final int colorIndex;
  final String? colorHex;
  final double strokeWidth;
  final bool isHighlighter;
  final BoardStrokeKind kind;
  final BoardPenStyle penStyle;
  final String? text;
  final String? symbol;
  final bool fill;
  final BoardDiagramMeta? diagramMeta;
  final String? workspaceKey;
  final String? questionId;
  final int? revealAtMs;

  BoardCanvasStroke copyWith({
    String? id,
    List<BoardCanvasPoint>? points,
    int? colorIndex,
    String? colorHex,
    double? strokeWidth,
    bool? isHighlighter,
    BoardStrokeKind? kind,
    BoardPenStyle? penStyle,
    String? text,
    String? symbol,
    bool? fill,
    BoardDiagramMeta? diagramMeta,
    String? workspaceKey,
    String? questionId,
    int? revealAtMs,
  }) {
    return BoardCanvasStroke(
      id: id ?? this.id,
      points: points ?? this.points,
      colorIndex: colorIndex ?? this.colorIndex,
      colorHex: colorHex ?? this.colorHex,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      isHighlighter: isHighlighter ?? this.isHighlighter,
      kind: kind ?? this.kind,
      penStyle: penStyle ?? this.penStyle,
      text: text ?? this.text,
      symbol: symbol ?? this.symbol,
      fill: fill ?? this.fill,
      diagramMeta: diagramMeta ?? this.diagramMeta,
      workspaceKey: workspaceKey ?? this.workspaceKey,
      questionId: questionId ?? this.questionId,
      revealAtMs: revealAtMs ?? this.revealAtMs,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'points': points.map((pt) => pt.toJson()).toList(growable: false),
    'colorIndex': colorIndex,
    if (colorHex != null) 'color': colorHex,
    'strokeWidth': strokeWidth,
    if (isHighlighter) 'isHighlighter': true,
    'kind': kind.apiValue,
    'penStyle': penStyle.apiValue,
    if (text != null) 'text': text,
    if (symbol != null) 'symbol': symbol,
    if (fill) 'fill': true,
    if (diagramMeta != null) 'diagramMeta': diagramMeta!.toJson(),
    if (workspaceKey != null) 'workspaceKey': workspaceKey,
    if (questionId != null) 'questionId': questionId,
    if (revealAtMs != null) 'revealAtMs': revealAtMs,
  };
}

class BoardMediaObject {
  const BoardMediaObject({
    required this.id,
    required this.mediaKind,
    required this.url,
    required this.filename,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.pinned = false,
    this.createdAt,
  });

  final String id;
  final String mediaKind; // 'image' | 'pdf'
  final String url;
  final String filename;
  final double x;
  final double y;
  final double width;
  final double height;
  final bool pinned;
  final String? createdAt;

  bool get isPdf => mediaKind == 'pdf';

  BoardMediaObject copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    bool? pinned,
  }) {
    return BoardMediaObject(
      id: id,
      mediaKind: mediaKind,
      url: url,
      filename: filename,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt,
    );
  }

  factory BoardMediaObject.fromJson(Map<String, dynamic> json) {
    final pos = json['position'] as Map?;
    final dims = json['dimensions'] as Map?;
    return BoardMediaObject(
      id: json['id']?.toString() ?? '',
      mediaKind: json['mediaKind']?.toString() == 'pdf' ? 'pdf' : 'image',
      url: json['url']?.toString() ?? '',
      filename: json['filename']?.toString() ?? 'Attachment',
      pinned: json['pinned'] == true,
      x: (pos?['x'] as num?)?.toDouble() ?? 80,
      y: (pos?['y'] as num?)?.toDouble() ?? 80,
      width: (dims?['width'] as num?)?.toDouble() ?? 420,
      height: (dims?['height'] as num?)?.toDouble() ?? 560,
      createdAt: json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'media',
    'mediaKind': mediaKind,
    'url': url,
    'filename': filename,
    'pinned': pinned,
    'position': {'x': x, 'y': y},
    'dimensions': {'width': width, 'height': height},
    'createdAt': createdAt ?? DateTime.now().toIso8601String(),
  };
}

class BoardCanvasState {
  const BoardCanvasState({
    this.strokes = const [],
    this.objects = const [],
    this.preservedRawObjects = const [],
    this.surfaceStyle = BoardSurfaceStyle.blank,
    this.boardBgColor,
    this.notebookWidthMode = NotebookWidthMode.centered,
    this.notebookPages = 2,
  });

  final List<BoardCanvasStroke> strokes;

  /// World-space media objects (`pdf` / `image`) matching Web's `MediaObject`.
  final List<BoardMediaObject> objects;

  /// Unmodeled Web objects (`graph`, `code_runner`, `math_expression`, `text`)
  /// preserved verbatim so Mobile saves never wipe them on the server.
  final List<Map<String, dynamic>> preservedRawObjects;

  final BoardSurfaceStyle surfaceStyle;
  final String? boardBgColor;
  final NotebookWidthMode notebookWidthMode;
  final int notebookPages;

  BoardCanvasState copyWith({
    List<BoardCanvasStroke>? strokes,
    List<BoardMediaObject>? objects,
    List<Map<String, dynamic>>? preservedRawObjects,
    BoardSurfaceStyle? surfaceStyle,
    String? boardBgColor,
    bool clearBgColor = false,
    NotebookWidthMode? notebookWidthMode,
    int? notebookPages,
  }) {
    return BoardCanvasState(
      strokes: strokes ?? this.strokes,
      objects: objects ?? this.objects,
      preservedRawObjects: preservedRawObjects ?? this.preservedRawObjects,
      surfaceStyle: surfaceStyle ?? this.surfaceStyle,
      boardBgColor: clearBgColor ? null : (boardBgColor ?? this.boardBgColor),
      notebookWidthMode: notebookWidthMode ?? this.notebookWidthMode,
      notebookPages: notebookPages ?? this.notebookPages,
    );
  }

  Map<String, dynamic> toJson() => {
    'strokes': strokes.map((s) => s.toJson()).toList(growable: false),
    'objects': [
      ...preservedRawObjects,
      ...objects.map((o) => o.toJson()),
    ],
    'surfaceStyle': surfaceStyle.apiValue,
    if (boardBgColor != null) 'boardBgColor': boardBgColor,
    'notebookWidthMode': notebookWidthMode.apiValue,
    'notebookPages': notebookPages,
  };
}

class LessonPlan {
  const LessonPlan({
    required this.learningObjectives,
    required this.topicsCovered,
    this.teachingNotes,
    this.homeworkDescription,
    required this.isCompleted,
  });

  final List<String> learningObjectives;
  final List<String> topicsCovered;
  final String? teachingNotes;
  final String? homeworkDescription;
  final bool isCompleted;
}

class BoardSection {
  const BoardSection({
    required this.id,
    required this.boardId,
    required this.type,
    required this.content,
    required this.position,
    required this.createdBy,
    required this.isTeacherOnly,
  });

  final String id;
  final String boardId;
  final String type;
  final String content;
  final int position;
  final String createdBy;
  final bool isTeacherOnly;
}

class BoardQuestionOption {
  const BoardQuestionOption({
    required this.id,
    required this.label,
    required this.text,
    this.isCorrect = false,
  });

  final String id;
  final String label;
  final String text;
  final bool isCorrect;
}

class BoardQuestionDetail {
  const BoardQuestionDetail({
    required this.id,
    required this.type,
    required this.stem,
    this.subject,
    this.topic,
    this.options = const [],
    this.explanation,
  });

  final String id;
  final String type;
  final String stem;
  final String? subject;
  final String? topic;
  final List<BoardQuestionOption> options;
  final String? explanation;
}

class BoardQuestion {
  const BoardQuestion({
    required this.id,
    required this.boardId,
    required this.questionId,
    required this.position,
    required this.mode,
    required this.assignedAt,
    this.dueAt,
    required this.showOptions,
    required this.maxMarks,
    this.question,
  });

  final String id;
  final String boardId;
  final String questionId;
  final int position;
  final String mode;
  final DateTime assignedAt;
  final DateTime? dueAt;
  final bool showOptions;
  final num maxMarks;
  final BoardQuestionDetail? question;
}

class BoardPermissions {
  const BoardPermissions({
    required this.canManageBoard,
    required this.canWriteTeach,
    required this.isStudent,
  });

  final bool canManageBoard;
  final bool canWriteTeach;
  final bool isStudent;
}

class LessonBoard {
  const LessonBoard({
    required this.id,
    required this.lessonId,
    required this.orgId,
    required this.mode,
    required this.isLocked,
    required this.plan,
    required this.sections,
    required this.questions,
    this.canvasState,
    this.permissions,
  });

  final String id;
  final String lessonId;
  final String orgId;
  final BoardMode mode;
  final bool isLocked;
  final LessonPlan plan;
  final List<BoardSection> sections;
  final List<BoardQuestion> questions;
  final BoardCanvasState? canvasState;
  final BoardPermissions? permissions;

  List<BoardSection> visibleSections({required bool includeTeacherOnly}) {
    final items = includeTeacherOnly
        ? List<BoardSection>.from(sections)
        : sections.where((section) => !section.isTeacherOnly).toList();
    items.sort((a, b) => a.position.compareTo(b.position));
    return items;
  }

  LessonBoard copyWith({
    String? id,
    String? lessonId,
    String? orgId,
    BoardMode? mode,
    bool? isLocked,
    LessonPlan? plan,
    List<BoardSection>? sections,
    List<BoardQuestion>? questions,
    BoardCanvasState? canvasState,
    BoardPermissions? permissions,
  }) {
    return LessonBoard(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      orgId: orgId ?? this.orgId,
      mode: mode ?? this.mode,
      isLocked: isLocked ?? this.isLocked,
      plan: plan ?? this.plan,
      sections: sections ?? this.sections,
      questions: questions ?? this.questions,
      canvasState: canvasState ?? this.canvasState,
      permissions: permissions ?? this.permissions,
    );
  }
}
