import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/common/widgets/schedule_lesson_sheet.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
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
      return const Scaffold(
        body: Column(
          children: [
            EduviaHeader(title: 'Classroom', showBackButton: true),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: EduviaEmptyState(
                  icon: Icons.school_outlined,
                  title: 'Classroom unavailable',
                  description: 'No active organization context was found.',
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
              : '${LessonDateFormatter.formatDaysOfWeek(loaded.classroom.recurrence.daysOfWeek)} · ${LessonDateFormatter.formatClockTime(loaded.classroom.recurrence.startTime)}';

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
                    icon: const Icon(Icons.add),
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
                  child: switch (state) {
                    ClassroomDetailInitial() || ClassroomDetailLoading() =>
                      const Loader(),
                    ClassroomDetailFailure(:final message) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: EduviaErrorBanner(
                        message: message,
                        onRetry: () => context.read<ClassroomDetailBloc>().add(
                          ClassroomDetailLoadRequested(
                            organizationId: widget.organizationId,
                            classroomId: widget.classroomId,
                            includeStudents: showLearnersTab,
                          ),
                        ),
                      ),
                    ),
                    ClassroomDetailLoaded() => TabBarView(
                      children: [
                        _OverviewTab(user: widget.user, state: state),
                        _LessonsTab(
                          lessons: state.lessons,
                          filter: _filter,
                          onFilterChanged: (f) => setState(() => _filter = f),
                          onLessonTap: (lesson) =>
                              context.push(LessonsPaths.detail(lesson.id)),
                        ),
                        if (showLearnersTab) _LearnersTab(state: state),
                      ],
                    ),
                  },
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
  const _OverviewTab({required this.user, required this.state});

  final User user;
  final ClassroomDetailLoaded state;

  Lesson? get _spotlightLesson {
    final live = state.lessons.where((l) => l.status.isLive);
    if (live.isNotEmpty) return live.first;
    final upcoming = state.lessons.where((l) => l.status.isScheduled);
    if (upcoming.isNotEmpty) return upcoming.first;
    return state.lessons.isNotEmpty ? state.lessons.last : null;
  }

  @override
  Widget build(BuildContext context) {
    final classroom = state.classroom;
    final spotlight = _spotlightLesson;
    final days = LessonDateFormatter.formatDaysOfWeek(
      classroom.recurrence.daysOfWeek,
    );
    final time = LessonDateFormatter.formatClockTime(
      classroom.recurrence.startTime,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
      children: [
        if (user.isParent) ...[
          const EduviaInfoBanner(
            message:
                'Parent view: follow upcoming sessions, live status, and lesson outcomes.',
          ),
          const SizedBox(height: 16),
        ],
        if (spotlight != null) ...[
          EduviaSectionHeader(
            title: spotlight.status.isLive
                ? 'Happening now'
                : spotlight.status.isScheduled
                ? 'Next lesson'
                : 'Recent lesson',
          ),
          const SizedBox(height: 10),
          LessonCard(
            lesson: spotlight,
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
                  : Icons.open_in_new,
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
          const SizedBox(height: 20),
        ],
        const EduviaSectionHeader(title: 'Schedule & details'),
        const SizedBox(height: 10),
        EduviaKeyValueCard(
          items: [
            EduviaKeyValueItem(label: 'Status', value: classroom.status),
            EduviaKeyValueItem(label: 'Recurring days', value: '$days · $time'),
            EduviaKeyValueItem(
              label: 'Lesson length',
              value: '${classroom.lessonDurationMins} minutes',
            ),
            EduviaKeyValueItem(
              label: 'Timezone',
              value: classroom.recurrence.timezone,
            ),
            if (user.isTeacher && classroom.maxStudents != null)
              EduviaKeyValueItem(
                label: 'Enrolled learners',
                value:
                    '${state.students.where((s) => s.isActive).length} / ${classroom.maxStudents}',
              ),
          ],
        ),
      ],
    );
  }
}

class _LessonsTab extends StatelessWidget {
  const _LessonsTab({
    required this.lessons,
    required this.filter,
    required this.onFilterChanged,
    required this.onLessonTap,
  });

  final List<Lesson> lessons;
  final _LessonFilter filter;
  final ValueChanged<_LessonFilter> onFilterChanged;
  final ValueChanged<Lesson> onLessonTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final filtered = lessons.where((lesson) {
      return switch (filter) {
        _LessonFilter.all => true,
        _LessonFilter.live => lesson.status.isLive,
        _LessonFilter.upcoming =>
          lesson.status.isScheduled || lesson.scheduledAt.isAfter(now),
        _LessonFilter.past =>
          lesson.status.isEnded || lesson.scheduledAt.isBefore(now),
      };
    }).toList();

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
                    _LessonFilter.live => 'Live',
                    _LessonFilter.upcoming => 'Upcoming',
                    _LessonFilter.past => 'Past',
                  },
                ),
              )
              .toList(),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: EduviaEmptyState(
                    icon: Icons.event_busy_outlined,
                    title: 'No lessons match this filter',
                    description:
                        'Scheduled, live, and past lessons for this classroom will appear here.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final lesson = filtered[index];
                    return LessonCard(
                      lesson: lesson,
                      onTap: () => onLessonTap(lesson),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _LearnersTab extends StatelessWidget {
  const _LearnersTab({required this.state});

  final ClassroomDetailLoaded state;

  @override
  Widget build(BuildContext context) {
    final activeCount = state.students.where((s) => s.isActive).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        const EduviaInfoBanner(
          message: 'Learner enrollment changes are managed on Eduvia Web.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            EduviaBadge(
              label: '$activeCount active learners',
              variant: EduviaBadgeVariant.primarySoft,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.students.isEmpty)
          const EduviaEmptyState(
            icon: Icons.people_outline,
            title: 'No learners enrolled',
            description: 'Enroll students to this classroom from Eduvia Web.',
          )
        else
          ...state.students.map(
            (student) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClassroomStudentTile(student: student),
            ),
          ),
      ],
    );
  }
}
