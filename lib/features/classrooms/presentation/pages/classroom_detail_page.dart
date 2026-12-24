import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/common/widgets/schedule_lesson_sheet.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_learners_tab.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_lessons_tab.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_overview_tab.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Classroom Detail Hub composing [EduviaHeader], [EduviaTabBar], and the
/// Overview, Lessons, and Learners tabs.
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

class _ClassroomDetailViewState extends State<_ClassroomDetailView> {
  ClassroomLessonFilter _filter = ClassroomLessonFilter.all;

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
                          ClassroomOverviewTab(
                            user: widget.user,
                            state: state,
                            canSchedule: _canSchedule,
                            onSchedule: () =>
                                _openScheduleSheet(state.classroom),
                          ),
                          ClassroomLessonsTab(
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
                          if (showLearnersTab)
                            ClassroomLearnersTab(state: state),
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
