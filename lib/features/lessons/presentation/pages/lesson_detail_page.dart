import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_detail/lesson_detail_body.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_detail/lesson_detail_dialogs.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Lesson Overview & Lifecycle Hub composing [EduviaHeader], state gates, and
/// [LessonDetailBody].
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

  String _boardCtaLabel(Lesson lesson) {
    if (lesson.isCurrentlyLiveNow()) return 'Join Live Lesson';
    if (lesson.status.isEnded) return 'Review Lesson';
    return 'Join Lesson';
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
                  showBottomBorder: true,
                  actions: [
                    if (loaded != null)
                      LessonStatusBadge(
                        status: loaded.lesson.isCurrentlyLiveNow()
                            ? loaded.lesson.status
                            : (loaded.lesson.status.isLive
                                  ? LessonStatus.scheduled
                                  : loaded.lesson.status),
                      ),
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
                    LessonDetailLoaded() => LessonDetailBody(
                      user: user,
                      loaded: state,
                      isTeacher: isTeacher,
                      formatter: formatLessonDateTime,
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
                      onRescheduleLesson: () => showLessonRescheduleDialog(
                        context,
                        bloc,
                        state.lesson,
                      ),
                      onCancelLesson: () =>
                          showLessonCancelDialog(context, bloc, state.lesson),
                      onMarkNoShow: () =>
                          showLessonNoShowDialog(context, bloc, state.lesson),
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
