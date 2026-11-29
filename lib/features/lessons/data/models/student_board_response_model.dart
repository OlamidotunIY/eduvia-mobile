import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';

class StudentBoardResponseModel extends StudentBoardResponse {
  const StudentBoardResponseModel({
    required super.id,
    required super.boardQuestionId,
    required super.studentId,
    required super.responseType,
    super.studentName,
    super.studentEmail,
    super.studentImage,
    super.textContent,
    super.selectedOption,
    super.imageUrl,
    super.marksAwarded,
    super.maxMarks,
    super.feedback,
    super.submittedAt,
    super.isAutoCorrect,
  });

  factory StudentBoardResponseModel.fromJson(Map<String, dynamic> json) {
    final autoMark = json['autoMarkResult'] as Map<String, dynamic>?;
    final teacherMark = json['teacherMark'] as Map<String, dynamic>?;
    final num? parsedMarks =
        (json['marksAwarded'] as num?) ??
        (teacherMark?['marksAwarded'] as num?);
    final num? parsedMaxMarks =
        (json['maxMarks'] as num?) ?? (teacherMark?['maxMarks'] as num?);
    final String? parsedFeedback =
        (json['feedback'] as String?) ?? (teacherMark?['feedback'] as String?);

    return StudentBoardResponseModel(
      id: json['id']?.toString() ?? '',
      boardQuestionId: json['boardQuestionId']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      responseType: json['responseType']?.toString() ?? 'text',
      studentName: json['studentName'] as String?,
      studentEmail: json['studentEmail'] as String?,
      studentImage: json['studentImage'] as String?,
      textContent: json['textContent'] as String?,
      selectedOption: json['selectedOption'] as String?,
      imageUrl: json['imageUrl'] as String?,
      marksAwarded: parsedMarks,
      maxMarks: parsedMaxMarks,
      feedback: parsedFeedback,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString())
          : null,
      isAutoCorrect: autoMark?['isCorrect'] as bool?,
    );
  }
}
