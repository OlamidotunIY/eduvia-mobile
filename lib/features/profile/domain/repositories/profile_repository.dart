import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/teacher_portfolio.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class ProfileRepository {
  Future<Either<Failure, User>> getCurrentUser();

  Future<Either<Failure, User>> selectActiveOrganization(String organizationId);

  Future<Either<Failure, User>> updateProfile({
    required String firstName,
    required String lastName,
  });

  Future<Either<Failure, UserSettings>> getSettings({String? pushToken});

  Future<Either<Failure, UserSettings>> updateSettings(
    Map<String, dynamic> patch, {
    String? pushToken,
  });

  Future<Either<Failure, List<AuthSessionItem>>> listSessions();

  Future<Either<Failure, void>> revokeSession(String sessionId);

  Future<Either<Failure, TeacherPortfolio>> getMyTeacherProfile();

  Future<Either<Failure, TeacherPortfolio>> updateMyTeacherProfile(
    Map<String, dynamic> patch,
  );

  Future<Either<Failure, List<String>>> listPlatformSubjects();
}
