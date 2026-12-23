import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';

void setupBillingDependencies() {
  sl.registerLazySingleton(() => BillingRemoteDataSource(sl()));
}
