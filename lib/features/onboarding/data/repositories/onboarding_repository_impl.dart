import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:eduvia_mobile/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/onboarding_completion_result.dart';
import 'package:eduvia_mobile/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fpdart/fpdart.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._remote, this._local);

  final OnboardingRemoteDataSource _remote;
  final OnboardingLocalDataSource _local;

  @override
  Future<Either<Failure, OnboardingCompletionResult>> completeOnboarding({
    required String userType,
    required String firstName,
    required String lastName,
    required String timezone,
  }) async {
    try {
      final result = await _remote.completeOnboarding(
        userType: userType,
        firstName: firstName,
        lastName: lastName,
        timezone: timezone,
      );
      return right(result);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, String>> createOrganization(
    CreateOrganizationInput input,
  ) async {
    try {
      final organizationId = await _remote.createOrganization(input);
      return right(organizationId);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<String?> consumePreferredRole() => _local.consumePreferredRole();

  @override
  Future<String?> readSignupCountry() => _local.readSignupCountry();
}
