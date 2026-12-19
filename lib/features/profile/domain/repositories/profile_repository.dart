import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class ProfileRepository {
  Future<Either<Failure, User>> getCurrentUser();

  Future<Either<Failure, User>> selectActiveOrganization(String organizationId);

  Future<Either<Failure, User>> updateProfile({
    required String firstName,
    required String lastName,
  });
}
