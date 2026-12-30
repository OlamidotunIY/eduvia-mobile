/// Purpose:
///   Remote data source for Student Progress & Curriculum Mastery Graph endpoints.
///
/// Responsibilities:
///   - Fetch a learner's mastery path (`GET /students/:studentId/mastery-graph`).
///   - Fetch org-wide student progress list (`GET /orgs/:orgId/progress/students`).
///   - Submit teacher mastery overrides (`POST /students/:studentId/mastery/:nodeId/override`)
///     using the backend's normalized `0.0..1.0` scale.
///
/// Non-responsibilities:
///   - Does not cache results or make RBAC UI decisions.
///
/// Collaborators:
///   - Uses `ApiClient` for authenticated HTTP requests and `mapDioException`.
library;

import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/progress/domain/entities/student_mastery_node.dart';

class ProgressRemoteDataSource {
  const ProgressRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<StudentMasteryNode>> getStudentMasteryGraph({
    required String studentId,
    String? orgId,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/students/$studentId/mastery-graph',
        queryParameters: {
          if (orgId != null && orgId.isNotEmpty) 'orgId': orgId,
        },
      );
      final rows = response.data ?? const [];
      return rows
          .whereType<Map<String, dynamic>>()
          .map(StudentMasteryNode.fromJson)
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<OrgStudentProgressItem>> getOrgStudentsProgress({
    required String orgId,
    String? search,
    String? masteryTier,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/orgs/$orgId/progress/students',
        queryParameters: {
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (masteryTier != null &&
              masteryTier.isNotEmpty &&
              masteryTier != 'all')
            'masteryTier': masteryTier,
        },
      );
      final students = response.data?['students'];
      if (students is! List) return const [];
      return students
          .whereType<Map<String, dynamic>>()
          .map(OrgStudentProgressItem.fromJson)
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> applyMasteryOverride({
    required String studentId,
    required String nodeId,
    required String orgId,
    required int scorePercent,
  }) async {
    try {
      final normalized = (scorePercent / 100.0).clamp(0.0, 1.0);
      await _client.dio.post<dynamic>(
        '/students/$studentId/mastery/$nodeId/override',
        data: {'score': normalized},
        queryParameters: {'orgId': orgId},
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
