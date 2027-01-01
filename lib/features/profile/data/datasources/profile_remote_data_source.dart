import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/profile/data/models/teacher_portfolio_model.dart';
import 'package:eduvia_mobile/features/profile/data/models/user_profile_model.dart';
import 'package:eduvia_mobile/features/profile/data/models/user_settings_model.dart';

class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._client);

  final ApiClient _client;

  Future<UserProfileModel> getCurrentUser() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>('/me');
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return UserProfileModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<UserProfileModel> selectActiveOrganization(String organizationId) async {
    try {
      await _client.dio.post<void>('/organizations/active/$organizationId');
      return await getCurrentUser();
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<UserProfileModel> updateProfile({
    required String firstName,
    required String lastName,
  }) async {
    try {
      await _client.dio.patch<void>(
        '/users/me',
        data: {
          'firstName': firstName,
          'lastName': lastName,
        },
      );
      return await getCurrentUser();
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<UserSettingsModel> getSettings({String? pushToken}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/users/me/settings',
        options: pushToken != null && pushToken.isNotEmpty
            ? Options(headers: {'x-push-token': pushToken})
            : null,
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return UserSettingsModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<UserSettingsModel> updateSettings(
    Map<String, dynamic> patch, {
    String? pushToken,
  }) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/users/me/settings',
        data: patch,
        options: pushToken != null && pushToken.isNotEmpty
            ? Options(headers: {'x-push-token': pushToken})
            : null,
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return UserSettingsModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<AuthSessionModel>> listSessions() async {
    try {
      final response = await _client.dio.get<dynamic>('/auth/sessions');
      final data = response.data;
      if (data is! List) return const [];
      return data
          .whereType<Map>()
          .map((item) => AuthSessionModel.fromJson(item.cast<String, dynamic>()))
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> revokeSession(String sessionId) async {
    try {
      await _client.dio.delete<void>('/auth/sessions/$sessionId');
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<TeacherPortfolioModel> getMyTeacherProfile() async {
    try {
      final response = await _client.dio
          .get<Map<String, dynamic>>('/users/me/teacher-profile');
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return TeacherPortfolioModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<TeacherPortfolioModel> updateMyTeacherProfile(
    Map<String, dynamic> patch,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/users/me/teacher-profile',
        data: patch,
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return TeacherPortfolioModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<String>> listPlatformSubjects() async {
    try {
      final response =
          await _client.dio.get<List<dynamic>>('/platform-subjects/taxonomy');
      final data = response.data ?? const [];
      final names = <String>{};
      for (final item in data.whereType<Map>()) {
        final name = item['name']?.toString().trim() ?? '';
        if (name.isNotEmpty) names.add(name);
      }
      final sorted = names.toList(growable: false)..sort();
      return sorted;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> getOrganizationSettings(String orgId) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/organizations/$orgId/settings',
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> updateOrganizationSettings(
    String orgId,
    Map<String, dynamic> patch,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/organizations/$orgId/settings',
        data: patch,
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> getOrganizationPolicy(String orgId) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/organizations/$orgId/policy',
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> updateOrganizationPolicy(
    String orgId,
    Map<String, dynamic> patch,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/organizations/$orgId/policy',
        data: patch,
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> getTeacherAvailability({
    required String orgId,
    required String teacherId,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/teachers/$teacherId/availability',
        options: Options(headers: {'x-organization-id': orgId}),
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return const {};
      }
      throw mapDioException(error);
    }
  }

  Future<void> setTeacherAvailability({
    required String orgId,
    required String teacherId,
    required String timezone,
    required List<Map<String, dynamic>> slots,
  }) async {
    try {
      await _client.dio.put<void>(
        '/teachers/$teacherId/availability',
        data: {'timezone': timezone, 'slots': slots},
        options: Options(headers: {'x-organization-id': orgId}),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
