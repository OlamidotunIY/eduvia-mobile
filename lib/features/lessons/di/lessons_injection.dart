import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/lessons/data/datasources/lessons_remote_data_source.dart';
import 'package:eduvia_mobile/features/lessons/data/repository/lessons_repository_impl.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/cancel_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_board_by_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_my_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_board_responses.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_classroom_lessons.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_lesson_no_show.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/reschedule_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/save_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/schedule_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/set_board_lock.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/start_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/submit_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/switch_board_mode.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';

void setupLessonsDependencies() {
  sl
    ..registerLazySingleton<LessonsRemoteDataSource>(
      () => LessonsRemoteDataSource(sl<ApiClient>()),
    )
    ..registerLazySingleton<LessonsRepository>(
      () => LessonsRepositoryImpl(sl<LessonsRemoteDataSource>()),
    )
    ..registerLazySingleton(() => ListClassroomLessons(sl<LessonsRepository>()))
    ..registerLazySingleton(
      () => ListOrganizationLessons(sl<LessonsRepository>()),
    )
    ..registerLazySingleton(() => GetLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => ScheduleLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => RescheduleLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => StartLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => CompleteLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => CancelLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => MarkLessonNoShow(sl<LessonsRepository>()))
    ..registerLazySingleton(() => GetBoardByLesson(sl<LessonsRepository>()))
    ..registerLazySingleton(() => SaveBoardPlan(sl<LessonsRepository>()))
    ..registerLazySingleton(() => CompleteBoardPlan(sl<LessonsRepository>()))
    ..registerLazySingleton(() => SwitchBoardMode(sl<LessonsRepository>()))
    ..registerLazySingleton(() => SetBoardLock(sl<LessonsRepository>()))
    ..registerLazySingleton(() => GetMyBoardResponse(sl<LessonsRepository>()))
    ..registerLazySingleton(() => ListBoardResponses(sl<LessonsRepository>()))
    ..registerLazySingleton(() => SubmitBoardResponse(sl<LessonsRepository>()))
    ..registerLazySingleton(() => MarkBoardResponse(sl<LessonsRepository>()))
    ..registerFactory(
      () => LessonDetailBloc(
        getLesson: sl<GetLesson>(),
        startLesson: sl<StartLesson>(),
        completeLesson: sl<CompleteLesson>(),
        rescheduleLesson: sl<RescheduleLesson>(),
        cancelLesson: sl<CancelLesson>(),
        markLessonNoShow: sl<MarkLessonNoShow>(),
      ),
    )
    ..registerFactory(
      () => BoardBloc(
        getBoardByLesson: sl<GetBoardByLesson>(),
        saveBoardPlan: sl<SaveBoardPlan>(),
        completeBoardPlan: sl<CompleteBoardPlan>(),
        switchBoardMode: sl<SwitchBoardMode>(),
        setBoardLock: sl<SetBoardLock>(),
        getMyBoardResponse: sl<GetMyBoardResponse>(),
        listBoardResponses: sl<ListBoardResponses>(),
        submitBoardResponse: sl<SubmitBoardResponse>(),
        markBoardResponse: sl<MarkBoardResponse>(),
      ),
    );
}
