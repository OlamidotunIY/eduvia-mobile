import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:eduvia_mobile/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:eduvia_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:eduvia_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';

void setupNotificationsDependencies() {
  sl
    ..registerLazySingleton(() => NotificationsRemoteDataSource(sl()))
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(sl()),
    )
    ..registerFactory(() => NotificationsBloc(sl<NotificationsRepository>()));
}
