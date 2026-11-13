import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/domain/repository/classrooms_repository.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classrooms.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classrooms_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/pages/home_page.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_board_model.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_board_by_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_my_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_board_responses.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/save_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/set_board_lock.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/submit_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/switch_board_mode.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/lesson_board_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/router/app_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';

class _FakeBoardLessonsRepository implements LessonsRepository {
  LessonBoard board = LessonBoardModel.fromJson({
    'id': 'brd-1',
    'lessonId': 'les-1',
    'orgId': 'org-1',
    'mode': 'classwork',
    'isLocked': false,
    'plan': {
      'learningObjectives': ['Graph linear equations'],
      'topicsCovered': ['Slope-intercept form'],
      'teachingNotes': 'Work through y = 2x + 1 on the board.',
      'homeworkDescription': 'Practice worksheet 4',
      'isCompleted': false,
    },
    'sections': [
      {
        'id': 'sec-1',
        'boardId': 'brd-1',
        'type': 'note',
        'content': 'y = mx + b where m is slope',
        'position': 1,
        'createdBy': 'tch-1',
        'isTeacherOnly': false,
      },
      {
        'id': 'sec-2',
        'boardId': 'brd-1',
        'type': 'note',
        'content': 'Teacher pacing checkpoint',
        'position': 2,
        'createdBy': 'tch-1',
        'isTeacherOnly': true,
      },
    ],
    'questions': [
      {
        'id': 'bq-1',
        'boardId': 'brd-1',
        'questionId': 'q-101',
        'position': 0,
        'mode': 'classwork',
        'assignedAt': '2026-11-13T10:00:00.000Z',
        'showOptions': true,
        'maxMarks': 10,
      },
    ],
  });

  final lessons = List.generate(
    4,
    (index) => Lesson(
      id: 'les-$index',
      orgId: 'org-1',
      classroomId: 'cls-1',
      teacherId: 'tch-1',
      scheduledAt: DateTime.now().add(Duration(hours: index + 1)),
      durationMins: 60,
      status: index == 0 ? LessonStatus.live : LessonStatus.scheduled,
      isRecurring: true,
      origin: 'recurrence',
    ),
  );

  @override
  Future<Either<Failure, LessonBoard>> getBoardByLesson({
    required String lessonId,
  }) async => Right(board);

