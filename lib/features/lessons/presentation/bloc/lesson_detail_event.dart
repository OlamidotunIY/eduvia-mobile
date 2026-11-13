part of 'lesson_detail_bloc.dart';

@immutable
sealed class LessonDetailEvent {
  const LessonDetailEvent();
}

final class LessonDetailLoadRequested extends LessonDetailEvent {
  const LessonDetailLoadRequested({
    required this.organizationId,
    required this.lessonId,
  });

  final String organizationId;
  final String lessonId;
}

final class LessonStarted extends LessonDetailEvent {
  const LessonStarted({required this.organizationId, required this.lessonId});

  final String organizationId;
  final String lessonId;
}

final class LessonCompleted extends LessonDetailEvent {
  const LessonCompleted({required this.organizationId, required this.lessonId});

  final String organizationId;
  final String lessonId;
}

final class LessonRescheduled extends LessonDetailEvent {
  const LessonRescheduled({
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

final class LessonCancelled extends LessonDetailEvent {
  const LessonCancelled({
    required this.organizationId,
    required this.lessonId,
    required this.reason,
  });

  final String organizationId;
  final String lessonId;
  final String reason;
}

final class LessonNoShowMarked extends LessonDetailEvent {
  const LessonNoShowMarked({
    required this.organizationId,
    required this.lessonId,
    required this.isStudentNoShow,
  });

  final String organizationId;
  final String lessonId;
  final bool isStudentNoShow;
}
