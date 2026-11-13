import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
            child: Padding(
              padding: EdgeInsets.all(20),
              child: EduviaEmptyState(
                icon: Icons.person_outline,
                title: 'Signed out',
                description: 'Sign in to view your schedule and lessons.',
              ),
            ),
          ),
        ],
      );
    }

    if (orgId == null || orgId.isEmpty) {
      return Column(
        children: [
          _buildHomeHeader(context, user),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: EduviaEmptyState(
                  icon: Icons.apartment_outlined,
                  title: 'No active organization',
                  description:
                      'Select or complete your organization setup on Eduvia Web to view today\'s lessons.',
                ),
              ),
            ),
          ),
        ],
      );
    }

    return BlocProvider(
      create: (_) => sl<HomeBloc>()..add(HomeLoadRequested(organizationId: orgId)),
      child: _HomeView(user: user, organizationId: orgId),
    );
  }

  static Widget _buildHomeHeader(BuildContext context, User user) {
    final roleLabel = switch (user.role) {
      UserRole.teacher => 'Teacher',
      UserRole.student => 'Student',
      UserRole.parent => 'Parent',
      UserRole.admin => 'Admin',
      UserRole.pending => 'Member',
    };
    final orgName = user.activeOrganizationName;
    final subtitle = (orgName != null && orgName.isNotEmpty)
        ? '$roleLabel · $orgName'
        : roleLabel;

    return EduviaHeader(
      leading: EduviaProfileHeaderContent(
        name: user.displayName.isEmpty ? user.email : user.displayName,
        subtitle: subtitle,
        onTap: () => context.go(MorePaths.more),
      ),
      actions: [
        EduviaHeaderIconAction(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          showDot: true,
          onPressed: () => showSnackBar(
            context,
            'Notifications inbox is coming in the next step.',
          ),
        ),
      ],
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.user, required this.organizationId});

  final User user;
  final String organizationId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomePage._buildHomeHeader(context, user),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<HomeBloc>().add(
                HomeLoadRequested(organizationId: organizationId),
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    return switch (state) {
                      HomeInitial() || HomeLoading() => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Loader(),
                      ),
                      HomeFailure(:final message) => EduviaErrorBanner(
                        message: message,
                        onRetry: () => context.read<HomeBloc>().add(
                          HomeLoadRequested(organizationId: organizationId),
                        ),
                      ),
                      HomeLoaded() => _HomeLoadedBody(user: user, state: state),
                    };
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeLoadedBody extends StatelessWidget {
  const _HomeLoadedBody({required this.user, required this.state});

  final User user;
  final HomeLoaded state;

  @override
  Widget build(BuildContext context) {
    final live = state.liveLessons;
    final upcoming = state.upcomingLessons;
    final recent = state.recentLessons;

    if (state.lessons.isEmpty) {
      return EduviaEmptyState(
        icon: Icons.calendar_today_outlined,
        title: user.isTeacher
            ? 'No lessons scheduled yet'
            : 'No upcoming lessons',
        description: user.isTeacher
            ? 'Open a classroom to schedule a lesson and launch your learning board.'
            : 'Scheduled and live lessons for your classrooms will appear here.',
        actionLabel: user.isParent ? 'View Children' : 'Browse Classrooms',
        onAction: () => context.go(ClassroomsPaths.classrooms),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: EduviaStatTile(
                icon: Icons.podcasts_outlined,
                label: 'Live now',
                value: '${live.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: EduviaStatTile(
                icon: Icons.schedule_outlined,
                label: 'Upcoming',
                value: '${upcoming.length}',
              ),
            ),
          ],
        ),
        if (live.isNotEmpty) ...[
          const SizedBox(height: 20),
          const EduviaSectionHeader(title: 'Live now'),
          const SizedBox(height: 10),
          ...live.map(
            (lesson) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LessonCard(
                lesson: lesson,
                onTap: () => context.push(LessonsPaths.detail(lesson.id)),
                trailingAction: EduviaButton(
                  label: user.isTeacher
                      ? 'Open Live Board'
                      : user.isStudent
                      ? 'Join Live Lesson'
                      : 'View Live Status',
                  icon: Icons.draw_outlined,
                  size: EduviaButtonSize.sm,
                  onPressed: () => context.push(LessonsPaths.board(lesson.id)),
                ),
              ),
            ),
          ),
        ],
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 20),
          EduviaSectionHeader(
            title: 'Upcoming lessons',
            actionLabel: 'Classrooms',
            onAction: () => context.go(ClassroomsPaths.classrooms),
          ),
          const SizedBox(height: 10),
          ...upcoming
              .take(5)
              .map(
                (lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LessonCard(
                    lesson: lesson,
                    onTap: () => context.push(LessonsPaths.detail(lesson.id)),
                  ),
                ),
              ),
        ],
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 20),
          const EduviaSectionHeader(title: 'Recent sessions'),
          const SizedBox(height: 10),
          ...recent.map(
            (lesson) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LessonCard(
                lesson: lesson,
                onTap: () => context.push(LessonsPaths.detail(lesson.id)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
