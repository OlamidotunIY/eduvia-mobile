import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/lessons/data/datasources/lessons_remote_data_source.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class LessonsRepositoryImpl implements LessonsRepository {
  const LessonsRepositoryImpl(this._remoteDataSource);

  final LessonsRemoteDataSource _remoteDataSource;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return right(await action());
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, List<Lesson>>> listClassroomLessons({
    required String organizationId,
    required String classroomId,
    DateTime? fromDate,
    DateTime? toDate,
  }) => _guard(
    () => _remoteDataSource.listClassroomLessons(
      organizationId: organizationId,
      classroomId: classroomId,
      fromDate: fromDate,
      toDate: toDate,
    ),
  );

  @override
  Future<Either<Failure, List<Lesson>>> listOrganizationLessons({
    required String organizationId,
    LessonStatus? status,
    String? teacherId,
    DateTime? fromDate,
    DateTime? toDate,
  }) => _guard(
    () => _remoteDataSource.listOrganizationLessons(
      organizationId: organizationId,
      status: status,
      teacherId: teacherId,
      fromDate: fromDate,
      toDate: toDate,
    ),
  );

  @override
  Future<Either<Failure, Lesson>> getLesson({
    required String organizationId,
    required String lessonId,
  }) => _guard(
    () => _remoteDataSource.getLesson(
      organizationId: organizationId,
      lessonId: lessonId,
    ),
  );

  @override
  Future<Either<Failure, Unit>> scheduleLesson({
    required String organizationId,
    required String classroomId,
    required DateTime scheduledAt,
    int? durationMins,
    String? teacherId,
    bool isRecurring = false,
  }) => _guard(() async {
    await _remoteDataSource.scheduleLesson(
      organizationId: organizationId,
      classroomId: classroomId,
      scheduledAt: scheduledAt,
      durationMins: durationMins,
      teacherId: teacherId,
      isRecurring: isRecurring,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> rescheduleLesson({
    required String organizationId,
    required String lessonId,
    required DateTime scheduledAt,
    int? durationMins,
  }) => _guard(() async {
    await _remoteDataSource.rescheduleLesson(
      organizationId: organizationId,
      lessonId: lessonId,
      scheduledAt: scheduledAt,
      durationMins: durationMins,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> startLesson({
    required String organizationId,
    required String lessonId,
  }) => _guard(() async {
    await _remoteDataSource.startLesson(
      organizationId: organizationId,
      lessonId: lessonId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> completeLesson({
    required String organizationId,
    required String lessonId,
  }) => _guard(() async {
    await _remoteDataSource.completeLesson(
      organizationId: organizationId,
      lessonId: lessonId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> cancelLesson({
    required String organizationId,
    required String lessonId,
    required String reason,
  }) => _guard(() async {
    await _remoteDataSource.cancelLesson(
      organizationId: organizationId,
      lessonId: lessonId,
      reason: reason,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> markStudentNoShow({
    required String organizationId,
    required String lessonId,
  }) => _guard(() async {
    await _remoteDataSource.markStudentNoShow(
      organizationId: organizationId,
      lessonId: lessonId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> markTeacherNoShow({
    required String organizationId,
    required String lessonId,
  }) => _guard(() async {
    await _remoteDataSource.markTeacherNoShow(
      organizationId: organizationId,
      lessonId: lessonId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, LessonBoard>> getBoardByLesson({
    required String lessonId,
  }) => _guard(() => _remoteDataSource.getBoardByLesson(lessonId: lessonId));

  @override
  Future<Either<Failure, Unit>> saveBoardPlan({
    required String organizationId,
    required String boardId,
    required List<String> learningObjectives,
    required List<String> topicsCovered,
    String? teachingNotes,
    String? homeworkDescription,
  }) => _guard(() async {
    await _remoteDataSource.saveBoardPlan(
      organizationId: organizationId,
      boardId: boardId,
      learningObjectives: learningObjectives,
      topicsCovered: topicsCovered,
      teachingNotes: teachingNotes,
      homeworkDescription: homeworkDescription,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> completeBoardPlan({
    required String organizationId,
    required String boardId,
  }) => _guard(() async {
    await _remoteDataSource.completeBoardPlan(
      organizationId: organizationId,
      boardId: boardId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> switchBoardMode({
    required String organizationId,
    required String boardId,
    required BoardMode mode,
    String? lessonStatus,
  }) => _guard(() async {
    await _remoteDataSource.switchBoardMode(
      organizationId: organizationId,
      boardId: boardId,
      mode: mode,
      lessonStatus: lessonStatus,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> setBoardLock({
    required String organizationId,
    required String boardId,
    required bool lock,
  }) => _guard(() async {
    await _remoteDataSource.setBoardLock(
      organizationId: organizationId,
      boardId: boardId,
      lock: lock,
    );
    return unit;
  });

  @override
  Future<Either<Failure, StudentBoardResponse?>> getMyResponse({
    required String boardId,
    required String boardQuestionId,
  }) => _guard(
    () => _remoteDataSource.getMyResponse(
      boardId: boardId,
      boardQuestionId: boardQuestionId,
    ),
  );

  @override
  Future<Either<Failure, List<StudentBoardResponse>>> listResponses({
    required String boardId,
    required String boardQuestionId,
  }) => _guard(
    () => _remoteDataSource.listResponses(
      boardId: boardId,
      boardQuestionId: boardQuestionId,
    ),
  );

  @override
  Future<Either<Failure, Unit>> submitResponse({
    required String boardId,
    required String boardQuestionId,
    required String responseType,
    String? textContent,
    String? selectedOption,
    String? imageUrl,
  }) => _guard(() async {
    await _remoteDataSource.submitResponse(
      boardId: boardId,
      boardQuestionId: boardQuestionId,
      responseType: responseType,
      textContent: textContent,
      selectedOption: selectedOption,
      imageUrl: imageUrl,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> markResponse({
    required String boardId,
    required String boardQuestionId,
    required String responseId,
    required num marksAwarded,
    required num maxMarks,
    String? feedback,
  }) => _guard(() async {
    await _remoteDataSource.markResponse(
      boardId: boardId,
      boardQuestionId: boardQuestionId,
      responseId: responseId,
      marksAwarded: marksAwarded,
      maxMarks: maxMarks,
      feedback: feedback,
    );
    return unit;
  });

  @override
  Future<Either<Failure, List<QuestionBankItem>>> searchQuestionBank({
    required String organizationId,
    String? search,
    List<String>? curriculumNodeIds,
    int take = 100,
  }) => _guard(
    () => _remoteDataSource.searchQuestionBank(
      organizationId: organizationId,
      search: search,
      curriculumNodeIds: curriculumNodeIds,
      take: take,
    ),
  );

  @override
  Future<Either<Failure, Unit>> attachBoardQuestion({
    required String organizationId,
    required String boardId,
    required String questionId,
    required num maxMarks,
    String mode = 'classwork',
    bool showOptions = true,
  }) => _guard(() async {
    await _remoteDataSource.attachBoardQuestion(
      organizationId: organizationId,
      boardId: boardId,
      questionId: questionId,
      maxMarks: maxMarks,
      mode: mode,
      showOptions: showOptions,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> removeBoardQuestion({
    required String organizationId,
    required String boardId,
    required String boardQuestionId,
  }) => _guard(() async {
    await _remoteDataSource.removeBoardQuestion(
      organizationId: organizationId,
      boardId: boardId,
      boardQuestionId: boardQuestionId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> saveCanvasState({
    required String boardId,
    required BoardCanvasState canvasState,
  }) => _guard(() async {
    await _remoteDataSource.saveCanvasState(
      boardId: boardId,
      canvasState: canvasState,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> addBoardSection({
    required String organizationId,
    required String boardId,
    required String type,
    required String content,
    int? position,
    bool isTeacherOnly = false,
  }) => _guard(() async {
    await _remoteDataSource.addBoardSection(
      organizationId: organizationId,
      boardId: boardId,
      type: type,
      content: content,
      position: position,
      isTeacherOnly: isTeacherOnly,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> updateBoardSection({
    required String organizationId,
    required String boardId,
    required String sectionId,
    required String content,
  }) => _guard(() async {
    await _remoteDataSource.updateBoardSection(
      organizationId: organizationId,
      boardId: boardId,
      sectionId: sectionId,
      content: content,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> removeBoardSection({
    required String organizationId,
    required String boardId,
    required String sectionId,
  }) => _guard(() async {
    await _remoteDataSource.removeBoardSection(
      organizationId: organizationId,
      boardId: boardId,
      sectionId: sectionId,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> importBoardContent({
    required String organizationId,
    required String targetBoardId,
    required String sourceBoardId,
  }) => _guard(() async {
    await _remoteDataSource.importBoardContent(
      organizationId: organizationId,
      targetBoardId: targetBoardId,
      sourceBoardId: sourceBoardId,
    );
    return unit;
  });
}
