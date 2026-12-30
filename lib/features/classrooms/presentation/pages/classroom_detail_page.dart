import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_page_header_row.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/common/widgets/schedule_lesson_sheet.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_learner_sheets.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_learners_tab.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_lessons_tab.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_overview_tab.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_settings_tab.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Web-aligned Classroom Detail Hub:
/// Summary header (title + status badge, subtitle, Edit & `•••` actions) ->
/// 4 KPI Stat Cards (Teacher, Learners, Weekly schedule, Duration) ->
/// Web-style underline/pill Tabs (Overview, Lessons, Learners, Settings).
class ClassroomDetailPage extends StatelessWidget {
  const ClassroomDetailPage({super.key, required this.classroomId});

  final String classroomId;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;

    if (user == null || orgId == null || orgId.isEmpty) {
      return Scaffold(
        body: Column(
          children: [
            const EduviaHeader(title: 'Classroom', showBackButton: true),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: EduviaEmptyState(
                    icon: LucideIcons.graduationCap,
                    title: 'Classroom unavailable',
                    description: 'No active organization context was found.',
                    actionLabel: 'Go back',
                    onAction: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<ClassroomDetailBloc>()
        ..add(
          ClassroomDetailLoadRequested(
            organizationId: orgId,
            classroomId: classroomId,
            includeStudents: user.isTeacher || user.isAdmin,
          ),
        ),
      child: _ClassroomDetailView(
        user: user,
        organizationId: orgId,
        classroomId: classroomId,
      ),
    );
  }
}

class _ClassroomDetailView extends StatefulWidget {
  const _ClassroomDetailView({
    required this.user,
    required this.organizationId,
    required this.classroomId,
  });

  final User user;
  final String organizationId;
  final String classroomId;

  @override
  State<_ClassroomDetailView> createState() => _ClassroomDetailViewState();
}

class _ClassroomDetailViewState extends State<_ClassroomDetailView>
    with SingleTickerProviderStateMixin {
  ClassroomLessonFilter _filter = ClassroomLessonFilter.all;
  late final TabController _tabController;

  bool get _isStaff => widget.user.isTeacher || widget.user.isAdmin;
  int get _tabCount => _isStaff ? 4 : 2;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _canSchedule =>
      context.readRbac().canManage(AppFeature.teachingLessonsSchedule);

  Future<void> _openScheduleSheet(Classroom classroom) async {
    final result = await ScheduleLessonSheet.show(
      context,
      title: 'Schedule lesson',
      submitLabel: 'Schedule lesson',
      initialDurationMins: classroom.lessonDurationMins,
    );
    if (result == null || !mounted) return;
    context.read<ClassroomDetailBloc>().add(
      ClassroomLessonScheduled(
        organizationId: widget.organizationId,
        classroomId: widget.classroomId,
        scheduledAt: result.scheduledAt,
        durationMins: result.durationMins,
        teacherId: classroom.primaryTeacherId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<ClassroomDetailBloc, ClassroomDetailState>(
      listener: (context, state) {
        if (state is ClassroomDetailLoaded && state.feedbackMessage != null) {
          showSnackBar(context, state.feedbackMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: switch (state) {
              ClassroomDetailInitial() || ClassroomDetailLoading() => Column(
                children: const [
                  EduviaHeader(title: 'Classroom', showBackButton: true),
                  Expanded(child: ClassroomDetailSkeletonView()),
                ],
              ),
              ClassroomDetailFailure(:final message) => Column(
                children: [
                  const EduviaHeader(title: 'Classroom', showBackButton: true),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: EduviaErrorState(
                          message: message,
                          onRetry: () => context.read<ClassroomDetailBloc>().add(
                            ClassroomDetailLoadRequested(
                              organizationId: widget.organizationId,
                              classroomId: widget.classroomId,
                              includeStudents: _isStaff,
                            ),
                          ),
                          secondaryLabel: 'Go back',
                          onSecondaryAction: () =>
                              Navigator.of(context).maybePop(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              ClassroomDetailLoaded() => Column(
                children: [
                  EduviaHeader(
                    title: state.classroom.name,
                    subtitle: 'Classroom overview & schedule',
                    showBackButton: true,
                    showBottomBorder: true,
                  ),
                  Expanded(
                    child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(
                    child: _buildWebSummaryHeader(
                      context,
                      pallet,
                      textTheme,
                      state,
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickyTabBarDelegate(
                      backgroundColor: pallet.background,
                      borderColor: pallet.border,
                      tabBar: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        labelColor: pallet.primary,
                        unselectedLabelColor: pallet.mutedForeground,
                        indicatorColor: pallet.primary,
                        indicatorWeight: 2.5,
                        labelStyle: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        tabs: [
                          const Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.bookOpen, size: 15),
                                SizedBox(width: 6),
                                Text('Overview'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(LucideIcons.play, size: 15),
                                const SizedBox(width: 6),
                                Text('Lessons (${state.lessons.length})'),
                              ],
                            ),
                          ),
                          if (_isStaff) ...[
                            Tab(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(LucideIcons.users, size: 15),
                                  const SizedBox(width: 6),
                                  Text('Learners (${state.students.length})'),
                                ],
                              ),
                            ),
                            const Tab(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(LucideIcons.settings, size: 15),
                                  SizedBox(width: 6),
                                  Text('Settings'),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    ClassroomOverviewTab(
                      user: widget.user,
                      state: state,
                      canSchedule: _canSchedule,
                      onSchedule: () => _openScheduleSheet(state.classroom),
                      onOpenLearnersTab: _isStaff
                          ? () => _tabController.animateTo(2)
                          : null,
                    ),
                    ClassroomLessonsTab(
                      lessons: state.lessons,
                      filter: _filter,
                      canSchedule: _canSchedule,
                      onSchedule: () => _openScheduleSheet(state.classroom),
                      onFilterChanged: (f) => setState(() => _filter = f),
                      onLessonTap: (lesson) =>
                          context.push(LessonsPaths.detail(lesson.id)),
                    ),
                    if (_isStaff) ...[
                      ClassroomLearnersTab(
                        state: state,
                        onInviteParent: () async {
                          final sent = await showInviteParentSheet(
                            context: context,
                            organizationId: widget.organizationId,
                            classroomId: widget.classroomId,
                            classroomName: state.classroom.name,
                          );
                          if (!sent || !mounted) return;
                          showSnackBar(context, 'Parent invitation sent.');
                          context.read<ClassroomDetailBloc>().add(
                            ClassroomDetailLoadRequested(
                              organizationId: widget.organizationId,
                              classroomId: widget.classroomId,
                              includeStudents: _isStaff,
                            ),
                          );
                        },
                        onEnrollLearners: () async {
                          final enrolled = await showEnrollLearnersSheet(
                            context: context,
                            organizationId: widget.organizationId,
                            classroomId: widget.classroomId,
                            classroomName: state.classroom.name,
                          );
                          if (!enrolled || !mounted) return;
                          showSnackBar(context, 'Learner enrolled in classroom.');
                          context.read<ClassroomDetailBloc>().add(
                            ClassroomDetailLoadRequested(
                              organizationId: widget.organizationId,
                              classroomId: widget.classroomId,
                              includeStudents: _isStaff,
                            ),
                          );
                        },
                      ),
                      ClassroomSettingsTab(state: state),
                    ],
                  ],
                ),
              ),
                  ),
                ],
              ),
            },
          ),
        );
      },
    );
  }

  Widget _buildWebSummaryHeader(
    BuildContext context,
    AppPallet pallet,
    TextTheme textTheme,
    ClassroomDetailLoaded state,
  ) {
    final classroom = state.classroom;
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );
    final activeLearners = state.students.where((s) => s.isActive).length;
    final statusLabel = classroom.status.isNotEmpty
        ? '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}'
        : 'Active';
    final teacherDisplay = classroom.primaryTeacherId.isEmpty
        ? 'Unassigned'
        : (classroom.primaryTeacherId == widget.user.id
            ? '${widget.user.firstName} ${widget.user.lastName}'.trim()
            : 'Lead Teacher');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title + Active badge + Right actions (Edit + •••) strictly justified space-between
          EduviaPageHeaderRow(
            breakpoint: 520,
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      classroom.name,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    EduviaBadge(
                      label: statusLabel,
                      variant: classroom.isActive
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.outline,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  classroom.primaryTeacherId.isEmpty
                      ? 'No teacher assigned'
                      : 'Teacher-led classroom · ${classroom.lessonDurationMins} min',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
            trailing: _isStaff
                ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => _tabController.animateTo(3),
                          icon: const Icon(LucideIcons.pencil, size: 14),
                          label: const Text('Edit classroom'),
                        ),
                        const SizedBox(width: 6),
                        PopupMenuButton<String>(
                          tooltip: 'Classroom options',
                          onSelected: (value) {
                            if (value == 'edit' || value == 'lifecycle') {
                              _tabController.animateTo(3);
                            } else if (value == 'schedule' && _canSchedule) {
                              _openScheduleSheet(classroom);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.pencil, size: 15),
                                  SizedBox(width: 8),
                                  Text('Edit classroom'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'lifecycle',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.settings2, size: 15),
                                  SizedBox(width: 8),
                                  Text('Pause or close'),
                                ],
                              ),
                            ),
                            if (_canSchedule)
                              const PopupMenuItem(
                                value: 'schedule',
                                child: Row(
                                  children: [
                                    Icon(LucideIcons.calendarPlus, size: 15),
                                    SizedBox(width: 8),
                                    Text('Schedule lesson'),
                                  ],
                                ),
                              ),
                          ],
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: pallet.border),
                            ),
                            child: Icon(
                              LucideIcons.ellipsis,
                              size: 16,
                              color: pallet.foreground,
                            ),
                          ),
                        ),
                      ],
                    )
                : null,
          ),
              const SizedBox(height: 16),

              // 4 KPI Summary Cards (Teacher, Learners, Weekly schedule, Duration)
              LayoutBuilder(
                builder: (context, box) {
                  final cols = box.maxWidth >= 760 ? 4 : 2;
                  final tileWidth = (box.maxWidth - (cols - 1) * 10) / cols;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _HeaderStatCard(
                        width: tileWidth,
                        icon: LucideIcons.userRound,
                        label: 'Teacher',
                        value: teacherDisplay,
                      ),
                      _HeaderStatCard(
                        width: tileWidth,
                        icon: LucideIcons.users,
                        label: 'Learners',
                        value: classroom.maxStudents != null
                            ? '$activeLearners / ${classroom.maxStudents} enrolled'
                            : '$activeLearners enrolled',
                      ),
                      _HeaderStatCard(
                        width: tileWidth,
                        icon: LucideIcons.calendarDays,
                        label: 'Weekly schedule',
                        value: '$days · $time',
                      ),
                      _HeaderStatCard(
                        width: tileWidth,
                        icon: LucideIcons.clock3,
                        label: 'Duration',
                        value: '${classroom.lessonDurationMins} minutes',
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
  }
}

class _HeaderStatCard extends StatelessWidget {
  const _HeaderStatCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: pallet.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 15, color: pallet.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: pallet.foreground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  _StickyTabBarDelegate({
    required this.tabBar,
    required this.backgroundColor,
    required this.borderColor,
  });

  final TabBar tabBar;
  final Color backgroundColor;
  final Color borderColor;

  @override
  double get minExtent => tabBar.preferredSize.height + 1;

  @override
  double get maxExtent => tabBar.preferredSize.height + 1;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar ||
      backgroundColor != oldDelegate.backgroundColor;
}
