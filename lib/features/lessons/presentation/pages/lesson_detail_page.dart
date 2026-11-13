import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/common/widgets/schedule_lesson_sheet.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_action_bar.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LessonDetailPage extends StatelessWidget {
  const LessonDetailPage({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;

    if (user == null || orgId == null || orgId.isEmpty) {
      return const Scaffold(
        body: Column(
          children: [
            EduviaHeader(title: 'Lesson', showBackButton: true),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: EduviaEmptyState(
                  icon: Icons.event_note_outlined,
                  title: 'Lesson unavailable',
                  description: 'No active organization context was found.',
                ),
              ),
            ),
          ],
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<LessonDetailBloc>()
        ..add(
          LessonDetailLoadRequested(
            organizationId: orgId,
            lessonId: lessonId,
          ),
        ),
      child: _LessonDetailView(
        user: user,
        organizationId: orgId,
        lessonId: lessonId,
      ),
    );
  }
}

class _LessonDetailView extends StatelessWidget {
  const _LessonDetailView({
    required this.user,
    required this.organizationId,
    required this.lessonId,
  });

  final User user;
  final String organizationId;
  final String lessonId;

  Future<void> _confirmCompleteLesson(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End this lesson?'),
        content: const Text(
          'Ending the lesson moves it to Completed so you can review homework and submit a lesson report.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep live'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('End lesson'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<LessonDetailBloc>().add(
        LessonCompleted(organizationId: organizationId, lessonId: lessonId),
      );
    }
  }

  Future<void> _rescheduleLesson(BuildContext context, Lesson lesson) async {
    final result = await ScheduleLessonSheet.show(
      context,
      title: 'Reschedule lesson',
      submitLabel: 'Save new time',
      initialDateTime: lesson.scheduledAt,
      initialDurationMins: lesson.durationMins,
    );
    if (result == null || !context.mounted) return;
    context.read<LessonDetailBloc>().add(
      LessonRescheduled(
        organizationId: organizationId,
        lessonId: lessonId,
        scheduledAt: result.scheduledAt,
        durationMins: result.durationMins,
      ),
    );
  }

  Future<void> _cancelLesson(BuildContext context) async {
    final reasonController = TextEditingController();
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cancel lesson',
                style: Theme.of(sheetContext).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Share a brief reason so students and parents are notified.',
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'e.g. Rescheduling to next week',
                ),
              ),
              const SizedBox(height: 16),
              EduviaButton(
                label: 'Confirm cancellation',
                variant: EduviaButtonVariant.destructive,
                onPressed: () {
                  final text = reasonController.text.trim();
                  Navigator.of(sheetContext).pop(
                    text.isEmpty ? 'Cancelled by teacher' : text,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
    reasonController.dispose();
    if (reason != null && context.mounted) {
      context.read<LessonDetailBloc>().add(
        LessonCancelled(
          organizationId: organizationId,
          lessonId: lessonId,
          reason: reason,
        ),
      );
    }
  }

  Future<void> _markStudentNoShow(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark student no-show?'),
        content: const Text(
          'This records the lesson as a student no-show and notifies stakeholders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Mark no-show'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<LessonDetailBloc>().add(
        LessonNoShowMarked(
          organizationId: organizationId,
          lessonId: lessonId,
          isStudentNoShow: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Column(
        children: [
          EduviaHeader(
            title: 'Lesson Details',
            showBackButton: true,
            actions: [
              EduviaHeaderIconAction(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh lesson',
                onPressed: () => context.read<LessonDetailBloc>().add(
                  LessonDetailLoadRequested(
                    organizationId: organizationId,
                    lessonId: lessonId,
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: BlocConsumer<LessonDetailBloc, LessonDetailState>(
              listener: (context, state) {
                if (state is LessonDetailLoaded &&
                    state.feedbackMessage != null) {
                  showSnackBar(context, state.feedbackMessage!);
                }
              },
              builder: (context, state) {
                return switch (state) {
                  LessonDetailInitial() ||
                  LessonDetailLoading() => const Loader(),
                  LessonDetailFailure(:final message) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: EduviaErrorBanner(
                      message: message,
                      onRetry: () => context.read<LessonDetailBloc>().add(
                        LessonDetailLoadRequested(
                          organizationId: organizationId,
                          lessonId: lessonId,
                        ),
                      ),
                    ),
                  ),
                  LessonDetailLoaded(:final lesson, :final isSubmitting) =>
                    ListView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      children: [
                        if (user.isParent) ...[
                          const EduviaInfoBanner(
                            message:
                                'Parent view: review session schedule, status, and lesson recap.',
                          ),
                          const SizedBox(height: 16),
                        ],
                        EduviaCard(
                          highlighted: lesson.status.isLive,
                          header: Row(
                            children: [
                              LessonStatusBadge(status: lesson.status),
                              const Spacer(),
                              Text(
                                '${lesson.durationMins} min',
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                LessonDateFormatter.formatDateAndTime(
                                  lesson.scheduledAt,
                                ),
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Ends at ${LessonDateFormatter.formatTimeOnly(lesson.endsAt)}',
                                style: textTheme.bodyMedium,
                              ),
                              if (lesson.cancelledReason != null &&
                                  lesson.cancelledReason!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                EduviaInfoBanner(
                                  icon: Icons.info_outline,
                                  title: 'Cancellation reason',
                                  message: lesson.cancelledReason!,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (lesson.meetLink != null &&
                            lesson.meetLink!.isNotEmpty &&
                            (lesson.status.isLive ||
                                lesson.status.isScheduled)) ...[
                          const SizedBox(height: 14),
                          EduviaCard(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.videocam_outlined,
                                  size: 20,
                                  color: pallet.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Video meeting link ready',
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        lesson.meetLink!,
                                        style: textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copy link',
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: lesson.meetLink!),
                                    );
                                    if (context.mounted) {
                                      showSnackBar(
                                        context,
                                        'Meeting link copied to clipboard.',
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.copy_outlined,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        LessonActionBar(
                          user: user,
                          lesson: lesson,
                          isSubmitting: isSubmitting,
                          onStartLesson: () => context
                              .read<LessonDetailBloc>()
                              .add(
                                LessonStarted(
                                  organizationId: organizationId,
                                  lessonId: lessonId,
                                ),
                              ),
                          onCompleteLesson: () =>
                              _confirmCompleteLesson(context),
                          onRescheduleLesson: () =>
                              _rescheduleLesson(context, lesson),
                          onCancelLesson: () => _cancelLesson(context),
                          onMarkStudentNoShow: () =>
                              _markStudentNoShow(context),
                          onOpenBoard: () =>
                              context.push(LessonsPaths.board(lessonId)),
                        ),
                      ],
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
