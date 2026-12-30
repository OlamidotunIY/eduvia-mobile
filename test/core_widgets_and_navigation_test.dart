import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/rbac/rbac_cubit.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/get_classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classroom_students.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/pages/classroom_detail_page.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/pages/home_page.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/cancel_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_lesson_no_show.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/reschedule_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/start_lesson.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/lesson_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';

class _FakeClassroomsRepo implements ClassroomsRepository {
  final classroom = Classroom(
    id: 'cls-1',
    organizationId: 'org-1',
    name: 'Grade 5 Math',
    subjectId: 'sub-1',
    primaryTeacherId: 't-1',
    status: 'active',
    lessonDurationMins: 60,
    recurrence: ClassroomRecurrence(
      daysOfWeek: const [1, 3],
      startTime: '14:00',
      timezone: 'UTC',
      intervalWeeks: 1,
      effectiveFrom: DateTime(2026, 1, 1),
    ),
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  @override
  Future<Either<Failure, Classroom>> getClassroom({
    required String organizationId,
    required String classroomId,
  }) async => Right(classroom);

  @override
  Future<Either<Failure, List<ClassroomStudent>>> listClassroomStudents({
    required String organizationId,
    required String classroomId,
  }) async => const Right([]);

  @override
  Future<Either<Failure, List<Classroom>>> listClassrooms({
    required String organizationId,
    String? teacherId,
  }) async => Right([classroom]);
}

class _FakeLessonsRepo implements LessonsRepository {
  final lesson = Lesson(
    id: 'les-1',
    orgId: 'org-1',
    classroomId: 'cls-1',
    teacherId: 't-1',
    scheduledAt: DateTime.now().add(const Duration(hours: 2)),
    durationMins: 60,
    status: LessonStatus.scheduled,
    isRecurring: true,
    origin: 'recurrence',
    meetLink: 'https://meet.example.com/abc',
  );

  @override
  Future<Either<Failure, Lesson>> getLesson({
    required String organizationId,
    required String lessonId,
  }) async => Right(lesson);

  @override
  Future<Either<Failure, List<Lesson>>> listClassroomLessons({
    required String organizationId,
    required String classroomId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => Right([lesson]);

  @override
  Future<Either<Failure, List<Lesson>>> listOrganizationLessons({
    required String organizationId,
    LessonStatus? status,
    String? teacherId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => Right([lesson]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('core reusable widgets render together cleanly', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightThemeMode,
        home: DefaultTabController(
          length: 2,
          child: Scaffold(
            body: Column(
              children: [
                EduviaHeader(
                  leading: const EduviaProfileHeaderContent(
                    name: 'Ada Lovelace',
                    subtitle: 'Teacher · Acme Academy',
                  ),
                  actions: [
                    EduviaHeaderIconAction(
                      icon: Icons.notifications_none_rounded,
                      tooltip: 'Notifications',
                      showDot: true,
                      onPressed: () {},
                    ),
                  ],
                  bottom: const EduviaTabBar(
                    tabs: [
                      EduviaTabItem(label: 'Overview'),
                      EduviaTabItem(label: 'Lessons', badgeCount: 3),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      EduviaCard(
                        highlighted: true,
                        header: const Row(
                          children: [
                            EduviaAvatar(name: 'Ada Lovelace'),
                            SizedBox(width: 8),
                            EduviaBadge(
                              label: 'Live',
                              variant: EduviaBadgeVariant.primary,
                            ),
                          ],
                        ),
                        footer: EduviaButton(
                          label: 'Join Session',
                          onPressed: () => tapped = true,
                        ),
                        child: const EduviaKeyValueCard(
                          items: [
                            EduviaKeyValueItem(label: 'Duration', value: '60m'),
                          ],
                        ),
                      ),
                      EduviaChipGroup<String>(
                        selectedValue: 'all',
                        options: const [
                          EduviaChipOption(value: 'all', label: 'All'),
                          EduviaChipOption(value: 'live', label: 'Live'),
                        ],
                        onSelected: (_) {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('AL'), findsNWidgets(2));
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Lessons'), findsOneWidget);

    await tester.tap(find.text('Join Session'));
    expect(tapped, isTrue);
  });

  testWidgets(
    'Home header profile + notifications and navigation to LessonDetailPage succeed with semantics',
    (tester) async {
      final handle = tester.ensureSemantics();
      await sl.reset();

      final classroomsRepo = _FakeClassroomsRepo();
      final lessonsRepo = _FakeLessonsRepo();

      sl.registerFactory(
        () => HomeBloc(
          listOrganizationLessons: ListOrganizationLessons(lessonsRepo),
        ),
      );
      sl.registerFactory(
        () => ClassroomDetailBloc(
          getClassroom: GetClassroom(classroomsRepo),
          listClassroomStudents: ListClassroomStudents(classroomsRepo),
          lessonsRepository: lessonsRepo,
        ),
      );
      sl.registerFactory(
        () => LessonDetailBloc(
          getLesson: GetLesson(lessonsRepo),
          startLesson: StartLesson(lessonsRepo),
          completeLesson: CompleteLesson(lessonsRepo),
          rescheduleLesson: RescheduleLesson(lessonsRepo),
          cancelLesson: CancelLesson(lessonsRepo),
          markLessonNoShow: MarkLessonNoShow(lessonsRepo),
        ),
      );

      final cubit = AppUserCubit()
        ..setUser(
          const User(
            id: 'u-1',
            email: 't@eduvia.test',
            firstName: 'Ada',
            lastName: 'Lovelace',
            userType: 'teacher',
            activeOrganizationId: 'org-1',
            activeOrganizationName: 'Acme Academy',
          ),
        );

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => Scaffold(
              body: shell,
              bottomNavigationBar: NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: shell.goBranch,
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
                  NavigationDestination(
                    icon: Icon(Icons.school),
                    label: 'Classrooms',
                  ),
                ],
              ),
            ),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/home',
                    builder: (_, _) => const HomePage(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/classrooms/cls-1',
                    builder: (_, _) =>
                        const ClassroomDetailPage(classroomId: 'cls-1'),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/lessons/:lessonId',
            builder: (_, state) => LessonDetailPage(
              lessonId: state.pathParameters['lessonId'] ?? '',
            ),
          ),
        ],
      );

      final rbacCubit = RbacCubit();
      addTearDown(rbacCubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: rbacCubit),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightThemeMode.copyWith(
              platform: TargetPlatform.android,
            ),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
      expect(find.text('Next scheduled lesson'), findsOneWidget);

      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();

      expect(find.text('Lesson Details'), findsOneWidget);
      expect(find.byTooltip('Lesson actions'), findsOneWidget);
      await tester.tap(find.byTooltip('Lesson actions'));
      await tester.pumpAndSettle();
      expect(find.text('Start lesson'), findsOneWidget);

      handle.dispose();
    },
  );

  testWidgets('EduviaErrorState classifies errors and exposes technical drawer cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightThemeMode,
        home: Scaffold(
          body: EduviaErrorState(
            message: 'SocketException: Connection timed out',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Connection interrupted'), findsOneWidget);
    expect(find.text('View technical details'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
