part of 'onboarding_bloc.dart';

@immutable
sealed class OnboardingState {
  const OnboardingState();
}

final class OnboardingInitial extends OnboardingState {
  const OnboardingInitial({this.preferredRole, this.signupCountry});

  final String? preferredRole;
  final String? signupCountry;
}

final class OnboardingRoleSubmitting extends OnboardingState {
  const OnboardingRoleSubmitting({
    required this.userType,
    required this.stepIndex,
  });

  final String userType;

  /// 1 = saving role, 2 = refreshing access credentials, 3 = loading profile.
  final int stepIndex;
}

final class OnboardingRoleCompleted extends OnboardingState {
  const OnboardingRoleCompleted({
    required this.user,
    required this.nextStep,
  });

  final User user;
  final OnboardingNextStep nextStep;
}

final class OnboardingOrganizationSubmitting extends OnboardingState {
  const OnboardingOrganizationSubmitting();
}

final class OnboardingOrganizationProvisioning extends OnboardingState {
  const OnboardingOrganizationProvisioning();
}

final class OnboardingOrganizationCreated extends OnboardingState {
  const OnboardingOrganizationCreated(this.user);

  final User user;
}

final class OnboardingFailure extends OnboardingState {
  const OnboardingFailure({
    required this.message,
    this.preferredRole,
    this.signupCountry,
  });

  final String message;
  final String? preferredRole;
  final String? signupCountry;
}
