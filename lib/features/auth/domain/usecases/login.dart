import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class Login implements Usecase<LoginResult, LoginParams> {
  const Login(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, LoginResult>> call(LoginParams params) =>
      _repository.login(email: params.email, password: params.password);
}

class LoginParams {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;
}
