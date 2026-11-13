import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class RestoreSession implements Usecase<AuthSession?, NoParams> {
  const RestoreSession(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthSession?>> call(NoParams params) =>
      _repository.restoreSession();
}
