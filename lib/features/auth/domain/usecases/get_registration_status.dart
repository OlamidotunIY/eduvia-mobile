import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetRegistrationStatusParams {
  const GetRegistrationStatusParams({
    required this.registrationRequestId,
    required this.registrationContinuation,
  });

  final String registrationRequestId;
  final String registrationContinuation;
}

class GetRegistrationStatus
    implements Usecase<RegistrationStatus, GetRegistrationStatusParams> {
  const GetRegistrationStatus(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, RegistrationStatus>> call(
    GetRegistrationStatusParams params,
  ) => _repository.getRegistrationStatus(
    registrationRequestId: params.registrationRequestId,
    registrationContinuation: params.registrationContinuation,
  );
}
