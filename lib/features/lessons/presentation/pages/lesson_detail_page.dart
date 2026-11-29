import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_action_bar.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Lesson Overview & Lifecycle Hub with borderless, paddingless cards that
/// blend into the page background, clean divider separation, and zero glow.
class LessonDetailPage extends StatefulWidget {
  const LessonDetailPage({
    super.key,
    required this.lessonId,
    this.initialLesson,
  });

  final String lessonId;
  final Lesson? initialLesson;

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  LessonDetailBloc? _bloc;

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  LessonDetailBloc _ensureBloc(String orgId) {
    return _bloc ??= sl<LessonDetailBloc>()
      ..add(
        LessonDetailLoadRequested(
          organizationId: orgId,
          lessonId: widget.lessonId,
        ),
      );
  }

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final wd = weekdays[(local.weekday - 1).clamp(0, 6)];
    final mo = months[(local.month - 1).clamp(0, 11)];
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$wd, ${local.day} $mo ${local.year} · $hh:$mm';
  }

  String _boardCtaLabel(Lesson lesson) {
    if (lesson.status.isLive) return 'Open Live Board';
    if (lesson.status.isEnded) return 'Review Board & Work';
    return 'Open Learning Board';
  }

  Future<void> _showRescheduleDialog(
    BuildContext context,
    LessonDetailBloc bloc,
    Lesson lesson,
  ) async {
    var pickedDate = lesson.scheduledAt.toLocal();
    var duration = lesson.durationMins;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Reschedule Lesson'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(_formatDateTime(pickedDate)),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: pickedDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 7)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date == null || !context.mounted) return;
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(pickedDate),
                  );
                  if (time == null) return;
                  setDialogState(() {
                    pickedDate = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                  });
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: duration,
                decoration: const InputDecoration(labelText: 'Duration'),
                items: const [30, 45, 60, 90, 120]
                    .map(
                      (m) => DropdownMenuItem(value: m, child: Text('$m mins')),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => duration = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      bloc.add(
        LessonRescheduled(
          organizationId: lesson.orgId,
          lessonId: lesson.id,
          scheduledAt: pickedDate.toUtc(),
          durationMins: duration,
        ),
      );
    }
  }

  Future<void> _showCancelDialog(
    BuildContext context,
    LessonDetailBloc bloc,
    Lesson lesson,
  ) async {
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Lesson'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Reason for cancelling…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(
              reasonCtrl.text.trim().isEmpty
                  ? 'Cancelled by teacher'
                  : reasonCtrl.text.trim(),
            ),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
    reasonCtrl.dispose();

    if (reason != null && reason.isNotEmpty) {
      bloc.add(
        LessonCancelled(
          organizationId: lesson.orgId,
          lessonId: lesson.id,
          reason: reason,
        ),
      );
    }
  }

  Future<void> _showNoShowDialog(
    BuildContext context,
    LessonDetailBloc bloc,
    Lesson lesson,
  ) async {
    final choice = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Report No-Show'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Student No-Show'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Teacher No-Show'),
          ),
        ],
      ),
    );

    if (choice != null) {
      bloc.add(
        LessonNoShowMarked(
          organizationId: lesson.orgId,
          lessonId: lesson.id,
          isStudentNoShow: choice,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final state = cubit.state;
      return state is AppUserAuthenticated ? state.user : null;
    });
    final orgId =
        widget.initialLesson?.orgId ?? user?.activeOrganizationId ?? '';
    final isTeacher = (user?.isTeacher ?? false) || (user?.isAdmin ?? false);
    final bloc = _ensureBloc(orgId);

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: BlocConsumer<LessonDetailBloc, LessonDetailState>(
          listener: (context, state) {
            if (state is LessonDetailLoaded && state.feedbackMessage != null) {
              showSnackBar(context, state.feedbackMessage!);
            }
          },
          builder: (context, state) {
            final loaded = state is LessonDetailLoaded ? state : null;
            final headerSubtitle = loaded == null
                ? null
                : (loaded.lesson.isRecurring
                      ? 'Recurring classroom session'
                      : 'Single lesson session');

            return Column(
              children: [
                EduviaHeader(
                  title: 'Lesson Details',
                  subtitle: headerSubtitle,
                  showBackButton: true,
                  actions: [
                    if (loaded != null)
                      LessonStatusBadge(status: loaded.lesson.status),
                  ],
                ),
                Expanded(
                  child: switch (state) {
                    LessonDetailInitial() || LessonDetailLoading() =>
                      const LessonDetailSkeletonView(),
                    LessonDetailFailure(:final message) => Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: EduviaErrorState(
                          message: message,
                          onRetry: () => bloc.add(
                            LessonDetailLoadRequested(
                              organizationId: orgId,
                              lessonId: widget.lessonId,
                            ),
                          ),
                          secondaryLabel: 'Go back',
                          onSecondaryAction: () =>
                              Navigator.of(context).maybePop(),
                        ),
                      ),
                    ),
                    LessonDetailLoaded() => _LessonDetailBody(
                      user: user,
                      loaded: state,
                      isTeacher: isTeacher,
                      formatter: _formatDateTime,
                      boardCtaLabel: _boardCtaLabel(state.lesson),
                      onOpenBoard: () => context.push(
                        LessonsPaths.board(state.lesson.id),
                        extra: state.lesson,
                      ),
                      onStartLesson: () => bloc.add(
                        LessonStarted(
                          organizationId: state.lesson.orgId,
                          lessonId: state.lesson.id,
                        ),
                      ),
                      onCompleteLesson: () => bloc.add(
                        LessonCompleted(
                          organizationId: state.lesson.orgId,
                          lessonId: state.lesson.id,
                        ),
                      ),
                      onRescheduleLesson: () =>
                          _showRescheduleDialog(context, bloc, state.lesson),
                      onCancelLesson: () =>
                          _showCancelDialog(context, bloc, state.lesson),
                      onMarkNoShow: () =>
                          _showNoShowDialog(context, bloc, state.lesson),
                      onRefresh: () async {
                        bloc.add(
                          LessonDetailLoadRequested(
                            organizationId: state.lesson.orgId,
                            lessonId: state.lesson.id,
                          ),
                        );
                      },
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LessonDetailBody extends StatelessWidget {
  const _LessonDetailBody({
    required this.user,
    required this.loaded,
    required this.isTeacher,
    required this.formatter,
    required this.boardCtaLabel,
    required this.onOpenBoard,
    required this.onStartLesson,
    required this.onCompleteLesson,
    required this.onRescheduleLesson,
    required this.onCancelLesson,
    required this.onMarkNoShow,
    required this.onRefresh,
  });

  final dynamic user;
  final LessonDetailLoaded loaded;
  final bool isTeacher;
  final String Function(DateTime) formatter;
  final String boardCtaLabel;
  final VoidCallback onOpenBoard;
  final VoidCallback onStartLesson;
  final VoidCallback onCompleteLesson;
  final VoidCallback onRescheduleLesson;
  final VoidCallback onCancelLesson;
  final VoidCallback onMarkNoShow;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final lesson = loaded.lesson;
    final board = loaded.board;

    final divider = Divider(
      height: 36,
      thickness: 0.7,
      color: pallet.border.withValues(alpha: 0.65),
    );

    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroOverviewCard(
          lesson: lesson,
          formattedSchedule: formatter(lesson.scheduledAt),
          ctaLabel: boardCtaLabel,
          onOpenBoard: onOpenBoard,
        ),
        if (user != null) ...[
          divider,
          LessonActionBar(
            user: user,
            lesson: lesson,
            isSubmitting: loaded.isSubmitting,
            onStartLesson: onStartLesson,
            onCompleteLesson: onCompleteLesson,
            onRescheduleLesson: onRescheduleLesson,
            onCancelLesson: onCancelLesson,
            onMarkStudentNoShow: onMarkNoShow,
            onOpenBoard: onOpenBoard,
          ),
        ],
        divider,
        _LessonContentCard(
          board: board,
          isTeacher: isTeacher,
          onOpenBoard: onOpenBoard,
        ),
      ],
    );

    final sideColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MetadataAndTimelineCard(
          lesson: lesson,
          board: board,
          formatter: formatter,
        ),
        if (lesson.meetLink != null && lesson.meetLink!.trim().isNotEmpty) ...[
          divider,
          _MeetLinkCard(meetLink: lesson.meetLink!),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= 840;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              isExpanded ? 28 : 20,
              16,
              isExpanded ? 28 : 20,
              36,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: isExpanded
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 8, child: mainColumn),
                          const SizedBox(width: 28),
                          Expanded(flex: 4, child: sideColumn),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          mainColumn,
                          divider,
                          sideColumn,
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroOverviewCard extends StatelessWidget {
  const _HeroOverviewCard({
    required this.lesson,
    required this.formattedSchedule,
    required this.ctaLabel,
    required this.onOpenBoard,
  });

  final Lesson lesson;
  final String formattedSchedule;
  final String ctaLabel;
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);

    return EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              LessonStatusBadge(status: lesson.status),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pallet.muted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${lesson.durationMins} mins',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pallet.muted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  lesson.origin,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            formattedSchedule,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            lesson.isRecurring ? 'Recurring classroom session' : 'Single lesson',
            style: theme.textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
          ),
          const SizedBox(height: 16),
          EduviaButton(
            label: ctaLabel,
            icon: Icons.draw_outlined,
            onPressed: onOpenBoard,
          ),
        ],
      ),
    );
  }
}

