import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class LessonsRepository {
  Future<Either<Failure, List<Lesson>>> listClassroomLessons({
    required String organizationId,
    required String classroomId,
    DateTime? fromDate,
    DateTime? toDate,
  });

  Future<Either<Failure, List<Lesson>>> listOrganizationLessons({
    required String organizationId,
    LessonStatus? status,
    String? teacherId,
    DateTime? fromDate,
    DateTime? toDate,
  });

  Future<Either<Failure, Lesson>> getLesson({
    required String organizationId,
    required String lessonId,
  });

  Future<Either<Failure, Unit>> scheduleLesson({
    required String organizationId,
    required String classroomId,
    required DateTime scheduledAt,
    int? durationMins,
    String? teacherId,
    bool isRecurring = false,
  });

  Future<Either<Failure, Unit>> rescheduleLesson({
    required String organizationId,
    required String lessonId,
    required DateTime scheduledAt,
    int? durationMins,
  });

  Future<Either<Failure, Unit>> startLesson({
    required String organizationId,
    required String lessonId,
  });

  Future<Either<Failure, Unit>> completeLesson({
    required String organizationId,
    required String lessonId,
  });

  Future<Either<Failure, Unit>> cancelLesson({
    required String organizationId,
    required String lessonId,
    required String reason,
  });

  Future<Either<Failure, Unit>> markStudentNoShow({
    required String organizationId,
    required String lessonId,
  });

  Future<Either<Failure, Unit>> markTeacherNoShow({
    required String organizationId,
    required String lessonId,
  });

  Future<Either<Failure, LessonBoard>> getBoardByLesson({
    required String lessonId,
  });

  Future<Either<Failure, Unit>> saveBoardPlan({
    required String organizationId,
    required String boardId,
    required List<String> learningObjectives,
    required List<String> topicsCovered,
    String? teachingNotes,
    String? homeworkDescription,
  });

  Future<Either<Failure, Unit>> completeBoardPlan({
    required String organizationId,
    required String boardId,
  });

  Future<Either<Failure, Unit>> switchBoardMode({
    required String organizationId,
    required String boardId,
    required BoardMode mode,
    String? lessonStatus,
  });

  Future<Either<Failure, Unit>> setBoardLock({
    required String organizationId,
    required String boardId,
    required bool lock,
  });

  Future<Either<Failure, StudentBoardResponse?>> getMyResponse({
    required String boardId,
    required String boardQuestionId,
  });

  Future<Either<Failure, List<StudentBoardResponse>>> listResponses({
    required String boardId,
    required String boardQuestionId,
  });

  Future<Either<Failure, Unit>> submitResponse({
    required String boardId,
    required String boardQuestionId,
    required String responseType,
    String? textContent,
    String? selectedOption,
    String? imageUrl,
  });

  Future<Either<Failure, Unit>> markResponse({
    required String boardId,
    required String boardQuestionId,
    required String responseId,
    required num marksAwarded,
    required num maxMarks,
    String? feedback,
  });

  Future<Either<Failure, List<QuestionBankItem>>> searchQuestionBank({
    required String organizationId,
    String? search,
    List<String>? curriculumNodeIds,
    int take = 100,
  });

  Future<Either<Failure, Unit>> attachBoardQuestion({
    required String organizationId,
    required String boardId,
    required String questionId,
    required num maxMarks,
    String mode = 'classwork',
    bool showOptions = true,
  });

  Future<Either<Failure, Unit>> removeBoardQuestion({
    required String organizationId,
    required String boardId,
    required String boardQuestionId,
  });

  Future<Either<Failure, Unit>> saveCanvasState({
    required String boardId,
    required BoardCanvasState canvasState,
  });

  Future<Either<Failure, Unit>> addBoardSection({
    required String organizationId,
    required String boardId,
    required String type,
    required String content,
    int? position,
    bool isTeacherOnly = false,
  });

  Future<Either<Failure, Unit>> updateBoardSection({
    required String organizationId,
    required String boardId,
    required String sectionId,
    required String content,
  });

  Future<Either<Failure, Unit>> removeBoardSection({
    required String organizationId,
    required String boardId,
    required String sectionId,
  });

  Future<Either<Failure, Unit>> importBoardContent({
    required String organizationId,
    required String targetBoardId,
    required String sourceBoardId,
  });
}
