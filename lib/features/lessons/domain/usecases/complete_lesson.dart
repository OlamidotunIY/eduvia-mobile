import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class CompleteLesson implements Usecase<Unit, CompleteLessonParams> {
  const CompleteLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(CompleteLessonParams params) {
    return _repository.completeLesson(
      organizationId: params.organizationId,
      lessonId: params.lessonId,
    );
  }
}

class CompleteLessonParams {
  const CompleteLessonParams({
    required this.organizationId,
    required this.lessonId,
  });

  final String organizationId;
  final String lessonId;
}
