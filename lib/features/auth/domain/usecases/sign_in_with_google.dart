import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class SignInWithGoogleParams {
  const SignInWithGoogleParams({
    this.intent = 'login',
    this.inviteToken,
    this.inviteKind,
  });

  final String intent;
  final String? inviteToken;
  final String? inviteKind;
}

class SignInWithGoogle
    implements Usecase<GoogleLoginResult, SignInWithGoogleParams> {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, GoogleLoginResult>> call(
    SignInWithGoogleParams params,
  ) {
    return _repository.signInWithGoogle(
      intent: params.intent,
      inviteToken: params.inviteToken,
      inviteKind: params.inviteKind,
    );
  }
}
