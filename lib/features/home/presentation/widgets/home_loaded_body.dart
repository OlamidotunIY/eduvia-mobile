import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_quick_action_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_active_classrooms_strip.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_schedule_feed_section.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_spotlight_lesson_card.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_tablet_sidebar.dart';
import 'package:eduvia_mobile/router/paths/calendar_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/messages_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Loaded body for [HomePage].
/// - On **Phone** (`isCompact`): single-column scroll view with bottom FAB clearance.
/// - On **Tablet** (`!isCompact`): two-view layout (~70–75% main content +
///   ~25–30% context sidebar) so screen real estate is utilized cleanly.
class HomeLoadedBody extends StatefulWidget {
  const HomeLoadedBody({
    super.key,
    required this.user,
    required this.state,
  });

  final User user;
  final HomeLoaded state;

  @override
  State<HomeLoadedBody> createState() => _HomeLoadedBodyState();
}

class _HomeLoadedBodyState extends State<HomeLoadedBody> {
  HomeScheduleTab _scheduleTab = HomeScheduleTab.upcoming;

  @override
  Widget build(BuildContext context) {
    final isTablet = !context.isCompact;
    if (isTablet) {
      return _buildTabletTwoPane(context);
    }
    return _buildMobileSingleColumn(context);
  }

  Widget _buildTabletTwoPane(BuildContext context) {
    final pallet = context.pallet;
    final user = widget.user;
    final state = widget.state;

    final live = state.liveLessons;
    final upcoming = state.upcomingLessons;
    final recent = state.recentLessons;
    final activeClassrooms = state.classrooms
        .where((c) => c.isActive)
        .take(6)
        .toList();

    final primaryLesson = live.isNotEmpty
        ? live.first
        : (upcoming.isNotEmpty ? upcoming.first : null);
    final upcomingTabList = live.isNotEmpty
        ? upcoming.take(8).toList()
        : upcoming.skip(1).take(8).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final sidebarWidth = (constraints.maxWidth * 0.28).clamp(260.0, 340.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
                children: [
                  if (primaryLesson != null) ...[
                    HomeSpotlightLessonCard(
                      lesson: primaryLesson,
                      isTeacher: user.isTeacher,
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (primaryLesson == null &&
                      upcomingTabList.isEmpty &&
                      recent.isEmpty)
                    EduviaEmptyState(
                      icon: Icons.calendar_today_outlined,
                      title: 'Your calendar is clear',
                      description: user.isTeacher
                          ? 'Open any classroom to schedule your next live lesson.'
                          : 'No upcoming lessons are scheduled yet. Open Classrooms to check recent boards.',
                      actionLabel: 'Open Classrooms',
                      onAction: () => context.go(ClassroomsPaths.classrooms),
                    )
                  else
                    HomeScheduleFeedSection(
                      selectedTab: _scheduleTab,
                      onTabChanged: (next) =>
                          setState(() => _scheduleTab = next),
                      upcomingLessons: upcomingTabList,
                      recentLessons: recent,
                    ),
                ],
              ),
            ),
            Container(
              width: 1,
              color: pallet.border.withValues(alpha: 0.55),
            ),
            SizedBox(
              width: sidebarWidth,
              child: HomeTabletSidebar(
                user: user,
                state: state,
                activeClassrooms: activeClassrooms,
                onFocusUpcoming: () =>
                    setState(() => _scheduleTab = HomeScheduleTab.upcoming),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileSingleColumn(BuildContext context) {
    final pallet = context.pallet;
    final user = widget.user;
    final state = widget.state;
    final rbac = context.watchRbac();
    final hasAiFab = rbac.canView(AppFeature.aiCommandCenter);

    final live = state.liveLessons;
    final upcoming = state.upcomingLessons;
    final recent = state.recentLessons;
    final activeClassrooms = state.classrooms
        .where((c) => c.isActive)
        .take(5)
        .toList();

    final primaryLesson = live.isNotEmpty
        ? live.first
        : (upcoming.isNotEmpty ? upcoming.first : null);
    final upcomingTabList = live.isNotEmpty
        ? upcoming.take(5).toList()
        : upcoming.skip(1).take(5).toList();

    final divider = Divider(
      height: 32,
      thickness: 0.7,
      color: pallet.border.withValues(alpha: 0.6),
    );

    final quickTools = <Widget>[
      if (rbac.canView(AppFeature.teachingClassrooms))
        Expanded(
          child: EduviaQuickActionTile(
            icon: Icons.school_outlined,
            label: user.isStudent
                ? 'Learning'
                : user.isParent
                    ? 'Children'
                    : 'Classrooms',
            onTap: () => context.go(ClassroomsPaths.classrooms),
          ),
        ),
      if (rbac.canView(AppFeature.teachingLessons))
        Expanded(
          child: EduviaQuickActionTile(
            icon: Icons.calendar_month_outlined,
            label: 'Calendar',
            onTap: () => context.go(CalendarPaths.calendar),
          ),
        ),
      if (rbac.canView(AppFeature.communicationMessages))
        Expanded(
          child: EduviaQuickActionTile(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Messages',
            onTap: () => context.go(MessagesPaths.messages),
          ),
        ),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20, 18, 20, hasAiFab ? 96 : 36),
      children: [
        if (primaryLesson != null) ...[
          HomeSpotlightLessonCard(
            lesson: primaryLesson,
            isTeacher: user.isTeacher,
          ),
          divider,
        ],

        if (quickTools.isNotEmpty) ...[
          EduviaSectionHeader(
            title: 'Workspace Tools',
            subtitle:
                user.activeOrganizationName ?? 'Quick access across Eduvia',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < quickTools.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                quickTools[i],
              ],
            ],
          ),
          const SizedBox(height: 22),
        ],

        Row(
          children: [
            Expanded(
              child: EduviaStatTile(
                icon: Icons.sensors_rounded,
                label: 'Live',
                value: '${live.length}',
                highlighted: live.isNotEmpty,
                onTap: rbac.canView(AppFeature.teachingClassrooms)
                    ? () => context.go(ClassroomsPaths.classrooms)
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: EduviaStatTile(
                icon: Icons.event_outlined,
                label: 'Upcoming',
                value: '${upcoming.length}',
                onTap: () => setState(
                  () => _scheduleTab = HomeScheduleTab.upcoming,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: EduviaStatTile(
                icon: Icons.layers_outlined,
                label: state.classrooms.isNotEmpty ? 'Classes' : 'Recent',
                value: state.classrooms.isNotEmpty
                    ? '${state.classrooms.length}'
                    : '${recent.length}',
                onTap: rbac.canView(AppFeature.teachingClassrooms)
                    ? () => context.go(ClassroomsPaths.classrooms)
                    : null,
              ),
            ),
          ],
        ),

        if (rbac.canView(AppFeature.teachingClassrooms) &&
            activeClassrooms.isNotEmpty) ...[
          const SizedBox(height: 26),
          HomeActiveClassroomsStrip(classrooms: activeClassrooms),
        ],

        if (primaryLesson == null &&
            upcomingTabList.isEmpty &&
            recent.isEmpty) ...[
          const SizedBox(height: 24),
          EduviaEmptyState(
            icon: Icons.calendar_today_outlined,
            title: 'Your calendar is clear',
            description: user.isTeacher
                ? 'Open any classroom to schedule your next live lesson.'
                : 'No upcoming lessons are scheduled yet. Open Classrooms to check recent boards.',
            actionLabel: 'Open Classrooms',
            onAction: () => context.go(ClassroomsPaths.classrooms),
          ),
        ] else ...[
          const SizedBox(height: 28),
          HomeScheduleFeedSection(
            selectedTab: _scheduleTab,
            onTabChanged: (next) => setState(() => _scheduleTab = next),
            upcomingLessons: upcomingTabList,
            recentLessons: recent,
          ),
        ],
      ],
    );
  }
}
