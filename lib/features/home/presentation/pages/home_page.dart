import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_header_bar.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_loaded_body.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/router/paths/command_center_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Main Home dashboard page coordinating auth/workspace gates and rendering
/// [HomeHeaderBar] + [HomeLoadedBody], with a Phone-only AI FAB on Home.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;

    if (user == null) {
      return const Column(
        children: [
          EduviaHeader(title: 'Home'),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: EduviaEmptyState(
                  icon: Icons.person_outline_rounded,
                  title: 'Signed out',
                  description: 'Sign in to view your schedule and lessons.',
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (orgId == null || orgId.isEmpty) {
      return Column(
        children: [
          HomeHeaderBar(user: user),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: EduviaEmptyState(
                  icon: Icons.apartment_outlined,
                  title: 'No active workspace',
                  description: user.organizations.isNotEmpty
                      ? 'Choose one of your organizations from the switcher above to load your classrooms and schedule.'
                      : 'Choose or finish setting up an organization on Eduvia Web to sync your classrooms and lessons.',
                  actionLabel: user.organizations.isNotEmpty
                      ? 'Switch workspace'
                      : 'Account overview',
                  onAction: () => user.organizations.isNotEmpty
                      ? showOrganizationSwitcherSheet(context, user)
                      : context.go(MorePaths.more),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return BlocProvider(
      key: ValueKey('home-org-$orgId'),
      create: (_) =>
          sl<HomeBloc>()..add(HomeLoadRequested(organizationId: orgId)),
      child: _HomeView(user: user, organizationId: orgId),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.user, required this.organizationId});

  final User user;
  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final bloc = context.read<HomeBloc>();
    final isPhone = context.isCompact;
    final showMobileAiFab =
        isPhone && context.watchCanView(AppFeature.aiCommandCenter);

    final content = BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final lessons = state is HomeLoaded ? state.lessons : const <Lesson>[];
        final notifications = state is HomeLoaded
            ? state.notifications
            : const <AppNotification>[];
        final unreadCount =
            state is HomeLoaded ? state.unreadNotificationsCount : 0;

        return Column(
          children: [
            HomeHeaderBar(
              user: user,
              lessons: lessons,
              notifications: notifications,
              unreadCount: unreadCount,
              onMarkAllRead: () => bloc.add(const HomeMarkNotificationsRead()),
              onMarkOneRead: (id) =>
                  bloc.add(HomeMarkNotificationsRead(notificationId: id)),
            ),
            Expanded(
              child: RefreshIndicator(
                color: pallet.primary,
                onRefresh: () async {
                  bloc.add(HomeLoadRequested(organizationId: organizationId));
                  await bloc.stream.firstWhere(
                    (next) => next is HomeLoaded || next is HomeFailure,
                  );
                },
                child: switch (state) {
                  HomeInitial() || HomeLoading() => SingleChildScrollView(
                    key: const ValueKey('home-loading'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      isPhone ? 20 : 24,
                      16,
                      isPhone ? 20 : 24,
                      32,
                    ),
                    child: const HomeSkeletonView(),
                  ),
                  HomeFailure(:final message) => Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: SingleChildScrollView(
                        key: const ValueKey('home-error'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                        child: EduviaErrorState(
                          message: message,
                          onRetry: () => bloc.add(
                            HomeLoadRequested(organizationId: organizationId),
                          ),
                        ),
                      ),
                    ),
                  ),
                  HomeLoaded() => HomeLoadedBody(
                    key: const ValueKey('home-loaded'),
                    user: user,
                    state: state,
                  ),
                },
              ),
            ),
          ],
        );
      },
    );

    if (!showMobileAiFab) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppPallet.transparent,
      body: content,
      floatingActionButton: FloatingActionButton(
        heroTag: 'home_ai_command_center_fab',
        tooltip: 'AI Command Center',
        backgroundColor: pallet.primary,
        foregroundColor: pallet.primaryForeground,
        elevation: 3,
        onPressed: () => context.push(CommandCenterPaths.commandCenter),
        child: const Icon(Icons.auto_awesome_rounded),
      ),
    );
  }
}
