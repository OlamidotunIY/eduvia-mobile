import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class CancelLesson implements Usecase<Unit, CancelLessonParams> {
  const CancelLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(CancelLessonParams params) {
    return _repository.cancelLesson(
      organizationId: params.organizationId,
      lessonId: params.lessonId,
      reason: params.reason,
    );
  }
}

class CancelLessonParams {
  const CancelLessonParams({
    required this.organizationId,
    required this.lessonId,
    required this.reason,
  });

  final String organizationId;
  final String lessonId;
  final String reason;
}
