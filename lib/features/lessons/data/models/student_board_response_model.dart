import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';

class StudentBoardResponseModel extends StudentBoardResponse {
  const StudentBoardResponseModel({
    required super.id,
    required super.boardQuestionId,
    required super.studentId,
    required super.responseType,
    super.textContent,
    super.selectedOption,
    super.imageUrl,
    super.marksAwarded,
    super.maxMarks,
    super.feedback,
    super.submittedAt,
  });

  factory StudentBoardResponseModel.fromJson(Map<String, dynamic> json) {
    return StudentBoardResponseModel(
      id: json['id']?.toString() ?? '',
      boardQuestionId: json['boardQuestionId']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      responseType: json['responseType']?.toString() ?? 'text',
      textContent: json['textContent'] as String?,
      selectedOption: json['selectedOption'] as String?,
      imageUrl: json['imageUrl'] as String?,
      marksAwarded: json['marksAwarded'] as num?,
      maxMarks: json['maxMarks'] as num?,
      feedback: json['feedback'] as String?,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString())
          : null,
    );
  }
}
