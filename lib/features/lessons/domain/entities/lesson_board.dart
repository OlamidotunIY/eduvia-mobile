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
  arrow('arrow'),
  rect('rect'),
  ellipse('ellipse'),
  text('text');

  const BoardStrokeKind(this.apiValue);

  final String apiValue;

  static BoardStrokeKind fromString(String? value) {
    if (value == null || value.isEmpty) return BoardStrokeKind.freehand;
    return BoardStrokeKind.values.firstWhere(
      (kind) => kind.apiValue == value.toLowerCase(),
      orElse: () => BoardStrokeKind.freehand,
    );
  }
}

enum BoardPenStyle {
  ballpoint('ballpoint'),
  pencil('pencil'),
  fountain('fountain'),
  marker('marker'),
  dashed('dashed');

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
    this.fill = false,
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
  final bool fill;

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
    bool? fill,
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
      fill: fill ?? this.fill,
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
    if (fill) 'fill': true,
  };
}

class BoardCanvasState {
  const BoardCanvasState({
    this.strokes = const [],
    this.surfaceStyle = BoardSurfaceStyle.blank,
    this.boardBgColor,
    this.notebookWidthMode = NotebookWidthMode.centered,
    this.notebookPages = 2,
  });

  final List<BoardCanvasStroke> strokes;
  final BoardSurfaceStyle surfaceStyle;
  final String? boardBgColor;
  final NotebookWidthMode notebookWidthMode;
  final int notebookPages;

  BoardCanvasState copyWith({
    List<BoardCanvasStroke>? strokes,
    BoardSurfaceStyle? surfaceStyle,
    String? boardBgColor,
    bool clearBgColor = false,
    NotebookWidthMode? notebookWidthMode,
    int? notebookPages,
  }) {
    return BoardCanvasState(
      strokes: strokes ?? this.strokes,
      surfaceStyle: surfaceStyle ?? this.surfaceStyle,
      boardBgColor: clearBgColor ? null : (boardBgColor ?? this.boardBgColor),
      notebookWidthMode: notebookWidthMode ?? this.notebookWidthMode,
      notebookPages: notebookPages ?? this.notebookPages,
    );
  }

  Map<String, dynamic> toJson() => {
    'strokes': strokes.map((s) => s.toJson()).toList(growable: false),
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
    );
  }
}
