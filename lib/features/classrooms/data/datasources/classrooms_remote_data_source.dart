import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/classrooms/data/models/classroom_model.dart';
import 'package:eduvia_mobile/features/classrooms/data/models/classroom_student_model.dart';

class ClassroomsRemoteDataSource {
  const ClassroomsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<ClassroomModel>> listClassrooms({
    required String organizationId,
    String? teacherId,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/organizations/$organizationId/classrooms',
        queryParameters: teacherId != null ? {'teacherId': teacherId} : null,
      );
      final items = response.data ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(ClassroomModel.fromJson)
          .toList();
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<ClassroomModel> getClassroom({
    required String organizationId,
    required String classroomId,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/organizations/$organizationId/classrooms/$classroomId',
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Classroom details not found.');
      }
      return ClassroomModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<ClassroomStudentModel>> listClassroomStudents({
    required String organizationId,
    required String classroomId,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/organizations/$organizationId/classrooms/$classroomId/students',
      );
      final items = response.data ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(ClassroomStudentModel.fromJson)
          .toList();
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
