import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';

class ClassroomModel extends Classroom {
  const ClassroomModel({
    required super.id,
    required super.organizationId,
    required super.name,
    required super.subjectId,
    required super.primaryTeacherId,
    required super.status,
    required super.lessonDurationMins,
    required super.recurrence,
    super.maxStudents,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ClassroomModel.fromJson(Map<String, dynamic> json) {
    final rec = json['recurrence'] as Map<String, dynamic>? ?? const {};
    final rawDays = rec['daysOfWeek'];
    final daysOfWeek = rawDays is List
        ? rawDays.whereType<num>().map((e) => e.toInt()).toList()
        : rec['dayOfWeek'] is num
        ? [(rec['dayOfWeek'] as num).toInt()]
        : const <int>[];

    return ClassroomModel(
      id: json['id']?.toString() ?? '',
      organizationId: json['orgId']?.toString() ?? '',
      name: json['name'] as String? ?? 'Untitled Classroom',
      subjectId: json['subjectId']?.toString() ?? '',
      primaryTeacherId: json['primaryTeacherId']?.toString() ?? '',
      status: json['status'] as String? ?? 'active',
      lessonDurationMins: (json['lessonDurationMins'] as num?)?.toInt() ?? 60,
      maxStudents: (json['maxStudents'] as num?)?.toInt(),
      recurrence: ClassroomRecurrence(
        daysOfWeek: daysOfWeek,
        startTime: rec['startTime'] as String? ?? '09:00',
        timezone: rec['timezone'] as String? ?? 'UTC',
        intervalWeeks: (rec['intervalWeeks'] as num?)?.toInt() ?? 1,
        effectiveFrom:
            DateTime.tryParse(rec['effectiveFrom']?.toString() ?? '') ??
            DateTime.now(),
        effectiveUntil: rec['effectiveUntil'] != null
            ? DateTime.tryParse(rec['effectiveUntil'].toString())
            : null,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
