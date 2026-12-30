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
    this.imageUrl,
  });

  final String boardId;
  final String boardQuestionId;
  final String responseType;
  final String? textContent;
  final String? selectedOption;
  final String? imageUrl;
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

final class BoardQuestionBankSearched extends BoardEvent {
  const BoardQuestionBankSearched({
    required this.organizationId,
    this.search,
    this.curriculumNodeIds,
  });

  final String organizationId;
  final String? search;
  final List<String>? curriculumNodeIds;
}

final class BoardQuestionAttached extends BoardEvent {
  const BoardQuestionAttached({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.question,
    required this.maxMarks,
    this.mode = 'classwork',
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final QuestionBankItem question;
  final num maxMarks;
  final String mode;
}

final class BoardQuestionRemoved extends BoardEvent {
  const BoardQuestionRemoved({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.boardQuestionId,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final String boardQuestionId;
}

final class BoardCanvasSaved extends BoardEvent {
  const BoardCanvasSaved({
    required this.boardId,
    required this.canvasState,
  });

  final String boardId;
  final BoardCanvasState canvasState;
}

final class BoardSectionAdded extends BoardEvent {
  const BoardSectionAdded({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.type,
    required this.content,
    this.position,
    this.isTeacherOnly = false,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final String type;
  final String content;
  final int? position;
  final bool isTeacherOnly;
}

final class BoardSectionUpdated extends BoardEvent {
  const BoardSectionUpdated({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.sectionId,
    required this.content,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final String sectionId;
  final String content;
}

final class BoardSectionRemoved extends BoardEvent {
  const BoardSectionRemoved({
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.sectionId,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final String sectionId;
}

final class BoardImportLessonsRequested extends BoardEvent {
  const BoardImportLessonsRequested({
    required this.organizationId,
    required this.classroomId,
  });

  final String organizationId;
  final String classroomId;
}

final class BoardContentImported extends BoardEvent {
  const BoardContentImported({
    required this.organizationId,
    required this.lessonId,
    required this.targetBoardId,
    required this.sourceBoardId,
  });

  final String organizationId;
  final String lessonId;
  final String targetBoardId;
  final String sourceBoardId;
}

final class BoardImportFromLessonRequested extends BoardEvent {
  const BoardImportFromLessonRequested({
    required this.organizationId,
    required this.targetLessonId,
    required this.targetBoardId,
    required this.sourceLessonId,
  });

  final String organizationId;
  final String targetLessonId;
  final String targetBoardId;
  final String sourceLessonId;
}
