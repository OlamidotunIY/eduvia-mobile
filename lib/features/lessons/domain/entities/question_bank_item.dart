class QuestionBankOption {
  const QuestionBankOption({required this.key, required this.text});

  final String key;
  final String text;
}

class QuestionBankItem {
  const QuestionBankItem({
    required this.id,
    required this.type,
    required this.stem,
    required this.subject,
    required this.maxMarks,
    required this.difficultyLevel,
    required this.isPublished,
    this.tags = const [],
    this.options = const [],
  });

  final String id;
  final String type;
  final String stem;
  final String subject;
  final num maxMarks;
  final int difficultyLevel;
  final bool isPublished;
  final List<String> tags;
  final List<QuestionBankOption> options;
}
