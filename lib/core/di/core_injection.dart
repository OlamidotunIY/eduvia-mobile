import 'package:eduvia_mobile/core/common/cubits/active_lesson_session/active_lesson_session_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_theme/app_theme_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/device/device_fingerprint_service.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/server_wake_coordinator.dart';
import 'package:eduvia_mobile/core/network/storage_upload_service.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/core/rbac/rbac_cubit.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

void setupCoreDependencies() {
  sl
    ..registerLazySingleton(() => const FlutterSecureStorage())
    ..registerLazySingleton(() => SecureStorageService(sl()))
    ..registerLazySingleton(() => const Uuid())
    ..registerLazySingleton(() => DeviceFingerprintService(sl(), sl()))
    ..registerLazySingleton(ServerWakeCoordinator.new)
    ..registerLazySingleton(
      () => ApiClient(
        sl(),
        deviceFingerprint: sl(),
        serverWakeCoordinator: sl(),
      ),
    )
    ..registerLazySingleton(() => StorageUploadService(sl()))
    ..registerLazySingleton(
      () => PushNotificationService(client: sl(), storage: sl()),
    )
    ..registerLazySingleton(() => AppThemeCubit(sl()))
    ..registerLazySingleton(AppUserCubit.new)
    ..registerLazySingleton(RbacCubit.new)
    ..registerLazySingleton(() => AppWorkspaceModeCubit(sl()))
    ..registerLazySingleton(ActiveLessonSessionCubit.new)
    ..registerLazySingleton(() => PendingDeepLinkCoordinator(storage: sl()));
}
