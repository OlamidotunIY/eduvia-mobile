import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:fpdart/fpdart.dart';

class ListClassrooms implements Usecase<List<Classroom>, ListClassroomsParams> {
  const ListClassrooms(this._repository);

  final ClassroomsRepository _repository;

  @override
  Future<Either<Failure, List<Classroom>>> call(ListClassroomsParams params) {
    return _repository.listClassrooms(
      organizationId: params.organizationId,
      teacherId: params.teacherId,
    );
  }
}

class ListClassroomsParams {
  const ListClassroomsParams({required this.organizationId, this.teacherId});

  final String organizationId;
  final String? teacherId;
}
