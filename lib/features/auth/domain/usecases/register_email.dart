import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class RegisterEmail implements Usecase<RegistrationResult, RegisterEmailParams> {
  const RegisterEmail(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, RegistrationResult>> call(
    RegisterEmailParams params,
  ) {
    return _repository.registerEmail(
      firstName: params.firstName,
      lastName: params.lastName,
      email: params.email,
      password: params.password,
      timezone: params.timezone,
      country: params.country,
      role: params.role,
      inviteToken: params.inviteToken,
      inviteKind: params.inviteKind,
    );
  }
}

class RegisterEmailParams {
  const RegisterEmailParams({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.timezone,
    required this.country,
    required this.role,
    this.inviteToken,
    this.inviteKind,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String timezone;
  final String country;
  final String role;
  final String? inviteToken;
  final String? inviteKind;
}
