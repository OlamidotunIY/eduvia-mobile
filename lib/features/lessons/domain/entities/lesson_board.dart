enum BoardMode {
  teach,
  classwork,
  assignment,
  review,
  locked;

  static BoardMode fromString(String value) {
    return switch (value.toLowerCase()) {
      'classwork' => BoardMode.classwork,
      'assignment' => BoardMode.assignment,
      'review' => BoardMode.review,
      'locked' => BoardMode.locked,
      _ => BoardMode.teach,
    };
  }

  String get apiValue => name;

  String get label => switch (this) {
    BoardMode.teach => 'Teach',
    BoardMode.classwork => 'Classwork',
    BoardMode.assignment => 'Assignment',
    BoardMode.review => 'Review',
    BoardMode.locked => 'Locked',
  };
}

class LessonPlan {
  const LessonPlan({
    this.learningObjectives = const [],
    this.topicsCovered = const [],
    this.teachingNotes,
    this.homeworkDescription,
    this.isCompleted = false,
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
  });

  final String id;
  final String lessonId;
  final String orgId;
  final BoardMode mode;
  final bool isLocked;
  final LessonPlan plan;
  final List<BoardSection> sections;
  final List<BoardQuestion> questions;

  List<BoardSection> visibleSections({required bool includeTeacherOnly}) {
    final items = includeTeacherOnly
        ? sections
        : sections.where((section) => !section.isTeacherOnly).toList();
    items.sort((a, b) => a.position.compareTo(b.position));
    return items;
  }
}
