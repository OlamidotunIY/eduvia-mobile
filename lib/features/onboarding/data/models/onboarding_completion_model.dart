import 'package:eduvia_mobile/features/onboarding/domain/entities/onboarding_completion_result.dart';

class OnboardingCompletionModel extends OnboardingCompletionResult {
  const OnboardingCompletionModel({
    required super.id,
    required super.nextStep,
  });

  factory OnboardingCompletionModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final rawNextStep = json['nextStep'] as String? ?? '';
    final nextStep = rawNextStep == 'teacher_organization_choice'
        ? OnboardingNextStep.teacherOrganizationChoice
        : OnboardingNextStep.parentDashboard;

    return OnboardingCompletionModel(id: id, nextStep: nextStep);
  }
}
