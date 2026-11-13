class ClassroomRecurrence {
  const ClassroomRecurrence({
    required this.daysOfWeek,
    required this.startTime,
    required this.timezone,
    required this.intervalWeeks,
    required this.effectiveFrom,
    this.effectiveUntil,
  });

  final List<int> daysOfWeek;
  final String startTime;
  final String timezone;
  final int intervalWeeks;
  final DateTime effectiveFrom;
  final DateTime? effectiveUntil;
}

class Classroom {
  const Classroom({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.subjectId,
    required this.primaryTeacherId,
    required this.status,
    required this.lessonDurationMins,
    required this.recurrence,
    this.maxStudents,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final String subjectId;
  final String primaryTeacherId;
  final String status;
  final int lessonDurationMins;
  final int? maxStudents;
  final ClassroomRecurrence recurrence;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive => status.toLowerCase() == 'active';
  bool get isPaused => status.toLowerCase() == 'paused';
}
