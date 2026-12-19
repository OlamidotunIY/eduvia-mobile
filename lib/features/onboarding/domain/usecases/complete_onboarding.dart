import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/onboarding_completion_result.dart';
import 'package:eduvia_mobile/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';

class CompleteOnboardingParams {
  const CompleteOnboardingParams({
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

class CompletedOnboardingOutcome {
  const CompletedOnboardingOutcome({
    required this.user,
    required this.completion,
  });

  final User user;
  final OnboardingCompletionResult completion;
}

class CompleteOnboarding
    implements Usecase<CompletedOnboardingOutcome, CompleteOnboardingParams> {
  const CompleteOnboarding(
    this._onboardingRepository,
    this._authRepository,
    this._profileRepository,
  );

  final OnboardingRepository _onboardingRepository;
  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  Future<void> refreshSession() => _authRepository.restoreSession();

  @override
  Future<Either<Failure, CompletedOnboardingOutcome>> call(
    CompleteOnboardingParams params,
  ) async {
    final saved = await _onboardingRepository.completeOnboarding(
      userType: params.userType,
      firstName: params.firstName,
      lastName: params.lastName,
      timezone: params.timezone,
    );
    return saved.fold(left, (completion) async {
      // Refresh credentials so session scope upgrades from 'onboarding' to 'user'.
      await _authRepository.restoreSession();
      final userResult = await _profileRepository.getCurrentUser();
      return userResult.map(
        (user) => CompletedOnboardingOutcome(
          user: user,
          completion: completion,
        ),
      );
    });
  }
}
