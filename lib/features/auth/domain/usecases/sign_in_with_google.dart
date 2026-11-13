import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class SignInWithGoogle implements Usecase<GoogleLoginResult, String> {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, GoogleLoginResult>> call(String intent) {
    return _repository.signInWithGoogle(intent: intent);
  }
}
