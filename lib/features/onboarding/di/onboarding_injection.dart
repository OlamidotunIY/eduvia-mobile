import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:eduvia_mobile/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:eduvia_mobile/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:eduvia_mobile/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:eduvia_mobile/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:eduvia_mobile/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:eduvia_mobile/features/onboarding/domain/usecases/create_organization.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';

void setupOnboardingDependencies() {
  sl
    ..registerLazySingleton(() => OnboardingLocalDataSource(sl()))
    ..registerLazySingleton(() => OnboardingRemoteDataSource(sl()))
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(
      () => CompleteOnboarding(
        sl<OnboardingRepository>(),
        sl<AuthRepository>(),
        sl<ProfileRepository>(),
      ),
    )
    ..registerLazySingleton(
      () => CreateOrganization(sl<OnboardingRepository>()),
    )
    ..registerFactory(
      () => OnboardingBloc(
        onboardingRepository: sl<OnboardingRepository>(),
        completeOnboarding: sl<CompleteOnboarding>(),
        createOrganization: sl<CreateOrganization>(),
        profileRepository: sl<ProfileRepository>(),
      ),
    );
}
