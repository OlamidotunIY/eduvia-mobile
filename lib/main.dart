import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:eduvia_mobile/core/common/cubits/active_lesson_session/active_lesson_session_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_theme/app_theme_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/floating_lesson_session_bar.dart';
import 'package:eduvia_mobile/core/common/widgets/server_waking_overlay.dart';
import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/di/core_injection.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/network/server_wake_coordinator.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/core/rbac/rbac_cubit.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:eduvia_mobile/features/auth/di/auth_injection.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/billing/di/billing_injection.dart';
import 'package:eduvia_mobile/features/classrooms/di/classrooms_injection.dart';
import 'package:eduvia_mobile/features/command_center/di/command_center_injection.dart';
import 'package:eduvia_mobile/features/home/di/home_injection.dart';
import 'package:eduvia_mobile/features/invitations/di/invitations_injection.dart';
import 'package:eduvia_mobile/features/lessons/di/lessons_injection.dart';
import 'package:eduvia_mobile/features/marketplace/di/marketplace_injection.dart';
import 'package:eduvia_mobile/features/messages/di/messages_injection.dart';
import 'package:eduvia_mobile/features/notifications/di/notifications_injection.dart';
import 'package:eduvia_mobile/features/onboarding/di/onboarding_injection.dart';
import 'package:eduvia_mobile/features/profile/di/profile_injection.dart';
import 'package:eduvia_mobile/features/progress/di/progress_injection.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/router/app_router.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.stripePublishableKey.isNotEmpty) {
    Stripe.publishableKey = AppConfig.stripePublishableKey;
    await Stripe.instance.applySettings();
  }
  setupCoreDependencies();
  setupProfileDependencies();
  setupAuthDependencies();
  setupOnboardingDependencies();
  setupMarketplaceDependencies();
  setupLessonsDependencies();
  setupClassroomsDependencies();
  setupMessagesDependencies();
  setupCommandCenterDependencies();
  setupNotificationsDependencies();
  setupHomeDependencies();
  setupBillingDependencies();
  setupInvitationsDependencies();
  setupProgressDependencies();
  await sl<PendingDeepLinkCoordinator>().init();
  runApp(const EduviaApp());
}

class EduviaApp extends StatefulWidget {
  const EduviaApp({super.key});

  @override
  State<EduviaApp> createState() => _EduviaAppState();
}

class _EduviaAppState extends State<EduviaApp> {
  late final AuthBloc _authBloc;
  late final PendingDeepLinkCoordinator _deepLinkCoordinator;
  late final AppRouter _appRouter;
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _deepLinkCoordinator = sl<PendingDeepLinkCoordinator>();
    _authBloc = sl<AuthBloc>()..add(const AuthStarted());
    _appRouter = AppRouter(
      authBloc: _authBloc,
      deepLinkCoordinator: _deepLinkCoordinator,
    );
    unawaited(_initPushListeners());
    unawaited(_initDeepLinks());
  }

  Future<void> _initPushListeners() async {
    if (!sl.isRegistered<PushNotificationService>()) return;
    final pushService = sl<PushNotificationService>();
    pushService.onPushMessage = (message, {required openedFromTap}) {
      if (openedFromTap) {
        final lessonId = message.data['lessonId']?.toString();
        if (lessonId != null && lessonId.isNotEmpty) {
          _appRouter.router.push(LessonsPaths.detail(lessonId));
        } else {
          _appRouter.router.push(HomePaths.notifications);
        }
        return;
      }
      final title = message.notification?.title ?? message.data['title']?.toString();
      final body = message.notification?.body ?? message.data['body']?.toString();
      final ctx = _appRouter.router.routerDelegate.navigatorKey.currentContext;
      if (ctx != null && ctx.mounted && (title != null || body != null)) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              [
                if (title != null && title.isNotEmpty) title,
                if (body != null && body.isNotEmpty) body,
              ].join(': '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            action: SnackBarAction(
              label: 'View',
              onPressed: () => _appRouter.router.push(HomePaths.notifications),
            ),
          ),
        );
      }
    };
    await pushService.initializeListeners();
  }

  Future<void> _initDeepLinks() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _deepLinkCoordinator.handleIncomingUri(initialUri);
      }
    } on Object {
      // Ignore malformed initial links safely.
    }
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _deepLinkCoordinator.handleIncomingUri,
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _appRouter.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AppUserCubit>()),
        BlocProvider.value(value: sl<RbacCubit>()),
        BlocProvider.value(value: sl<AppWorkspaceModeCubit>()),
        BlocProvider.value(value: sl<ActiveLessonSessionCubit>()),
        BlocProvider.value(value: sl<AppThemeCubit>()),
        BlocProvider.value(value: sl<UserSettingsCubit>()),
        BlocProvider.value(value: _authBloc),
      ],
      child: BlocListener<AppUserCubit, AppUserState>(
        listener: (_, state) {
          final user = state is AppUserAuthenticated ? state.user : null;
          sl<RbacCubit>().syncForUser(user);
          sl<AppWorkspaceModeCubit>().syncForUser(user);
          if (user != null) {
            sl<UserSettingsCubit>().load();
          } else {
            sl<UserSettingsCubit>().reset();
          }
        },
        child: BlocBuilder<AppThemeCubit, AppVisualSettings>(
          builder: (context, visual) => MaterialApp.router(
            title: 'Eduvia',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _EduviaScrollBehavior(),
            theme: AppTheme.light(visual),
            darkTheme: AppTheme.dark(visual),
            themeMode: visual.themeMode,
            themeAnimationDuration: visual.reducedMotion
                ? Duration.zero
                : kThemeAnimationDuration,
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  disableAnimations:
                      visual.reducedMotion || media.disableAnimations,
                  highContrast: visual.highContrast || media.highContrast,
                ),
                child: Stack(
                  children: [
                    child,
                    FloatingLessonSessionBar(
                      onReturnToBoard: (lessonId) =>
                          _appRouter.router.push(LessonsPaths.board(lessonId)),
                    ),
                    Positioned.fill(
                      child: ServerWakingOverlay(
                        coordinator: sl<ServerWakeCoordinator>(),
                      ),
                    ),
                  ],
                ),
              );
            },
            routerConfig: _appRouter.router,
          ),
        ),
      ),
    );
  }
}

class _EduviaScrollBehavior extends MaterialScrollBehavior {
  const _EduviaScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
