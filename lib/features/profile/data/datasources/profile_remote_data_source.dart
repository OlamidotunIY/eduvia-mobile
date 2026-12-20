import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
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

  Future<UserSettingsModel> getSettings() async {
    try {
      final response =
          await _client.dio.get<Map<String, dynamic>>('/users/me/settings');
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

  Future<UserSettingsModel> updateSettings(Map<String, dynamic> patch) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/users/me/settings',
        data: patch,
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
}
