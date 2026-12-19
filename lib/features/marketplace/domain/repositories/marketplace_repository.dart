import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class MarketplaceRepository {
  Future<Either<Failure, MarketplaceCatalogData>> loadCatalog({
    String? country,
  });

  Future<Either<Failure, MarketplaceOrganizationDetail>> getOrganizationDetail(
    String slugOrId,
  );

  Future<Either<Failure, List<TeacherApplicationItem>>> listMyApplications();

  Future<Either<Failure, Unit>> applyToOrganization({
    required String organizationId,
    required List<String> appliedSubjects,
    String? coverLetter,
    String? qualifications,
  });
}
