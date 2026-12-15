import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_quick_action_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_active_classrooms_strip.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_schedule_feed_section.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_spotlight_lesson_card.dart';
import 'package:eduvia_mobile/router/paths/assessments_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Loaded scroll body for [HomePage], composing spotlight lesson, quick
/// workspace tools, KPI tiles, active classrooms, and the schedule feed.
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
    final pallet = context.pallet;
    final user = widget.user;
    final state = widget.state;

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

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
      children: [
        if (primaryLesson != null) ...[
          HomeSpotlightLessonCard(
            lesson: primaryLesson,
            isTeacher: user.isTeacher,
          ),
          divider,
        ],

        EduviaSectionHeader(
          title: 'Workspace Tools',
          subtitle: user.activeOrganizationName ?? 'Quick access across Eduvia',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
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
            const SizedBox(width: 10),
            Expanded(
              child: EduviaQuickActionTile(
                icon: Icons.assignment_outlined,
                label: user.isParent ? 'Reports' : 'Assessments',
                onTap: () => context.go(AssessmentsPaths.assessments),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: EduviaQuickActionTile(
                icon: Icons.insights_rounded,
                label: 'Progress',
                onTap: () => context.go(ProgressPaths.progress),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        Row(
          children: [
            Expanded(
              child: EduviaStatTile(
                icon: Icons.sensors_rounded,
                label: 'Live',
                value: '${live.length}',
                highlighted: live.isNotEmpty,
                onTap: () => context.go(ClassroomsPaths.classrooms),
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
                onTap: () => context.go(ClassroomsPaths.classrooms),
              ),
            ),
          ],
        ),

        if (activeClassrooms.isNotEmpty) ...[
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
