import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/classrooms/data/datasources/classrooms_remote_data_source.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:fpdart/fpdart.dart';

class ClassroomsRepositoryImpl implements ClassroomsRepository {
  const ClassroomsRepositoryImpl(this._remoteDataSource);

  final ClassroomsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Classroom>>> listClassrooms({
    required String organizationId,
    String? teacherId,
  }) async {
    try {
      final items = await _remoteDataSource.listClassrooms(
        organizationId: organizationId,
        teacherId: teacherId,
      );
      return right(items);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Classroom>> getClassroom({
    required String organizationId,
    required String classroomId,
  }) async {
    try {
      final item = await _remoteDataSource.getClassroom(
        organizationId: organizationId,
        classroomId: classroomId,
      );
      return right(item);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, List<ClassroomStudent>>> listClassroomStudents({
    required String organizationId,
    required String classroomId,
  }) async {
    try {
      final students = await _remoteDataSource.listClassroomStudents(
        organizationId: organizationId,
        classroomId: classroomId,
      );
      return right(students);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }
}
