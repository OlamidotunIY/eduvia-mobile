import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/profile/data/models/user_profile_model.dart';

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
}
