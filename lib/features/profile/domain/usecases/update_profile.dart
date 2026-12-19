import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateProfileParams {
  const UpdateProfileParams({required this.firstName, required this.lastName});

  final String firstName;
  final String lastName;
}

class UpdateProfile implements Usecase<User, UpdateProfileParams> {
  const UpdateProfile(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, User>> call(UpdateProfileParams params) =>
      _repository.updateProfile(
        firstName: params.firstName,
        lastName: params.lastName,
      );
}
