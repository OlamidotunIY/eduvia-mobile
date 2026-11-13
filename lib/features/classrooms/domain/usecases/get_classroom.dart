import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetClassroom implements Usecase<Classroom, GetClassroomParams> {
  const GetClassroom(this._repository);

  final ClassroomsRepository _repository;

  @override
  Future<Either<Failure, Classroom>> call(GetClassroomParams params) {
    return _repository.getClassroom(
      organizationId: params.organizationId,
      classroomId: params.classroomId,
    );
  }
}

class GetClassroomParams {
  const GetClassroomParams({
    required this.organizationId,
    required this.classroomId,
  });

  final String organizationId;
  final String classroomId;
}
