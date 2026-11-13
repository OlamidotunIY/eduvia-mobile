import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetLesson implements Usecase<Lesson, GetLessonParams> {
  const GetLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Lesson>> call(GetLessonParams params) {
    return _repository.getLesson(
      organizationId: params.organizationId,
      lessonId: params.lessonId,
    );
  }
}

class GetLessonParams {
  const GetLessonParams({
    required this.organizationId,
    required this.lessonId,
  });

  final String organizationId;
  final String lessonId;
}
