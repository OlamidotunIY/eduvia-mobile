import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/command_center/data/datasources/command_center_remote_data_source.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';

void setupCommandCenterDependencies() {
  sl
    ..registerLazySingleton<CommandCenterRemoteDataSource>(
      () => CommandCenterRemoteDataSource(sl<ApiClient>()),
    )
    ..registerFactory<CommandCenterBloc>(
      () => CommandCenterBloc(sl<CommandCenterRemoteDataSource>()),
    );
}
