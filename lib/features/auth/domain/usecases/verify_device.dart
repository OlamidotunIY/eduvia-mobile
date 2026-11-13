import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class VerifyDevice implements Usecase<Unit, VerifyDeviceParams> {
  const VerifyDevice(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(VerifyDeviceParams params) =>
      _repository.verifyOtp(email: params.email, otp: params.otp);
}

class VerifyDeviceParams {
  const VerifyDeviceParams({required this.email, required this.otp});
  final String email;
  final String otp;
}
