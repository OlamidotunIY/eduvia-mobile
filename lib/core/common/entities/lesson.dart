/// Lifecycle states of an Eduvia lesson (mirrors backend `LessonStatus`).
enum LessonStatus {
  pending,
  scheduled,
  live,
  completed,
  marking,
  reported,
  archived,
  cancelled,
  studentNoShow,
  teacherNoShow;

  static LessonStatus fromString(String value) {
    return switch (value.toUpperCase()) {
      'LIVE' => LessonStatus.live,
      'SCHEDULED' => LessonStatus.scheduled,
      'COMPLETED' => LessonStatus.completed,
      'MARKING' => LessonStatus.marking,
      'REPORTED' => LessonStatus.reported,
      'ARCHIVED' => LessonStatus.archived,
      'CANCELLED' => LessonStatus.cancelled,
      'STUDENT_NO_SHOW' => LessonStatus.studentNoShow,
      'TEACHER_NO_SHOW' => LessonStatus.teacherNoShow,
      _ => LessonStatus.pending,
    };
  }

  String get label => switch (this) {
    LessonStatus.pending => 'Pending',
    LessonStatus.scheduled => 'Scheduled',
    LessonStatus.live => 'Live',
    LessonStatus.completed => 'Completed',
    LessonStatus.marking => 'Marking',
    LessonStatus.reported => 'Reported',
    LessonStatus.archived => 'Archived',
    LessonStatus.cancelled => 'Cancelled',
    LessonStatus.studentNoShow => 'Student No-Show',
    LessonStatus.teacherNoShow => 'Teacher No-Show',
  };

  bool get isLive => this == LessonStatus.live;

  bool get isScheduled => this == LessonStatus.scheduled;

  bool get isEnded =>
      this == LessonStatus.completed ||
      this == LessonStatus.marking ||
      this == LessonStatus.reported ||
      this == LessonStatus.archived;

  bool get isCancelledOrNoShow =>
      this == LessonStatus.cancelled ||
      this == LessonStatus.studentNoShow ||
      this == LessonStatus.teacherNoShow;
}

/// Core scheduled/live/past lesson entity shared across Home, Classrooms, and
/// Lessons features.
class Lesson {
  const Lesson({
    required this.id,
    required this.orgId,
    required this.classroomId,
    required this.teacherId,
    required this.scheduledAt,
    required this.durationMins,
    required this.status,
    required this.isRecurring,
    required this.origin,
    this.coverTeacherId,
    this.meetLink,
    this.videoProvider,
    this.cancelledReason,
    this.startedAt,
    this.completedAt,
    this.reportedAt,
  });

  final String id;
  final String orgId;
  final String classroomId;
  final String teacherId;
  final String? coverTeacherId;
  final DateTime scheduledAt;
  final int durationMins;
  final LessonStatus status;
  final bool isRecurring;
  final String origin;
  final String? meetLink;
  final String? videoProvider;
  final String? cancelledReason;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? reportedAt;

  DateTime get endsAt => scheduledAt.add(Duration(minutes: durationMins));
}
