import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/onboarding/data/models/onboarding_completion_model.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';

class OnboardingRemoteDataSource {
  const OnboardingRemoteDataSource(this._client);

  final ApiClient _client;

  Future<OnboardingCompletionModel> completeOnboarding({
    required String userType,
    required String firstName,
    required String lastName,
    required String timezone,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/users/me/onboarding',
        data: {
          'userType': userType,
          'firstName': firstName,
          'lastName': lastName,
          'timezone': timezone,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return OnboardingCompletionModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<String> createOrganization(CreateOrganizationInput input) async {
    try {
      final description = input.description?.trim();
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/organizations',
        data: {
          'name': input.name,
          'slug': input.slug,
          if (description != null && description.isNotEmpty)
            'description': description,
          'contactEmail': input.contactEmail,
          'country': input.country,
          'timezone': input.timezone,
          'marketplaceListed': false,
          'acceptingTeachers': false,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return data['organizationId']?.toString() ?? '';
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
