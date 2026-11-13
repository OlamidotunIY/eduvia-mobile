import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class RescheduleLesson implements Usecase<Unit, RescheduleLessonParams> {
  const RescheduleLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RescheduleLessonParams params) {
    return _repository.rescheduleLesson(
      organizationId: params.organizationId,
      lessonId: params.lessonId,
      scheduledAt: params.scheduledAt,
      durationMins: params.durationMins,
    );
  }
}

class RescheduleLessonParams {
  const RescheduleLessonParams({
    required this.organizationId,
    required this.lessonId,
    required this.scheduledAt,
    this.durationMins,
  });

  final String organizationId;
  final String lessonId;
  final DateTime scheduledAt;
  final int? durationMins;
}
