import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';
import 'package:eduvia_mobile/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fpdart/fpdart.dart';

class CreateOrganization implements Usecase<String, CreateOrganizationInput> {
  const CreateOrganization(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Either<Failure, String>> call(CreateOrganizationInput params) =>
      _repository.createOrganization(params);
}
