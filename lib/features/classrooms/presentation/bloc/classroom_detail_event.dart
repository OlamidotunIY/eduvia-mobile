part of 'classroom_detail_bloc.dart';

@immutable
sealed class ClassroomDetailEvent {
  const ClassroomDetailEvent();
}

final class ClassroomDetailLoadRequested extends ClassroomDetailEvent {
  const ClassroomDetailLoadRequested({
    required this.organizationId,
    required this.classroomId,
    required this.includeStudents,
  });

  final String organizationId;
  final String classroomId;
  final bool includeStudents;
}

final class ClassroomLessonScheduled extends ClassroomDetailEvent {
  const ClassroomLessonScheduled({
    required this.organizationId,
    required this.classroomId,
    required this.scheduledAt,
    this.durationMins,
    this.teacherId,
  });

  final String organizationId;
  final String classroomId;
  final DateTime scheduledAt;
  final int? durationMins;
  final String? teacherId;
}

final class ClassroomLessonStarted extends ClassroomDetailEvent {
  const ClassroomLessonStarted({
    required this.organizationId,
    required this.classroomId,
    required this.lessonId,
  });

  final String organizationId;
  final String classroomId;
  final String lessonId;
}

final class ClassroomLessonCompleted extends ClassroomDetailEvent {
  const ClassroomLessonCompleted({
    required this.organizationId,
    required this.classroomId,
    required this.lessonId,
  });

  final String organizationId;
  final String classroomId;
  final String lessonId;
}
