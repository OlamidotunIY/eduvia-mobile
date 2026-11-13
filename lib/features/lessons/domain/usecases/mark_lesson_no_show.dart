import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class MarkLessonNoShow implements Usecase<Unit, MarkLessonNoShowParams> {
  const MarkLessonNoShow(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(MarkLessonNoShowParams params) {
    return params.isStudentNoShow
        ? _repository.markStudentNoShow(
            organizationId: params.organizationId,
            lessonId: params.lessonId,
          )
        : _repository.markTeacherNoShow(
            organizationId: params.organizationId,
            lessonId: params.lessonId,
          );
  }
}

class MarkLessonNoShowParams {
  const MarkLessonNoShowParams({
    required this.organizationId,
    required this.lessonId,
    required this.isStudentNoShow,
  });

  final String organizationId;
  final String lessonId;
  final bool isStudentNoShow;
}
