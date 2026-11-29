class MathSolutionStep {
  const MathSolutionStep({
    required this.stepNumber,
    required this.expressionLatex,
    this.explanation,
  });

  final int stepNumber;
  final String expressionLatex;
  final String? explanation;

  factory MathSolutionStep.fromJson(Map<String, dynamic> json) {
    return MathSolutionStep(
      stepNumber: (json['stepNumber'] as num?)?.toInt() ?? 1,
      expressionLatex: json['expressionLatex'] as String? ?? '',
      explanation: json['explanation'] as String?,
    );
  }
}

class WhiteboardMathObject {
  const WhiteboardMathObject({
    required this.id,
    required this.latex,
    required this.verifiedByTeacher,
    required this.displayMode,
    required this.x,
    required this.y,
    this.solutionSteps = const [],
    this.finalAnswerLatex,
    this.revealedStepCount = 1,
  });

  final String id;
  final String latex;
  final bool verifiedByTeacher;
  final String displayMode;
  final double x;
  final double y;
  final List<MathSolutionStep> solutionSteps;
  final String? finalAnswerLatex;
  final int revealedStepCount;

  factory WhiteboardMathObject.fromJson(Map<String, dynamic> json) {
    final box = json['boundingBox'] as Map<String, dynamic>? ?? const {};
    final rawSteps = json['solutionSteps'] as List<dynamic>? ?? const [];
    return WhiteboardMathObject(
      id: json['id'] as String? ?? '',
      latex: json['latex'] as String? ?? '',
      verifiedByTeacher: json['verifiedByTeacher'] as bool? ?? false,
      displayMode: json['displayMode'] as String? ?? 'step_reveal',
      x: (box['x'] as num?)?.toDouble() ?? 24,
      y: (box['y'] as num?)?.toDouble() ?? 24,
      solutionSteps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(MathSolutionStep.fromJson)
          .toList(),
      finalAnswerLatex: json['finalAnswerLatex'] as String?,
      revealedStepCount: (json['revealedStepCount'] as num?)?.toInt() ?? 1,
    );
  }
}
