import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class StartLesson implements Usecase<Unit, StartLessonParams> {
  const StartLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(StartLessonParams params) {
    return _repository.startLesson(
      organizationId: params.organizationId,
      lessonId: params.lessonId,
    );
  }
}

class StartLessonParams {
  const StartLessonParams({
    required this.organizationId,
    required this.lessonId,
  });

  final String organizationId;
  final String lessonId;
}