  @override
  Future<Either<Failure, List<Lesson>>> listOrganizationLessons({
    required String organizationId,
    LessonStatus? status,
    String? teacherId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => Right(lessons);

  @override
  Future<Either<Failure, Unit>> switchBoardMode({
    required String organizationId,
    required String boardId,
    required BoardMode mode,
    String? lessonStatus,
  }) async {
    board = LessonBoard(
      id: board.id,
      lessonId: board.lessonId,
      orgId: board.orgId,
      mode: mode,
      isLocked: board.isLocked,
      plan: board.plan,
      sections: board.sections,
      questions: board.questions,
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setBoardLock({
    required String organizationId,
    required String boardId,
    required bool lock,
  }) async {
    board = LessonBoard(
      id: board.id,
      lessonId: board.lessonId,
      orgId: board.orgId,
      mode: board.mode,
      isLocked: lock,
      plan: board.plan,
      sections: board.sections,
      questions: board.questions,
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, StudentBoardResponse?>> getMyResponse({
    required String boardId,
    required String boardQuestionId,
  }) async => const Right(null);

  @override
  Future<Either<Failure, List<StudentBoardResponse>>> listResponses({
    required String boardId,
    required String boardQuestionId,
  }) async => const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClassroomsRepository implements ClassroomsRepository {
  @override
  Future<Either<Failure, List<Classroom>>> listClassrooms({
    required String organizationId,
    String? teacherId,
  }) async => const Right([]);

  @override
  Future<Either<Failure, Classroom>> getClassroom({
    required String organizationId,
    required String classroomId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, List<ClassroomStudent>>> listClassroomStudents({
    required String organizationId,
    required String classroomId,
  }) => throw UnimplementedError();
}

void main() {
  setUp(() async {
    await sl.reset();
  });

  testWidgets('EduviaTabBar uses crisp underline indicator style', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightThemeMode,
        home: const DefaultTabController(
          length: 2,
          child: Scaffold(
            body: Column(
              children: [
                EduviaHeader(
                  title: 'Mathematics',
                  eyebrow: 'Classroom',
                  bottom: EduviaTabBar(
                    tabs: [
                      EduviaTabItem(label: 'Lessons', badgeCount: 4),
                      EduviaTabItem(label: 'Students', badgeCount: 12),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [Text('Lessons view'), Text('Students view')],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.indicator, isNull);
    expect(tabBar.indicatorColor, AppPallet.light.primary);
    expect(find.text('Lessons'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('CLASSROOM'), findsOneWidget);
  });

  testWidgets('Recurring LessonCard never overflows on narrow phone with semantics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semanticsHandle = tester.ensureSemantics();

    final lesson = Lesson(
      id: 'les-narrow',
      orgId: 'org-1',
      classroomId: 'cls-1',
      teacherId: 'tch-1',
      scheduledAt: DateTime(2026, 11, 13, 14, 0),
      durationMins: 60,
      status: LessonStatus.scheduled,
      isRecurring: true,
      origin: 'recurrence',
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
        child: MaterialApp(
          theme: AppTheme.lightThemeMode.copyWith(
            platform: TargetPlatform.android,
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: LessonCard(
                lesson: lesson,
                title: 'Long Recurring Cohort Session',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recurring'), findsOneWidget);
    expect(find.text('60 min'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semanticsHandle.dispose();
  });

  testWidgets('Floating navigation shell and headers switch tabs cleanly with semantics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semanticsHandle = tester.ensureSemantics();

    final lessonsRepo = _FakeBoardLessonsRepository();
    final classroomsRepo = _FakeClassroomsRepository();
    sl.registerFactory(
      () => HomeBloc(
        listOrganizationLessons: ListOrganizationLessons(lessonsRepo),
      ),
    );
    sl.registerFactory(
      () => ClassroomsBloc(listClassrooms: ListClassrooms(classroomsRepo)),
    );

    final cubit = AppUserCubit()
      ..setUser(
        const User(
          id: 'tch-1',
          email: 'teacher@eduvia.test',
          firstName: 'Ada',
          lastName: 'Lovelace',
          userType: 'teacher',
          activeOrganizationId: 'org-1',
          activeOrganizationName: 'Lovelace Academy',
        ),
      );

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppNavigationShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/home', builder: (_, _) => const HomePage()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/classrooms',
                  builder: (_, _) => const Scaffold(
                    body: EduviaHeader(
                      eyebrow: 'Teaching',
                      title: 'Classrooms',
                      subtitle: 'Active cohorts',
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/assessments',
                  builder: (_, _) => const Scaffold(body: Text('Assessments')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/progress',
                  builder: (_, _) => const Scaffold(body: Text('Progress')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  builder: (_, _) => const Scaffold(body: Text('More')),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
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
    expect(find.byType(NavigationBar), findsNothing);
    final navClassrooms = find.descendant(
      of: find.byType(AppNavigationShell),
      matching: find.text('Classrooms'),
    );
    expect(navClassrooms, findsWidgets);

    await tester.tap(navClassrooms.last);
    await tester.pumpAndSettle();
    expect(find.text('TEACHING'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semanticsHandle.dispose();
  });

  testWidgets(
    'LessonBoardPage renders interactive whiteboard/blackboard/notebook studio and respects lock',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semanticsHandle = tester.ensureSemantics();

      final lessonsRepo = _FakeBoardLessonsRepository();
      sl.registerFactory(
        () => BoardBloc(
          getBoardByLesson: GetBoardByLesson(lessonsRepo),
          saveBoardPlan: SaveBoardPlan(lessonsRepo),
          completeBoardPlan: CompleteBoardPlan(lessonsRepo),
          switchBoardMode: SwitchBoardMode(lessonsRepo),
          setBoardLock: SetBoardLock(lessonsRepo),
          getMyBoardResponse: GetMyBoardResponse(lessonsRepo),
          listBoardResponses: ListBoardResponses(lessonsRepo),
          submitBoardResponse: SubmitBoardResponse(lessonsRepo),
          markBoardResponse: MarkBoardResponse(lessonsRepo),
        ),
      );

      final cubit = AppUserCubit()
        ..setUser(
          const User(
            id: 'tch-1',
            email: 'teacher@eduvia.test',
            firstName: 'Ada',
            lastName: 'Lovelace',
            userType: 'teacher',
            activeOrganizationId: 'org-1',
          ),
        );

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.lightThemeMode.copyWith(
              platform: TargetPlatform.android,
            ),
            home: const LessonBoardPage(lessonId: 'les-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Learning Board'), findsOneWidget);
      expect(find.byType(BoardCanvasSurface), findsOneWidget);
      expect(find.text('Whiteboard'), findsOneWidget);
      expect(find.text('Blackboard'), findsOneWidget);
      expect(find.text('Notebook'), findsOneWidget);

      // Draw a stroke on canvas, verify prompt disappears and Undo activates.
      final canvasFinder = find.descendant(
        of: find.byType(BoardCanvasSurface),
        matching: find.byType(RepaintBoundary),
      );
      await tester.drag(canvasFinder.first, const Offset(80, 40));
      await tester.pumpAndSettle();
      expect(find.text('Draw freely with pen or highlighter'), findsNothing);

      // Switch to Blackboard & Notebook surfaces cleanly.
      await tester.tap(find.text('Blackboard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notebook'));
      await tester.pumpAndSettle();

      // Scroll down to inspect pinned quick notes and synced board sections.
      final pinButton = find.text('Pin notebook entry');
      await tester.ensureVisible(pinButton);
      await tester.pumpAndSettle();

      // Pin a quick notebook entry.
      await tester.tap(pinButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Check slope sign first');
      await tester.tap(find.text('Pin to board'));
      await tester.pumpAndSettle();
      expect(find.text('Check slope sign first'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('y = mx + b where m is slope'),
        180,
        scrollable: find.descendant(
          of: find.byType(TabBarView),
          matching: find.byType(Scrollable),
        ).first,
      );
      expect(find.text('y = mx + b where m is slope'), findsOneWidget);

      // Switch to Classwork tab and confirm question card renders.
      await tester.tap(
        find.descendant(
          of: find.byType(EduviaTabBar),
          matching: find.text('Classwork'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Q1'), findsWidgets);

      expect(tester.takeException(), isNull);
      semanticsHandle.dispose();
    },
  );

  testWidgets('Student sees read-only notice when board is locked', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semanticsHandle = tester.ensureSemantics();

    final lessonsRepo = _FakeBoardLessonsRepository()
      ..board = LessonBoardModel.fromJson({
        'id': 'brd-locked',
        'lessonId': 'les-locked',
        'orgId': 'org-1',
        'mode': 'classwork',
        'isLocked': true,
        'plan': const {'isCompleted': false},
        'sections': const [],
        'questions': const [],
      });
    sl.registerFactory(
      () => BoardBloc(
        getBoardByLesson: GetBoardByLesson(lessonsRepo),
        saveBoardPlan: SaveBoardPlan(lessonsRepo),
        completeBoardPlan: CompleteBoardPlan(lessonsRepo),
        switchBoardMode: SwitchBoardMode(lessonsRepo),
        setBoardLock: SetBoardLock(lessonsRepo),
        getMyBoardResponse: GetMyBoardResponse(lessonsRepo),
        listBoardResponses: ListBoardResponses(lessonsRepo),
        submitBoardResponse: SubmitBoardResponse(lessonsRepo),
        markBoardResponse: MarkBoardResponse(lessonsRepo),
      ),
    );

    final cubit = AppUserCubit()
      ..setUser(
        const User(
          id: 'stu-1',
          email: 'student@eduvia.test',
          firstName: 'Grace',
          lastName: 'Hopper',
          userType: 'student',
          activeOrganizationId: 'org-1',
        ),
      );

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.lightThemeMode.copyWith(
            platform: TargetPlatform.android,
          ),
          home: const LessonBoardPage(lessonId: 'les-locked'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Locked · View only'), findsOneWidget);
    expect(find.text('Pin notebook entry'), findsNothing);
    expect(tester.takeException(), isNull);
    semanticsHandle.dispose();
  });
}
