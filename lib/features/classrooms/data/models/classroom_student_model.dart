import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';

class ClassroomStudentModel extends ClassroomStudent {
  const ClassroomStudentModel({
    required super.id,
    required super.classroomId,
    required super.studentId,
    required super.status,
    required super.enrolledAt,
    super.firstName,
    super.lastName,
    super.email,
    super.imageUrl,
  });

  factory ClassroomStudentModel.fromJson(Map<String, dynamic> json) {
    final learner = json['learner'] as Map<String, dynamic>?;
    return ClassroomStudentModel(
      id: json['id']?.toString() ?? '',
      classroomId: json['classroomId']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      status: json['status'] as String? ?? 'active',
      enrolledAt:
          DateTime.tryParse(json['enrolledAt']?.toString() ?? '') ??
          DateTime.now(),
      firstName: learner?['firstName'] as String?,
      lastName: learner?['lastName'] as String?,
      email: learner?['email'] as String?,
      imageUrl: learner?['image'] as String?,
    );
  }
}
