import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classrooms.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:eduvia_mobile/features/notifications/domain/repositories/notifications_repository.dart';

void setupHomeDependencies() {
  sl.registerFactory<HomeBloc>(
    () => HomeBloc(
      listOrganizationLessons: sl<ListOrganizationLessons>(),
      listClassrooms: sl.isRegistered<ListClassrooms>()
          ? sl<ListClassrooms>()
          : null,
      notificationsRepository: sl.isRegistered<NotificationsRepository>()
          ? sl<NotificationsRepository>()
          : null,
    ),
  );
}
