import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/classrooms/data/datasources/classrooms_remote_data_source.dart';
import 'package:eduvia_mobile/features/classrooms/data/repository/classrooms_repository_impl.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/get_classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classroom_students.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classrooms.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classrooms_bloc.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';

void setupClassroomsDependencies() {
  sl
    ..registerLazySingleton<ClassroomsRemoteDataSource>(
      () => ClassroomsRemoteDataSource(sl<ApiClient>()),
    )
    ..registerLazySingleton<ClassroomsRepository>(
      () => ClassroomsRepositoryImpl(sl<ClassroomsRemoteDataSource>()),
    )
    ..registerLazySingleton(() => ListClassrooms(sl<ClassroomsRepository>()))
    ..registerLazySingleton(() => GetClassroom(sl<ClassroomsRepository>()))
    ..registerLazySingleton(
      () => ListClassroomStudents(sl<ClassroomsRepository>()),
    )
    ..registerFactory(
      () => ClassroomsBloc(listClassrooms: sl<ListClassrooms>()),
    )
    ..registerFactory(
      () => ClassroomDetailBloc(
        getClassroom: sl<GetClassroom>(),
        listClassroomStudents: sl<ListClassroomStudents>(),
        lessonsRepository: sl<LessonsRepository>(),
      ),
    );
}