class _LessonContentCard extends StatelessWidget {
  const _LessonContentCard({
    required this.board,
    required this.isTeacher,
    required this.onOpenBoard,
  });

  final LessonBoard? board;
  final bool isTeacher;
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final plan = board?.plan;
    final questions = board?.questions ?? const [];
    final sections =
        board?.visibleSections(includeTeacherOnly: isTeacher) ?? const [];

    return EduviaGroupedCard(
      borderless: true,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Lesson Plan', style: theme.textTheme.titleMedium),
                  ),
                  if (plan != null)
                    EduviaBadge(
                      label: plan.isCompleted ? 'Completed' : 'Draft',
                      variant: plan.isCompleted
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.secondary,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (plan == null ||
                  (plan.learningObjectives.isEmpty &&
                      plan.topicsCovered.isEmpty &&
                      (plan.homeworkDescription?.isEmpty ?? true)))
                Text(
                  isTeacher
                      ? 'No objectives or topics added yet. Open the board plan drawer to add them.'
                      : 'Your teacher has not posted plan notes yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                )
              else ...[
                if (plan.learningObjectives.isNotEmpty) ...[
                  Text('Objectives', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 6),
                  for (final obj in plan.learningObjectives.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $obj', style: theme.textTheme.bodySmall),
                    ),
                  const SizedBox(height: 8),
                ],
                if (plan.topicsCovered.isNotEmpty) ...[
                  Text('Topics Covered', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final topic in plan.topicsCovered)
                        EduviaBadge(
                          label: topic,
                          variant: EduviaBadgeVariant.secondary,
                          compact: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (plan.homeworkDescription != null &&
                    plan.homeworkDescription!.isNotEmpty) ...[
                  Text('Homework', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text(
                    plan.homeworkDescription!,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('On the Board', style: theme.textTheme.titleMedium),
                  ),
                  EduviaBadge(
                    label: '${questions.length} Q · ${sections.length} Notes',
                    variant: EduviaBadgeVariant.secondary,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (questions.isEmpty && sections.isEmpty)
                Text(
                  'No questions or notes pinned to the board yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                )
              else ...[
                for (var i = 0; i < questions.take(3).length; i++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pallet.muted,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        EduviaBadge(
                          label: 'Q${i + 1}',
                          variant: EduviaBadgeVariant.primarySoft,
                          compact: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            questions[i].question?.stem ??
                                'Attached question (${questions[i].maxMarks} pts)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: pallet.foreground,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (sections.isNotEmpty)
                  Text(
                    '${sections.length} pinned board note(s) & material(s)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
              ],
              const SizedBox(height: 14),
              EduviaButton(
                label: 'Launch Board Workspace',
                variant: EduviaButtonVariant.outline,
                size: EduviaButtonSize.sm,
                onPressed: onOpenBoard,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetadataAndTimelineCard extends StatelessWidget {
  const _MetadataAndTimelineCard({
    required this.lesson,
    required this.board,
    required this.formatter,
  });

  final Lesson lesson;
  final LessonBoard? board;
  final String Function(DateTime) formatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pallet = context.pallet;

    return EduviaGroupedCard(
      borderless: true,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Board State', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              if (board == null)
                Text(
                  'Board initializes when you open it.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    EduviaBadge(
                      label: 'Mode: ${board!.mode.label}',
                      variant: EduviaBadgeVariant.secondary,
                    ),
                    EduviaBadge(
                      label: board!.isLocked ? 'Locked' : 'Unlocked',
                      variant: board!.isLocked
                          ? EduviaBadgeVariant.destructive
                          : EduviaBadgeVariant.primarySoft,
                    ),
                  ],
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Timeline', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              EduviaKeyValueRow(
                label: 'Scheduled',
                value: formatter(lesson.scheduledAt),
              ),
              if (lesson.startedAt != null) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Started',
                  value: formatter(lesson.startedAt!),
                ),
              ],
              if (lesson.completedAt != null) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Completed',
                  value: formatter(lesson.completedAt!),
                ),
              ],
              if (lesson.reportedAt != null) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Reported',
                  value: formatter(lesson.reportedAt!),
                ),
              ],
              if (lesson.cancelledReason != null &&
                  lesson.cancelledReason!.isNotEmpty) ...[
                const SizedBox(height: 10),
                EduviaKeyValueRow(
                  label: 'Reason',
                  value: lesson.cancelledReason!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MeetLinkCard extends StatelessWidget {
  const _MeetLinkCard({required this.meetLink});

  final String meetLink;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return EduviaCard(
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Video Call Link', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            meetLink,
            style: theme.textTheme.bodySmall?.copyWith(color: pallet.primary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          EduviaButton(
            label: 'Copy Meeting Link',
            variant: EduviaButtonVariant.outline,
            icon: Icons.copy_rounded,
            size: EduviaButtonSize.sm,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: meetLink));
              showSnackBar(context, 'Meeting link copied to clipboard.');
            },
          ),
        ],
      ),
    );
  }
}
