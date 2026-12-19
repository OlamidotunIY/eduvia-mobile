import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final ProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      return right(await _remote.getCurrentUser());
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, User>> selectActiveOrganization(
    String organizationId,
  ) async {
    try {
      return right(await _remote.selectActiveOrganization(organizationId));
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({
    required String firstName,
    required String lastName,
  }) async {
    try {
      return right(
        await _remote.updateProfile(firstName: firstName, lastName: lastName),
      );
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }
}
