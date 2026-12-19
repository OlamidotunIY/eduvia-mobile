import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/onboarding_completion_result.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class OnboardingRepository {
  Future<Either<Failure, OnboardingCompletionResult>> completeOnboarding({
    required String userType,
    required String firstName,
    required String lastName,
    required String timezone,
  });

  Future<Either<Failure, String>> createOrganization(
    CreateOrganizationInput input,
  );

  Future<String?> consumePreferredRole();

  Future<String?> readSignupCountry();
}
