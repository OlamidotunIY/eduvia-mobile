import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';

void setupProfileDependencies() {
  sl
    ..registerLazySingleton(() => ProfileRemoteDataSource(sl()))
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()),
    );
}
