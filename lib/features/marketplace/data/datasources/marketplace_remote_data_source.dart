import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/marketplace/data/models/marketplace_models.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';

class MarketplaceRemoteDataSource {
  const MarketplaceRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<MarketplaceOrganization>> listOrganizations({
    String? country,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/marketplace/organizations',
        queryParameters: country != null && country.isNotEmpty
            ? {'country': country}
            : null,
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(MarketplaceModels.organizationFromJson)
          .toList(growable: false);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<PlatformSubjectCategoryGroup>> listCategoryGroups() async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/platform-subjects/taxonomy',
      );
      return MarketplaceModels.groupTaxonomy(response.data ?? const []);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<MarketplaceOrganizationDetail> getOrganizationDetail(
    String slugOrId,
  ) async {
    try {
      final encoded = Uri.encodeComponent(slugOrId);
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/marketplace/organizations/$encoded',
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return MarketplaceModels.organizationDetailFromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<TeacherApplicationItem>> listMyApplications() async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/marketplace/my-applications',
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(MarketplaceModels.applicationFromJson)
          .toList(growable: false);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> applyToOrganization({
    required String organizationId,
    required List<String> appliedSubjects,
    String? coverLetter,
    String? qualifications,
  }) async {
    try {
      final trimmedCover = coverLetter?.trim();
      final trimmedQuals = qualifications?.trim();
      await _client.dio.post<void>(
        '/organizations/$organizationId/applications',
        data: {
          'appliedSubjects': appliedSubjects,
          if (trimmedCover != null && trimmedCover.isNotEmpty)
            'coverLetter': trimmedCover,
          if (trimmedQuals != null && trimmedQuals.isNotEmpty)
            'qualifications': trimmedQuals,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
