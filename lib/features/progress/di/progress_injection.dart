/// Purpose:
///   Registers Student Progress & Mastery Graph dependencies in the service locator.
///
/// Responsibilities:
///   - Expose `ProgressRemoteDataSource` as a lazy singleton backed by `ApiClient`.
///
/// Non-responsibilities:
///   - Does not hold UI state.
///
/// Collaborators:
///   - Called from `lib/main.dart` during bootstrap.
library;

import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/progress/data/datasources/progress_remote_data_source.dart';

void setupProgressDependencies() {
  sl.registerLazySingleton(() => ProgressRemoteDataSource(sl()));
}
