import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class ListClassroomLessons
    implements Usecase<List<Lesson>, ListClassroomLessonsParams> {
  const ListClassroomLessons(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, List<Lesson>>> call(
    ListClassroomLessonsParams params,
  ) {
    return _repository.listClassroomLessons(
      organizationId: params.organizationId,
      classroomId: params.classroomId,
      fromDate: params.fromDate,
      toDate: params.toDate,
    );
  }
}

class ListClassroomLessonsParams {
  const ListClassroomLessonsParams({
    required this.organizationId,
    required this.classroomId,
    this.fromDate,
    this.toDate,
  });

  final String organizationId;
  final String classroomId;
  final DateTime? fromDate;
  final DateTime? toDate;
}
