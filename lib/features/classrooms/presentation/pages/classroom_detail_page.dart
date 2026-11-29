import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/common/widgets/schedule_lesson_sheet.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_student_tile.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
                    icon: Icons.school_outlined,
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

enum _LessonFilter { all, live, upcoming, past }

class _ClassroomDetailViewState extends State<_ClassroomDetailView> {
  _LessonFilter _filter = _LessonFilter.all;

  bool get _canSchedule =>
      (widget.user.isTeacher || widget.user.isAdmin) &&
      (widget.user.hasPermission('lessons:schedule') ||
          widget.user.activeOrganizationPermissions.isEmpty);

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
    final showLearnersTab = widget.user.isTeacher || widget.user.isAdmin;

    return DefaultTabController(
      length: showLearnersTab ? 3 : 2,
      child: BlocConsumer<ClassroomDetailBloc, ClassroomDetailState>(
        listener: (context, state) {
          if (state is ClassroomDetailLoaded && state.feedbackMessage != null) {
            showSnackBar(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final loaded = state is ClassroomDetailLoaded ? state : null;
          final headerTitle = loaded?.classroom.name ?? 'Classroom';
          final headerSubtitle = loaded == null
              ? null
              : '${LessonDateFormatter.formatDaysOfWeek(loaded.classroom.recurrence.daysOfWeek)} at ${LessonDateFormatter.formatClockTime(loaded.classroom.recurrence.startTime)}';

          final tabs = [
            const EduviaTabItem(label: 'Overview'),
            EduviaTabItem(
              label: 'Lessons',
              badgeCount: loaded?.lessons.length,
            ),
            if (showLearnersTab)
              EduviaTabItem(
                label: 'Learners',
                badgeCount: loaded?.students.length,
              ),
          ];

          return Scaffold(
            floatingActionButton: loaded != null && _canSchedule
                ? FloatingActionButton.extended(
                    heroTag: 'classroom-schedule-fab-${widget.classroomId}',
                    onPressed: loaded.isSubmitting
                        ? null
                        : () => _openScheduleSheet(loaded.classroom),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Schedule lesson'),
                  )
                : null,
            body: Column(
              children: [
                EduviaHeader(
                  title: headerTitle,
                  subtitle: headerSubtitle,
                  showBackButton: true,
                  actions: [
                    if (loaded != null)
                      EduviaBadge(
                        label:
                            '${loaded.classroom.status[0].toUpperCase()}${loaded.classroom.status.substring(1)}',
                        variant: loaded.classroom.isActive
                            ? EduviaBadgeVariant.primarySoft
                            : EduviaBadgeVariant.outline,
                        compact: true,
                      ),
                  ],
                  bottom: loaded != null ? EduviaTabBar(tabs: tabs) : null,
                ),
                Expanded(
                  child: EduviaStateTransition(
                    child: switch (state) {
                      ClassroomDetailInitial() || ClassroomDetailLoading() =>
                        const ClassroomDetailSkeletonView(
                          key: ValueKey('classroom-detail-loading'),
                        ),
                      ClassroomDetailFailure(:final message) => Padding(
                        key: const ValueKey('classroom-detail-error'),
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: SingleChildScrollView(
                            child: EduviaErrorState(
                              message: message,
                              onRetry: () =>
                                  context.read<ClassroomDetailBloc>().add(
                                    ClassroomDetailLoadRequested(
                                      organizationId: widget.organizationId,
                                      classroomId: widget.classroomId,
                                      includeStudents: showLearnersTab,
                                    ),
                                  ),
                              secondaryLabel: 'Go back',
                              onSecondaryAction: () =>
                                  Navigator.of(context).maybePop(),
                            ),
                          ),
                        ),
                      ),
                      ClassroomDetailLoaded() => TabBarView(
                        key: const ValueKey('classroom-detail-loaded'),
                        children: [
                          _OverviewTab(
                            user: widget.user,
                            state: state,
                            canSchedule: _canSchedule,
                            onSchedule: () =>
                                _openScheduleSheet(state.classroom),
                          ),
                          _LessonsTab(
                            lessons: state.lessons,
                            filter: _filter,
                            canSchedule: _canSchedule,
                            onSchedule: () =>
                                _openScheduleSheet(state.classroom),
                            onFilterChanged: (f) =>
                                setState(() => _filter = f),
                            onLessonTap: (lesson) =>
                                context.push(LessonsPaths.detail(lesson.id)),
                          ),
                          if (showLearnersTab) _LearnersTab(state: state),
                        ],
                      ),
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.user,
    required this.state,
    required this.canSchedule,
    required this.onSchedule,
  });

  final User user;
  final ClassroomDetailLoaded state;
  final bool canSchedule;
  final VoidCallback onSchedule;

  Lesson? get _spotlightLesson {
    final live = state.lessons.where((l) => l.status.isLive);
    if (live.isNotEmpty) return live.first;
    final upcoming = state.lessons.where((l) => l.status.isScheduled);
    if (upcoming.isNotEmpty) return upcoming.first;
    return state.lessons.isNotEmpty ? state.lessons.last : null;
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final classroom = state.classroom;
    final spotlight = _spotlightLesson;
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );
    final activeLearners = state.students.where((s) => s.isActive).length;
    final maxSeats = classroom.maxStudents;
    final capacityRatio =
        (maxSeats != null && maxSeats > 0)
            ? (activeLearners / maxSeats).clamp(0.0, 1.0)
            : null;

    final scheduleSummaryCard = EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: pallet.accent,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(
                  Icons.event_repeat_rounded,
                  size: 19,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$days at $time',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${classroom.lessonDurationMins}-minute recurring sessions',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (user.isTeacher && capacityRatio != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Enrolled learners',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
                const Spacer(),
                Text(
                  '$activeLearners / $maxSeats',
                  style: textTheme.labelMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: capacityRatio,
                minHeight: 7,
                backgroundColor: pallet.muted,
                color: pallet.primary,
              ),
            ),
          ],
        ],
      ),
    );

    final detailsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EduviaSectionHeader(title: 'Classroom details'),
        const SizedBox(height: 12),
        EduviaKeyValueCard(
          borderless: true,
          items: [
            EduviaKeyValueItem(
              label: 'Status',
              value:
                  '${classroom.status[0].toUpperCase()}${classroom.status.substring(1)}',
            ),
            EduviaKeyValueItem(label: 'Recurring days', value: days),
            EduviaKeyValueItem(label: 'Start time', value: time),
            EduviaKeyValueItem(
              label: 'Lesson length',
              value: '${classroom.lessonDurationMins} minutes',
            ),
            EduviaKeyValueItem(
              label: 'Timezone',
              value: classroom.recurrence.timezone,
            ),
            if (user.isTeacher && maxSeats != null)
              EduviaKeyValueItem(
                label: 'Capacity',
                value: '$activeLearners of $maxSeats seats filled',
              ),
          ],
        ),
      ],
    );

    final spotlightSection = spotlight != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EduviaSectionHeader(
                title: spotlight.status.isLive
                    ? 'Happening now'
                    : spotlight.status.isScheduled
                    ? 'Next lesson'
                    : 'Recent lesson',
              ),
              const SizedBox(height: 12),
              LessonCard(
                lesson: spotlight,
                borderless: true,
                onTap: () => context.push(LessonsPaths.detail(spotlight.id)),
                trailingAction: EduviaButton(
                  label: spotlight.status.isLive
                      ? (user.isTeacher
                            ? 'Open Lesson Board'
                            : user.isStudent
                            ? 'Join Live Lesson'
                            : 'View Live Status')
                      : 'Open Lesson Details',
                  icon: spotlight.status.isLive
                      ? Icons.draw_outlined
                      : Icons.open_in_new_rounded,
                  size: EduviaButtonSize.sm,
                  onPressed: () {
                    if (spotlight.status.isLive) {
                      context.push(LessonsPaths.board(spotlight.id));
                    } else {
                      context.push(LessonsPaths.detail(spotlight.id));
                    }
                  },
                ),
              ),
            ],
          )
        : EduviaEmptyState(
            compact: true,
            icon: Icons.calendar_today_outlined,
            title: 'No lessons scheduled yet',
            description: canSchedule
                ? 'Schedule your first lesson to open the collaborative whiteboard and classwork flow.'
                : 'Lessons scheduled for this classroom will appear here.',
            actionLabel: canSchedule ? 'Schedule lesson' : null,
            onAction: canSchedule ? onSchedule : null,
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 780;

        if (isWide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user.isParent) ...[
                      const EduviaInfoBanner(
                        message:
                            'Parent view: follow upcoming sessions, live status, and lesson outcomes.',
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              scheduleSummaryCard,
                              Divider(
                                height: 32,
                                thickness: 0.7,
                                color: pallet.border.withValues(alpha: 0.6),
                              ),
                              spotlightSection,
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(flex: 5, child: detailsSection),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (user.isParent) ...[
                    const EduviaInfoBanner(
                      message:
                          'Parent view: follow upcoming sessions, live status, and lesson outcomes.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  scheduleSummaryCard,
                  Divider(
                    height: 32,
                    thickness: 0.7,
                    color: pallet.border.withValues(alpha: 0.6),
                  ),
                  spotlightSection,
                  Divider(
                    height: 36,
                    thickness: 0.7,
                    color: pallet.border.withValues(alpha: 0.6),
                  ),
                  detailsSection,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LessonsTab extends StatelessWidget {
  const _LessonsTab({
    required this.lessons,
    required this.filter,
    required this.canSchedule,
    required this.onSchedule,
    required this.onFilterChanged,
    required this.onLessonTap,
  });

  final List<Lesson> lessons;
  final _LessonFilter filter;
  final bool canSchedule;
  final VoidCallback onSchedule;
  final ValueChanged<_LessonFilter> onFilterChanged;
  final ValueChanged<Lesson> onLessonTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    bool matchesFilter(Lesson lesson, _LessonFilter item) {
      return switch (item) {
        _LessonFilter.all => true,
        _LessonFilter.live => lesson.status.isLive,
        _LessonFilter.upcoming =>
          lesson.status.isScheduled || lesson.scheduledAt.isAfter(now),
        _LessonFilter.past =>
          lesson.status.isEnded || lesson.scheduledAt.isBefore(now),
      };
    }

    final filtered = lessons.where((l) => matchesFilter(l, filter)).toList();

    return Column(
      children: [
        EduviaChipGroup<_LessonFilter>(
          selectedValue: filter,
          onSelected: onFilterChanged,
          options: _LessonFilter.values
              .map(
                (item) => EduviaChipOption(
                  value: item,
                  label: switch (item) {
                    _LessonFilter.all => 'All (${lessons.length})',
                    _LessonFilter.live =>
                      'Live (${lessons.where((l) => matchesFilter(l, _LessonFilter.live)).length})',
                    _LessonFilter.upcoming =>
                      'Upcoming (${lessons.where((l) => matchesFilter(l, _LessonFilter.upcoming)).length})',
                    _LessonFilter.past =>
                      'Past (${lessons.where((l) => matchesFilter(l, _LessonFilter.past)).length})',
                  },
                ),
              )
              .toList(),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: EduviaEmptyState(
                      icon: Icons.event_busy_outlined,
                      title: lessons.isEmpty
                          ? 'No lessons scheduled yet'
                          : 'No lessons match this filter',
                      description: lessons.isEmpty
                          ? 'Schedule a lesson to launch the board and track attendance.'
                          : 'Try switching filters to view other lessons in this classroom.',
                      actionLabel: lessons.isEmpty
                          ? (canSchedule ? 'Schedule lesson' : null)
                          : 'Show all lessons',
                      onAction: lessons.isEmpty
                          ? (canSchedule ? onSchedule : null)
                          : () => onFilterChanged(_LessonFilter.all),
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 24,
                        thickness: 0.7,
                        color: context.pallet.border.withValues(alpha: 0.6),
                      ),
                      itemBuilder: (_, index) {
                        final lesson = filtered[index];
                        return LessonCard(
                          lesson: lesson,
                          borderless: true,
                          onTap: () => onLessonTap(lesson),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _LearnersTab extends StatefulWidget {
  const _LearnersTab({required this.state});

  final ClassroomDetailLoaded state;

  @override
  State<_LearnersTab> createState() => _LearnersTabState();
}

class _LearnersTabState extends State<_LearnersTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final students = widget.state.students;
    final activeCount = students.where((s) => s.isActive).length;
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? students
        : students.where((s) {
            final nameHit = s.displayName.toLowerCase().contains(normalized);
            final emailHit =
                s.email?.toLowerCase().contains(normalized) ?? false;
            return nameHit || emailHit;
          }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: [
            const EduviaInfoBanner(
              message: 'Learner enrollment changes are managed on Eduvia Web.',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                EduviaBadge(
                  label: '$activeCount active learners',
                  variant: EduviaBadgeVariant.primarySoft,
                ),
                const SizedBox(width: 8),
                EduviaBadge(
                  label: '${students.length} total',
                  variant: EduviaBadgeVariant.secondary,
                ),
              ],
            ),
            if (students.length > 5) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search learners by name or email...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? Semantics(
                          button: true,
                          label: 'Clear learner search',
                          child: IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                        )
                      : null,
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (students.isEmpty)
              const EduviaEmptyState(
                icon: Icons.people_outline_rounded,
                title: 'No learners enrolled',
                description:
                    'Enroll students to this classroom from Eduvia Web.',
              )
            else if (filtered.isEmpty)
              EduviaEmptyState(
                compact: true,
                icon: Icons.search_off_rounded,
                title: 'No matching learners',
                description: 'Try searching another name or email address.',
                actionLabel: 'Clear search',
                onAction: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              )
            else
              EduviaGroupedCard(
                borderless: true,
                children: [
                  for (final student in filtered)
                    ClassroomStudentTile(
                      student: student,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
