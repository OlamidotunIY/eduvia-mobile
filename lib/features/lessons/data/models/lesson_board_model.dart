import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';

class LessonBoardModel extends LessonBoard {
  const LessonBoardModel({
    required super.id,
    required super.lessonId,
    required super.orgId,
    required super.mode,
    required super.isLocked,
    required super.plan,
    required super.sections,
    required super.questions,
  });

  factory LessonBoardModel.fromJson(Map<String, dynamic> json) {
    final planMap = json['plan'] as Map<String, dynamic>? ?? const {};
    final rawSections = json['sections'] as List<dynamic>? ?? const [];
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];

    List<String> readStrings(Object? raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return LessonBoardModel(
      id: json['id']?.toString() ?? '',
      lessonId: json['lessonId']?.toString() ?? '',
      orgId: json['orgId']?.toString() ?? '',
      mode: BoardMode.fromString(json['mode']?.toString() ?? 'teach'),
      isLocked: json['isLocked'] == true,
      plan: LessonPlan(
        learningObjectives: readStrings(planMap['learningObjectives']),
        topicsCovered: readStrings(planMap['topicsCovered']),
        teachingNotes: planMap['teachingNotes'] as String?,
        homeworkDescription: planMap['homeworkDescription'] as String?,
        isCompleted: planMap['isCompleted'] == true,
      ),
      sections: rawSections
          .whereType<Map<String, dynamic>>()
          .map(
            (s) => BoardSection(
              id: s['id']?.toString() ?? '',
              boardId: s['boardId']?.toString() ?? '',
              type: s['type']?.toString() ?? 'text',
              content: s['content']?.toString() ?? '',
              position: (s['position'] as num?)?.toInt() ?? 0,
              createdBy: s['createdBy']?.toString() ?? '',
              isTeacherOnly: s['isTeacherOnly'] == true,
            ),
          )
          .toList(),
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(
            (q) => BoardQuestion(
              id: q['id']?.toString() ?? '',
              boardId: q['boardId']?.toString() ?? '',
              questionId: q['questionId']?.toString() ?? '',
              position: (q['position'] as num?)?.toInt() ?? 0,
              mode: q['mode']?.toString() ?? 'classwork',
              assignedAt:
                  DateTime.tryParse(q['assignedAt']?.toString() ?? '') ??
                  DateTime.now(),
              dueAt: q['dueAt'] != null
                  ? DateTime.tryParse(q['dueAt'].toString())
                  : null,
              showOptions: q['showOptions'] == true,
              maxMarks: (q['maxMarks'] as num?) ?? 10,
            ),
          )
          .toList(),
    );
  }
}
