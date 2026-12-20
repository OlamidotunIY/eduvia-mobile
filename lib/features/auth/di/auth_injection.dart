import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/google_auth_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/datasources/registration_realtime_data_source.dart';
import 'package:eduvia_mobile/features/auth/data/repository/auth_repository_impl.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/get_registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/login.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/logout.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/register_email.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/resend_otp.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/restore_session.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/verify_device.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';

void setupAuthDependencies() {
  sl
    ..registerLazySingleton(() => AuthLocalDataSource(sl()))
    ..registerLazySingleton(() => AuthRemoteDataSource(sl()))
    ..registerLazySingleton(() => GoogleAuthDataSource())
    ..registerLazySingleton(() => RegistrationRealtimeDataSource())
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton(() => Login(sl()))
    ..registerLazySingleton(() => VerifyDevice(sl()))
    ..registerLazySingleton(() => ResendOtp(sl()))
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => Logout(sl()))
    ..registerLazySingleton(() => RegisterEmail(sl()))
    ..registerLazySingleton(() => GetRegistrationStatus(sl()))
    ..registerLazySingleton(() => SignInWithGoogle(sl()))
    ..registerFactory(
      () => AuthBloc(
        restoreSession: sl(),
        login: sl(),
        verifyDevice: sl(),
        resendOtp: sl(),
        logout: sl(),
        registerEmail: sl(),
        getRegistrationStatus: sl(),
        authRepository: sl<AuthRepository>(),
        signInWithGoogle: sl(),
        profileRepository: sl<ProfileRepository>(),
        appUserCubit: sl<AppUserCubit>(),
        pushService: sl<PushNotificationService>(),
      ),
    );
}
