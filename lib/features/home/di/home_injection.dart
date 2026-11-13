import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';

void setupHomeDependencies() {
  sl.registerFactory<HomeBloc>(
    () => HomeBloc(listOrganizationLessons: sl<ListOrganizationLessons>()),
  );
}
