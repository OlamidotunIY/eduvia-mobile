import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';

class SelectActiveOrganization implements Usecase<User, String> {
  const SelectActiveOrganization(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, User>> call(String organizationId) {
    return _repository.selectActiveOrganization(organizationId);
  }
}
