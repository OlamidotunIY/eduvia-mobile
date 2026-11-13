import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class ScheduleLesson implements Usecase<Unit, ScheduleLessonParams> {
  const ScheduleLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ScheduleLessonParams params) {
    return _repository.scheduleLesson(
      organizationId: params.organizationId,
      classroomId: params.classroomId,
      scheduledAt: params.scheduledAt,
      durationMins: params.durationMins,
      teacherId: params.teacherId,
      isRecurring: params.isRecurring,
    );
  }
}

class ScheduleLessonParams {
  const ScheduleLessonParams({
    required this.organizationId,
    required this.classroomId,
    required this.scheduledAt,
    this.durationMins,
    this.teacherId,
    this.isRecurring = false,
  });

  final String organizationId;
  final String classroomId;
  final DateTime scheduledAt;
  final int? durationMins;
  final String? teacherId;
  final bool isRecurring;
}
