import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_board_model.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_model.dart';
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
}
