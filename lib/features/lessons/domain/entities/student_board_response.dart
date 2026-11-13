class StudentBoardResponse {
  const StudentBoardResponse({
    required this.id,
    required this.boardQuestionId,
    required this.studentId,
    required this.responseType,
    this.textContent,
    this.selectedOption,
    this.imageUrl,
    this.marksAwarded,
    this.maxMarks,
    this.feedback,
    this.submittedAt,
  });

  final String id;
  final String boardQuestionId;
  final String studentId;
  final String responseType;
  final String? textContent;
  final String? selectedOption;
  final String? imageUrl;
  final num? marksAwarded;
  final num? maxMarks;
  final String? feedback;
  final DateTime? submittedAt;

  bool get isMarked => marksAwarded != null;
}
