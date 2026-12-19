part of 'onboarding_bloc.dart';

@immutable
sealed class OnboardingEvent {
  const OnboardingEvent();
}

final class OnboardingContextLoaded extends OnboardingEvent {
  const OnboardingContextLoaded();
}

final class OnboardingRoleSelected extends OnboardingEvent {
  const OnboardingRoleSelected({
    required this.userType,
    required this.firstName,
    required this.lastName,
    required this.timezone,
  });

  final String userType;
  final String firstName;
  final String lastName;
  final String timezone;
}

final class OnboardingOrganizationSubmitted extends OnboardingEvent {
  const OnboardingOrganizationSubmitted(this.input);

  final CreateOrganizationInput input;
}
