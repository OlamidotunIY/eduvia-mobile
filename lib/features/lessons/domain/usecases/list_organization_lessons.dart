import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class ListOrganizationLessons
    implements Usecase<List<Lesson>, ListOrganizationLessonsParams> {
  const ListOrganizationLessons(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, List<Lesson>>> call(
    ListOrganizationLessonsParams params,
  ) {
    return _repository.listOrganizationLessons(
      organizationId: params.organizationId,
      status: params.status,
      teacherId: params.teacherId,
      fromDate: params.fromDate,
      toDate: params.toDate,
    );
  }
}

class ListOrganizationLessonsParams {
  const ListOrganizationLessonsParams({
    required this.organizationId,
    this.status,
    this.teacherId,
    this.fromDate,
    this.toDate,
  });

  final String organizationId;
  final LessonStatus? status;
  final String? teacherId;
  final DateTime? fromDate;
  final DateTime? toDate;
}
