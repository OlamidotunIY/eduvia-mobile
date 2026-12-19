import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/marketplace/data/datasources/marketplace_remote_data_source.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/domain/repositories/marketplace_repository.dart';
import 'package:fpdart/fpdart.dart';

class MarketplaceRepositoryImpl implements MarketplaceRepository {
  const MarketplaceRepositoryImpl(this._remote);

  final MarketplaceRemoteDataSource _remote;

  @override
  Future<Either<Failure, MarketplaceCatalogData>> loadCatalog({
    String? country,
  }) async {
    try {
      final orgsFuture = _remote.listOrganizations(country: country);
      final categoriesFuture = _remote.listCategoryGroups().catchError(
        (_) => const <PlatformSubjectCategoryGroup>[],
      );
      final orgs = await orgsFuture;
      final categories = await categoriesFuture;
      return right(
        MarketplaceCatalogData(organizations: orgs, categories: categories),
      );
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, MarketplaceOrganizationDetail>> getOrganizationDetail(
    String slugOrId,
  ) async {
    try {
      final detail = await _remote.getOrganizationDetail(slugOrId);
      return right(detail);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, List<TeacherApplicationItem>>>
  listMyApplications() async {
    try {
      final items = await _remote.listMyApplications();
      return right(items);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> applyToOrganization({
    required String organizationId,
    required List<String> appliedSubjects,
    String? coverLetter,
    String? qualifications,
  }) async {
    try {
      await _remote.applyToOrganization(
        organizationId: organizationId,
        appliedSubjects: appliedSubjects,
        coverLetter: coverLetter,
        qualifications: qualifications,
      );
      return right(unit);
    } on ServerException catch (error) {
      return left(Failure(error.message));
    }
  }
}
