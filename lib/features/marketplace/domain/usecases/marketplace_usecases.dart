import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/domain/repositories/marketplace_repository.dart';
import 'package:fpdart/fpdart.dart';

class LoadMarketplaceCatalog
    implements Usecase<MarketplaceCatalogData, NoParams> {
  const LoadMarketplaceCatalog(this._repository);

  final MarketplaceRepository _repository;

  @override
  Future<Either<Failure, MarketplaceCatalogData>> call(NoParams params) =>
      _repository.loadCatalog();
}

class GetMarketplaceOrganizationDetail
    implements Usecase<MarketplaceOrganizationDetail, String> {
  const GetMarketplaceOrganizationDetail(this._repository);

  final MarketplaceRepository _repository;

  @override
  Future<Either<Failure, MarketplaceOrganizationDetail>> call(String slugOrId) =>
      _repository.getOrganizationDetail(slugOrId);
}

class ListMyApplications
    implements Usecase<List<TeacherApplicationItem>, NoParams> {
  const ListMyApplications(this._repository);

  final MarketplaceRepository _repository;

  @override
  Future<Either<Failure, List<TeacherApplicationItem>>> call(NoParams params) =>
      _repository.listMyApplications();
}

class ApplyToOrganizationParams {
  const ApplyToOrganizationParams({
    required this.organizationId,
    required this.appliedSubjects,
    this.coverLetter,
    this.qualifications,
  });

  final String organizationId;
  final List<String> appliedSubjects;
  final String? coverLetter;
  final String? qualifications;
}

class ApplyToOrganization
    implements Usecase<Unit, ApplyToOrganizationParams> {
  const ApplyToOrganization(this._repository);

  final MarketplaceRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ApplyToOrganizationParams params) =>
      _repository.applyToOrganization(
        organizationId: params.organizationId,
        appliedSubjects: params.appliedSubjects,
        coverLetter: params.coverLetter,
        qualifications: params.qualifications,
      );
}
