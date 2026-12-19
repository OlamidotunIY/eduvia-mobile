import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/update_profile.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';

void setupProfileDependencies() {
  sl
    ..registerLazySingleton(() => ProfileRemoteDataSource(sl()))
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()),
    )
    ..registerFactory(() => SelectActiveOrganization(sl()))
    ..registerFactory(() => UpdateProfile(sl()))
    ..registerFactory(
      () => ProfileBloc(
        selectActiveOrganization: sl(),
        updateProfile: sl(),
      ),
    );
}
