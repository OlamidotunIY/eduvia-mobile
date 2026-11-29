class StudentBoardResponse {
  const StudentBoardResponse({
    required this.id,
    required this.boardQuestionId,
    required this.studentId,
    required this.responseType,
    this.studentName,
    this.studentEmail,
    this.studentImage,
    this.textContent,
    this.selectedOption,
    this.imageUrl,
    this.marksAwarded,
    this.maxMarks,
    this.feedback,
    this.submittedAt,
    this.isAutoCorrect,
  });

  final String id;
  final String boardQuestionId;
  final String studentId;
  final String responseType;
  final String? studentName;
  final String? studentEmail;
  final String? studentImage;
  final String? textContent;
  final String? selectedOption;
  final String? imageUrl;
  final num? marksAwarded;
  final num? maxMarks;
  final String? feedback;
  final DateTime? submittedAt;
  final bool? isAutoCorrect;

  bool get isMarked => marksAwarded != null;

  String get displayStudentName {
    if (studentName != null && studentName!.trim().isNotEmpty) {
      return studentName!.trim();
    }
    if (studentEmail != null && studentEmail!.trim().isNotEmpty) {
      return studentEmail!.trim();
    }
    return 'Student $studentId';
  }
}
