import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/marketplace/data/datasources/marketplace_remote_data_source.dart';
import 'package:eduvia_mobile/features/marketplace/data/repositories/marketplace_repository_impl.dart';
import 'package:eduvia_mobile/features/marketplace/domain/repositories/marketplace_repository.dart';
import 'package:eduvia_mobile/features/marketplace/domain/usecases/marketplace_usecases.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/bloc/academy_detail_bloc.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/bloc/marketplace_bloc.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/bloc/my_applications_bloc.dart';

void setupMarketplaceDependencies() {
  sl
    ..registerLazySingleton(() => MarketplaceRemoteDataSource(sl()))
    ..registerLazySingleton<MarketplaceRepository>(
      () => MarketplaceRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => LoadMarketplaceCatalog(sl()))
    ..registerLazySingleton(() => GetMarketplaceOrganizationDetail(sl()))
    ..registerLazySingleton(() => ListMyApplications(sl()))
    ..registerLazySingleton(() => ApplyToOrganization(sl()))
    ..registerFactory(
      () => MarketplaceBloc(loadCatalog: sl()),
    )
    ..registerFactory(
      () => MyApplicationsBloc(listMyApplications: sl()),
    )
    ..registerFactory(
      () => AcademyDetailBloc(
        getDetail: sl(),
        applyToOrganization: sl(),
      ),
    );
}
