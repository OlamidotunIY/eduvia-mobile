class ClassroomStudent {
  const ClassroomStudent({
    required this.id,
    required this.classroomId,
    required this.studentId,
    required this.status,
    required this.enrolledAt,
    this.firstName,
    this.lastName,
    this.email,
    this.imageUrl,
  });

  final String id;
  final String classroomId;
  final String studentId;
  final String status;
  final DateTime enrolledAt;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? imageUrl;

  String get displayName {
    final full = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    if (full.isNotEmpty) return full;
    return email ?? studentId;
  }

  bool get isActive => status.toLowerCase() == 'active';
}
