part of 'board_bloc.dart';

@immutable
sealed class BoardEvent {
  const BoardEvent();
}

final class BoardLoadRequested extends BoardEvent {
  const BoardLoadRequested({
    required this.lessonId,
    this.loadStudentResponses = false,
  });

  final String lessonId;
  final bool loadStudentResponses;
}

final class BoardPlanSaved extends BoardEvent {
  const BoardPlanSaved({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.learningObjectives,
    required this.topicsCovered,
    this.teachingNotes,
    this.homeworkDescription,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final List<String> learningObjectives;
  final List<String> topicsCovered;
  final String? teachingNotes;
  final String? homeworkDescription;
}

final class BoardPlanCompleted extends BoardEvent {
  const BoardPlanCompleted({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
}

final class BoardModeSwitched extends BoardEvent {
  const BoardModeSwitched({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.mode,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final BoardMode mode;
}

final class BoardLockToggled extends BoardEvent {
  const BoardLockToggled({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.lock,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final bool lock;
}

final class BoardMyResponsesRequested extends BoardEvent {
  const BoardMyResponsesRequested({required this.board});

  final LessonBoard board;
}

final class BoardQuestionResponsesRequested extends BoardEvent {
  const BoardQuestionResponsesRequested({
    required this.boardId,
    required this.boardQuestionId,
  });

  final String boardId;
  final String boardQuestionId;
}

final class BoardResponseSubmitted extends BoardEvent {
  const BoardResponseSubmitted({
    required this.boardId,
    required this.boardQuestionId,
    required this.responseType,
    this.textContent,
    this.selectedOption,
  });

  final String boardId;
  final String boardQuestionId;
  final String responseType;
  final String? textContent;
  final String? selectedOption;
}

final class BoardResponseMarked extends BoardEvent {
  const BoardResponseMarked({
    required this.boardId,
    required this.boardQuestionId,
    required this.responseId,
    required this.marksAwarded,
    required this.maxMarks,
    this.feedback,
  });

  final String boardId;
  final String boardQuestionId;
  final String responseId;
  final num marksAwarded;
  final num maxMarks;
  final String? feedback;
}
