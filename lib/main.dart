import 'package:eduvia_mobile/core/common/cubits/app_theme/app_theme_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/di/core_injection.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:eduvia_mobile/features/auth/di/auth_injection.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/di/classrooms_injection.dart';
import 'package:eduvia_mobile/features/command_center/di/command_center_injection.dart';
import 'package:eduvia_mobile/features/home/di/home_injection.dart';
import 'package:eduvia_mobile/features/lessons/di/lessons_injection.dart';
import 'package:eduvia_mobile/features/marketplace/di/marketplace_injection.dart';
import 'package:eduvia_mobile/features/messages/di/messages_injection.dart';
import 'package:eduvia_mobile/features/notifications/di/notifications_injection.dart';
import 'package:eduvia_mobile/features/onboarding/di/onboarding_injection.dart';
import 'package:eduvia_mobile/features/profile/di/profile_injection.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
  runApp(const EduviaApp());
}

class EduviaApp extends StatefulWidget {
  const EduviaApp({super.key});

  @override
  State<EduviaApp> createState() => _EduviaAppState();
}

class _EduviaAppState extends State<EduviaApp> {
  late final AuthBloc _authBloc;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthStarted());
    _appRouter = AppRouter(authBloc: _authBloc);
  }

  @override
  void dispose() {
    _appRouter.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AppUserCubit>()),
        BlocProvider.value(value: sl<AppWorkspaceModeCubit>()),
        BlocProvider.value(value: sl<AppThemeCubit>()),
        BlocProvider.value(value: sl<UserSettingsCubit>()),
        BlocProvider.value(value: _authBloc),
      ],
      child: BlocListener<AppUserCubit, AppUserState>(
        listener: (_, state) {
          final user = state is AppUserAuthenticated ? state.user : null;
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
                child: child,
              );
            },
            routerConfig: _appRouter.router,
          ),
        ),
      ),
    );
  }
}
