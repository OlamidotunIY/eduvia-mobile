import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class ClassroomsRepository {
  Future<Either<Failure, List<Classroom>>> listClassrooms({
    required String organizationId,
    String? teacherId,
  });

  Future<Either<Failure, Classroom>> getClassroom({
    required String organizationId,
    required String classroomId,
  });

  Future<Either<Failure, List<ClassroomStudent>>> listClassroomStudents({
    required String organizationId,
    required String classroomId,
  });
}
