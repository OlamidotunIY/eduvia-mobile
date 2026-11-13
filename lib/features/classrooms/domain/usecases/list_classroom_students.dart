import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:fpdart/fpdart.dart';

class ListClassroomStudents
    implements Usecase<List<ClassroomStudent>, ListClassroomStudentsParams> {
  const ListClassroomStudents(this._repository);

  final ClassroomsRepository _repository;

  @override
  Future<Either<Failure, List<ClassroomStudent>>> call(
    ListClassroomStudentsParams params,
  ) {
    return _repository.listClassroomStudents(
      organizationId: params.organizationId,
      classroomId: params.classroomId,
    );
  }
}

class ListClassroomStudentsParams {
  const ListClassroomStudentsParams({
    required this.organizationId,
    required this.classroomId,
  });

  final String organizationId;
  final String classroomId;
}
