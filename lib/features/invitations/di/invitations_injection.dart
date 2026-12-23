import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/invitations/data/datasources/invitations_remote_data_source.dart';

void setupInvitationsDependencies() {
  sl.registerLazySingleton(() => InvitationsRemoteDataSource(sl()));
}
