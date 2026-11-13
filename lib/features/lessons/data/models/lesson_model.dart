import 'package:eduvia_mobile/core/common/entities/lesson.dart';

class LessonModel extends Lesson {
  const LessonModel({
    required super.id,
    required super.orgId,
    required super.classroomId,
    required super.teacherId,
    required super.scheduledAt,
    required super.durationMins,
    required super.status,
    required super.isRecurring,
    required super.origin,
    super.coverTeacherId,
    super.meetLink,
    super.videoProvider,
    super.cancelledReason,
    super.startedAt,
    super.completedAt,
    super.reportedAt,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseOptDate(Object? value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return LessonModel(
      id: json['id']?.toString() ?? '',
      orgId: json['orgId']?.toString() ?? '',
      classroomId: json['classroomId']?.toString() ?? '',
      teacherId: json['teacherId']?.toString() ?? '',
      coverTeacherId: json['coverTeacherId']?.toString(),
      scheduledAt: parseOptDate(json['scheduledAt']) ?? DateTime.now(),
      durationMins: (json['durationMins'] as num?)?.toInt() ?? 60,
      status: LessonStatus.fromString(json['status']?.toString() ?? 'PENDING'),
      isRecurring: json['isRecurring'] == true,
      origin: json['origin']?.toString() ?? 'scheduled',
      meetLink: json['meetLink'] as String?,
      videoProvider: json['videoProvider']?.toString(),
      cancelledReason: json['cancelledReason'] as String?,
      startedAt: parseOptDate(json['startedAt']),
      completedAt: parseOptDate(json['completedAt']),
      reportedAt: parseOptDate(json['reportedAt']),
    );
  }
}
