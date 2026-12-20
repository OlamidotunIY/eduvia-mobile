import 'package:eduvia_mobile/core/common/cubits/app_theme/app_theme_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/update_profile.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/security_sessions_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/teacher_portfolio_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';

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
    )
    ..registerLazySingleton(
      () => UserSettingsCubit(
        repository: sl(),
        storage: sl<SecureStorageService>(),
        themeCubit: sl<AppThemeCubit>(),
        userCubit: sl<AppUserCubit>(),
        pushService: sl<PushNotificationService>(),
      ),
    )
    ..registerFactory(() => SecuritySessionsCubit(sl()))
    ..registerFactory(() => TeacherPortfolioCubit(sl()));
}
