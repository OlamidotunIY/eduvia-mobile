import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/messages/data/datasources/messages_realtime_data_source.dart';
import 'package:eduvia_mobile/features/messages/data/datasources/messages_remote_data_source.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';

void setupMessagesDependencies() {
  sl
    ..registerLazySingleton<MessagesRemoteDataSource>(
      () => MessagesRemoteDataSource(sl<ApiClient>()),
    )
    ..registerFactory<MessagesRealtimeDataSource>(
      () => MessagesRealtimeDataSource(sl<SecureStorageService>()),
    )
    ..registerFactory<MessagesBloc>(
      () => MessagesBloc(
        remote: sl<MessagesRemoteDataSource>(),
        realtime: sl<MessagesRealtimeDataSource>(),
      ),
    );
}
