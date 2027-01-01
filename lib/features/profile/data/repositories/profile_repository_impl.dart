import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/teacher_portfolio.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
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

  @override
  Future<Either<Failure, UserSettings>> getSettings({String? pushToken}) async {
    try {
      return right(await _remote.getSettings(pushToken: pushToken));
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, UserSettings>> updateSettings(
    Map<String, dynamic> patch, {
    String? pushToken,
  }) async {
    try {
      return right(await _remote.updateSettings(patch, pushToken: pushToken));
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, List<AuthSessionItem>>> listSessions() async {
    try {
      return right(await _remote.listSessions());
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, void>> revokeSession(String sessionId) async {
    try {
      await _remote.revokeSession(sessionId);
      return right(null);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, TeacherPortfolio>> getMyTeacherProfile() async {
    try {
      return right(await _remote.getMyTeacherProfile());
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, TeacherPortfolio>> updateMyTeacherProfile(
    Map<String, dynamic> patch,
  ) async {
    try {
      return right(await _remote.updateMyTeacherProfile(patch));
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, List<String>>> listPlatformSubjects() async {
    try {
      return right(await _remote.listPlatformSubjects());
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }
}
