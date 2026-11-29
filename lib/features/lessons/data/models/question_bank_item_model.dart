import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';

class QuestionBankItemModel extends QuestionBankItem {
  const QuestionBankItemModel({
    required super.id,
    required super.type,
    required super.stem,
    required super.subject,
    required super.maxMarks,
    required super.difficultyLevel,
    required super.isPublished,
    super.tags,
    super.options,
  });

  factory QuestionBankItemModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? const [];
    final rawTags = json['tags'] as List<dynamic>? ?? const [];

    return QuestionBankItemModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'open_ended',
      stem: json['stem']?.toString() ?? 'Untitled question',
      subject: json['subject']?.toString() ?? 'General',
      maxMarks: (json['maxMarks'] as num?) ?? 10,
      difficultyLevel: (json['difficultyLevel'] as num?)?.toInt() ?? 1,
      isPublished: json['isPublished'] == true,
      tags: rawTags.map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
      options: rawOptions
          .whereType<Map<String, dynamic>>()
          .map(
            (opt) => QuestionBankOption(
              key: opt['key']?.toString() ?? '',
              text: opt['text']?.toString() ?? '',
            ),
          )
          .where((opt) => opt.text.isNotEmpty)
          .toList(),
    );
  }
}
