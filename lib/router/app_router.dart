import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/device_verification_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/sign_up_page.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/pages/classroom_detail_page.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/pages/classrooms_page.dart';
import 'package:eduvia_mobile/features/command_center/presentation/pages/command_center_page.dart';
import 'package:eduvia_mobile/features/home/presentation/pages/home_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/calendar_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/lesson_board_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/lesson_detail_page.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/pages/messages_page.dart';
import 'package:eduvia_mobile/features/messages/presentation/pages/messages_room_page.dart';
import 'package:eduvia_mobile/features/splash/presentation/pages/splash_page.dart';
import 'package:eduvia_mobile/router/app_navigation_shell.dart';
import 'package:eduvia_mobile/router/app_route_placeholder_page.dart';
import 'package:eduvia_mobile/router/auth_refresh_notifier.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:eduvia_mobile/router/paths/calendar_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/command_center_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:eduvia_mobile/router/paths/messages_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:eduvia_mobile/router/paths/splash_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter({required AuthBloc authBloc}) : _authBloc = authBloc {
    _authRefreshNotifier = AuthRefreshNotifier(authBloc);
    router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: SplashPaths.splash,
      refreshListenable: _authRefreshNotifier,
      redirect: _redirect,
      routes: [
        GoRoute(
          path: SplashPaths.splash,
          name: 'splash',
          builder: (_, _) => const SplashPage(),
        ),
        GoRoute(
          path: AuthPaths.login,
          name: 'login',
          builder: (_, _) => const LoginPage(),
        ),
        GoRoute(
          path: AuthPaths.signUp,
          name: 'signUp',
          builder: (_, _) => const SignUpPage(),
        ),
        GoRoute(
          path: AuthPaths.forgotPassword,
          name: 'forgotPassword',
          builder: (_, _) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: AuthPaths.deviceVerification,
          name: 'deviceVerification',
          builder: (_, _) => const DeviceVerificationPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppNavigationShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              navigatorKey: _homeNavigatorKey,
              routes: [
                GoRoute(
                  path: HomePaths.home,
                  name: 'home',
                  builder: (_, _) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _classroomsNavigatorKey,
              routes: [
                GoRoute(
                  path: ClassroomsPaths.classrooms,
                  name: 'classrooms',
                  builder: (_, _) => const ClassroomsPage(),
                  routes: [
                    GoRoute(
                      path: ClassroomsRouteSegments.classroomDetail,
                      name: 'classroomDetail',
                      builder: (_, state) => ClassroomDetailPage(
                        classroomId: state.pathParameters['classroomId'] ?? '',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _assessmentsNavigatorKey,
              routes: [
                GoRoute(
                  path: MessagesPaths.messages,
                  name: 'messages',
                  builder: (_, _) => const MessagesPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _progressNavigatorKey,
              routes: [
                GoRoute(
                  path: CalendarPaths.calendar,
                  name: 'calendar',
                  builder: (context, _) {
                    final userState = context.watch<AppUserCubit>().state;
                    final isParent = userState is AppUserAuthenticated &&
                        userState.user.isParent;
                    return isParent
                        ? const AppRoutePlaceholderPage(
                            title: 'Reports & Progress',
                            kind: AppShellPlaceholderKind.progress,
                          )
                        : const CalendarPage();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _moreNavigatorKey,
              routes: [
                GoRoute(
                  path: MorePaths.more,
                  name: 'more',
                  builder: (_, _) => const AppRoutePlaceholderPage(
                    title: 'More',
                    kind: AppShellPlaceholderKind.more,
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: CommandCenterPaths.commandCenter,
          name: 'commandCenter',
          builder: (_, _) => const CommandCenterPage(),
        ),
        GoRoute(
          path: MessagesPaths.roomPattern,
          name: 'messageRoom',
          builder: (_, state) {
            final extra = state.extra;
            return MessagesRoomPage(
              conversationId: state.pathParameters['conversationId'] ?? '',
              initialConversation: extra is ChatConversation ? extra : null,
            );
          },
        ),
        GoRoute(
          path: LessonsPaths.lessonDetail,
          name: 'lessonDetail',
          builder: (_, state) => LessonDetailPage(
            lessonId: state.pathParameters['lessonId'] ?? '',
          ),
          routes: [
            GoRoute(
              path: LessonsRouteSegments.lessonBoard,
              name: 'lessonBoard',
              builder: (_, state) => LessonBoardPage(
                lessonId: state.pathParameters['lessonId'] ?? '',
              ),
            ),
          ],
        ),
      ],
    );
  }

  final AuthBloc _authBloc;
  final _rootNavigatorKey = GlobalKey<NavigatorState>();
  final _homeNavigatorKey = GlobalKey<NavigatorState>();
  final _classroomsNavigatorKey = GlobalKey<NavigatorState>();
  final _assessmentsNavigatorKey = GlobalKey<NavigatorState>();
  final _progressNavigatorKey = GlobalKey<NavigatorState>();
  final _moreNavigatorKey = GlobalKey<NavigatorState>();
  late final AuthRefreshNotifier _authRefreshNotifier;
  late final GoRouter router;

  static const _publicAuthPaths = {
    AuthPaths.login,
    AuthPaths.signUp,
    AuthPaths.forgotPassword,
    AuthPaths.resetPassword,
  };

  String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    final isOnSplash = location == SplashPaths.splash;
    final isOnPublicAuth = _publicAuthPaths.contains(location);
    final isOnDeviceVerification = location == AuthPaths.deviceVerification;

    return switch (_authBloc.state) {
      Authenticated() =>
        isOnSplash || isOnPublicAuth || isOnDeviceVerification
            ? HomePaths.home
            : null,
      DeviceVerificationPending() =>
        isOnDeviceVerification ? null : AuthPaths.deviceVerification,
      RegistrationVerificationPending() =>
        isOnPublicAuth ? null : AuthPaths.signUp,
      Unauthenticated() =>
        isOnPublicAuth
            ? null
            : AuthPaths.login,
      AuthInitial() => isOnSplash ? null : SplashPaths.splash,
      AuthLoading() => null,
    };
  }

  void dispose() {
    router.dispose();
    _authRefreshNotifier.dispose();
  }
}
