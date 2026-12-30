import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_board_model.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_model.dart';
import 'package:eduvia_mobile/features/lessons/data/models/question_bank_item_model.dart';
import 'package:eduvia_mobile/features/lessons/data/models/student_board_response_model.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';

class LessonsRemoteDataSource {
  const LessonsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<LessonModel>> listClassroomLessons({
    required String organizationId,
    required String classroomId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/organizations/$organizationId/classrooms/$classroomId/lessons',
        queryParameters: {
          if (fromDate != null)
            'fromDate': fromDate.toUtc().toIso8601String(),
          if (toDate != null) 'toDate': toDate.toUtc().toIso8601String(),
        },
      );
      final items = response.data ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(LessonModel.fromJson)
          .toList();
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<LessonModel>> listOrganizationLessons({
    required String organizationId,
    LessonStatus? status,
    String? teacherId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/organizations/$organizationId/lessons',
        queryParameters: {
          if (status != null) 'status': status.name.toUpperCase(),
          'teacherId': ?teacherId,
          if (fromDate != null) 'fromDate': fromDate.toUtc().toIso8601String(),
          if (toDate != null) 'toDate': toDate.toUtc().toIso8601String(),
        },
      );
      final items = response.data ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(LessonModel.fromJson)
          .toList();
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<LessonModel> getLesson({
    required String organizationId,
    required String lessonId,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/organizations/$organizationId/lessons/$lessonId',
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Lesson details not found.');
      }
      return LessonModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> scheduleLesson({
    required String organizationId,
    required String classroomId,
    required DateTime scheduledAt,
    int? durationMins,
    String? teacherId,
    bool isRecurring = false,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/classrooms/$classroomId/schedule-lesson',
        data: {
          'scheduledAt': scheduledAt.toUtc().toIso8601String(),
          'durationMins': ?durationMins,
          'teacherId': ?teacherId,
          'isRecurring': isRecurring,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> rescheduleLesson({
    required String organizationId,
    required String lessonId,
    required DateTime scheduledAt,
    int? durationMins,
  }) async {
    try {
      await _client.dio.patch<void>(
        '/organizations/$organizationId/lessons/$lessonId/reschedule',
        data: {
          'scheduledAt': scheduledAt.toUtc().toIso8601String(),
          'durationMins': ?durationMins,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> startLesson({
    required String organizationId,
    required String lessonId,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/lessons/$lessonId/start',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> completeLesson({
    required String organizationId,
    required String lessonId,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/lessons/$lessonId/complete',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> cancelLesson({
    required String organizationId,
    required String lessonId,
    required String reason,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/lessons/$lessonId/cancel',
        data: {'reason': reason},
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> markStudentNoShow({
    required String organizationId,
    required String lessonId,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/lessons/$lessonId/student-no-show',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> markTeacherNoShow({
    required String organizationId,
    required String lessonId,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/lessons/$lessonId/teacher-no-show',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<LessonBoardModel> getBoardByLesson({required String lessonId}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/boards/lessons/$lessonId',
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Learning board not found for lesson.');
      }
      return LessonBoardModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> saveBoardPlan({
    required String organizationId,
    required String boardId,
    required List<String> learningObjectives,
    required List<String> topicsCovered,
    String? teachingNotes,
    String? homeworkDescription,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$boardId/plan',
        data: {
          'learningObjectives': learningObjectives,
          'topicsCovered': topicsCovered,
          'teachingNotes': teachingNotes,
          'homeworkDescription': homeworkDescription,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> completeBoardPlan({
    required String organizationId,
    required String boardId,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$boardId/plan/complete',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> switchBoardMode({
    required String organizationId,
    required String boardId,
    required BoardMode mode,
    String? lessonStatus,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$boardId/mode',
        data: {
          'mode': mode.apiValue,
          'lessonStatus': ?lessonStatus,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> setBoardLock({
    required String organizationId,
    required String boardId,
    required bool lock,
  }) async {
    try {
      final action = lock ? 'lock' : 'unlock';
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$boardId/$action',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<StudentBoardResponseModel?> getMyResponse({
    required String boardId,
    required String boardQuestionId,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/boards/$boardId/questions/$boardQuestionId/responses/me',
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return StudentBoardResponseModel.fromJson(data);
      }
      return null;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw mapDioException(error);
    }
  }

  Future<List<StudentBoardResponseModel>> listResponses({
    required String boardId,
    required String boardQuestionId,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/boards/$boardId/questions/$boardQuestionId/responses',
      );
      final items = response.data ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(StudentBoardResponseModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> submitResponse({
    required String boardId,
    required String boardQuestionId,
    required String responseType,
    String? textContent,
    String? selectedOption,
    String? imageUrl,
  }) async {
    try {
      await _client.dio.post<void>(
        '/boards/$boardId/questions/$boardQuestionId/responses',
        data: {
          'responseType': responseType,
          'textContent': ?textContent,
          'selectedOption': ?selectedOption,
          'imageUrl': ?imageUrl,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> markResponse({
    required String boardId,
    required String boardQuestionId,
    required String responseId,
    required num marksAwarded,
    required num maxMarks,
    String? feedback,
  }) async {
    try {
      await _client.dio.post<void>(
        '/boards/$boardId/questions/$boardQuestionId/responses/$responseId/mark',
        data: {
          'marksAwarded': marksAwarded,
          'maxMarks': maxMarks,
          if (feedback != null && feedback.isNotEmpty) 'feedback': feedback,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<QuestionBankItemModel>> searchQuestionBank({
    required String organizationId,
    String? search,
    List<String>? curriculumNodeIds,
    int take = 100,
    int skip = 0,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/questions',
        queryParameters: {
          'orgId': organizationId,
          'take': take,
          if (skip > 0) 'skip': skip,
          if (curriculumNodeIds != null && curriculumNodeIds.isNotEmpty)
            'curriculumNodeIds': curriculumNodeIds.join(','),
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
        options: Options(headers: {'x-organization-id': organizationId}),
      );
      final items = response.data?['items'] as List<dynamic>? ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(QuestionBankItemModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> attachBoardQuestion({
    required String organizationId,
    required String boardId,
    required String questionId,
    required num maxMarks,
    String mode = 'classwork',
    bool showOptions = true,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$boardId/questions',
        data: {
          'questionId': questionId,
          'maxMarks': maxMarks,
          'mode': mode,
          'showOptions': showOptions,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> removeBoardQuestion({
    required String organizationId,
    required String boardId,
    required String boardQuestionId,
  }) async {
    try {
      await _client.dio.delete<void>(
        '/organizations/$organizationId/boards/$boardId/questions/$boardQuestionId',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> saveCanvasState({
    required String boardId,
    required BoardCanvasState canvasState,
  }) async {
    try {
      await _client.dio.patch<void>(
        '/boards/$boardId/canvas',
        data: canvasState.toJson(),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> addBoardSection({
    required String organizationId,
    required String boardId,
    required String type,
    required String content,
    int? position,
    bool isTeacherOnly = false,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$boardId/sections',
        data: {
          'type': type,
          'content': content,
          'position': ?position,
          'isTeacherOnly': isTeacherOnly,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> updateBoardSection({
    required String organizationId,
    required String boardId,
    required String sectionId,
    required String content,
  }) async {
    try {
      await _client.dio.patch<void>(
        '/organizations/$organizationId/boards/$boardId/sections/$sectionId',
        data: {'content': content},
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> removeBoardSection({
    required String organizationId,
    required String boardId,
    required String sectionId,
  }) async {
    try {
      await _client.dio.delete<void>(
        '/organizations/$organizationId/boards/$boardId/sections/$sectionId',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> importBoardContent({
    required String organizationId,
    required String targetBoardId,
    required String sourceBoardId,
  }) async {
    try {
      await _client.dio.post<void>(
        '/organizations/$organizationId/boards/$targetBoardId/import',
        data: {'sourceBoardId': sourceBoardId},
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
