enum OnboardingNextStep {
  teacherOrganizationChoice,
  parentDashboard,
}

class OnboardingCompletionResult {
  const OnboardingCompletionResult({
    required this.id,
    required this.nextStep,
  });

  final String id;
  final OnboardingNextStep nextStep;
}
