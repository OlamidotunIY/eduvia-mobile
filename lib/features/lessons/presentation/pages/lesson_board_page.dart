import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_mode_bar.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_plan_section.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonBoardPage extends StatelessWidget {
  const LessonBoardPage({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Learning Board')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EduviaEmptyState(
            icon: Icons.draw_outlined,
            title: 'Board unavailable',
            description: 'Sign in again to open this learning board.',
          ),
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<BoardBloc>()
        ..add(
          BoardLoadRequested(
            lessonId: lessonId,
            loadStudentResponses: user.isStudent,
          ),
        ),
      child: _LessonBoardView(user: user, lessonId: lessonId),
    );
  }
}

class _LessonBoardView extends StatelessWidget {
  const _LessonBoardView({required this.user, required this.lessonId});

  final User user;
  final String lessonId;

  bool get _canControlBoard => user.isTeacher || user.isAdmin;

  Future<void> _openStudentAnswerSheet(
    BuildContext context,
    LessonBoard board,
    BoardQuestion question,
    String? existingAnswer,
  ) async {
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _StudentAnswerSheet(
        questionNumber: question.position + 1,
        existingAnswer: existingAnswer,
      ),
    );
    if (submitted != null && context.mounted) {
      context.read<BoardBloc>().add(
        BoardResponseSubmitted(
          boardId: board.id,
          boardQuestionId: question.id,
          responseType: 'text',
          textContent: submitted,
        ),
      );
    }
  }

  Future<void> _openTeacherResponsesSheet(
    BuildContext context,
    LessonBoard board,
    BoardQuestion question,
  ) async {
    final boardBloc = context.read<BoardBloc>();
    boardBloc.add(
      BoardQuestionResponsesRequested(
        boardId: board.id,
        boardQuestionId: question.id,
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: boardBloc,
        child: _TeacherResponsesSheet(board: board, question: question),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orgId = user.activeOrganizationId ?? '';

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: [
            EduviaHeader(
              eyebrow: 'Interactive Studio',
              title: 'Learning Board',
              showBackButton: true,
              actions: [
                EduviaHeaderIconAction(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Refresh board',
                  onPressed: () => context.read<BoardBloc>().add(
                    BoardLoadRequested(
                      lessonId: lessonId,
                      loadStudentResponses: user.isStudent,
                    ),
                  ),
                ),
              ],
              bottom: const EduviaTabBar(
                tabs: [
                  EduviaTabItem(label: 'Board'),
                  EduviaTabItem(label: 'Plan'),
                  EduviaTabItem(label: 'Classwork'),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<BoardBloc, BoardState>(
                listener: (context, state) {
                  if (state is BoardLoaded && state.feedbackMessage != null) {
                    showSnackBar(context, state.feedbackMessage!);
                  }
                },
                builder: (context, state) {
                  return switch (state) {
                    BoardInitial() ||
                    BoardLoading() => const Center(child: Loader()),
                    BoardFailure(:final message) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: EduviaErrorBanner(
                        message: message,
                        onRetry: () => context.read<BoardBloc>().add(
                          BoardLoadRequested(
                            lessonId: lessonId,
                            loadStudentResponses: user.isStudent,
                          ),
                        ),
                      ),
                    ),
                    BoardLoaded(:final board, :final isSubmitting) => Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                          child: BoardModeBar(
                            board: board,
                            canControlBoard: _canControlBoard,
                            isParentView: user.isParent,
                            isSubmitting: isSubmitting,
                            onModeSelected: (mode) => context
                                .read<BoardBloc>()
                                .add(
                                  BoardModeSwitched(
                                    organizationId: orgId.isEmpty
                                        ? board.orgId
                                        : orgId,
                                    lessonId: lessonId,
                                    boardId: board.id,
                                    mode: mode,
                                  ),
                                ),
                            onToggleLock: (lock) => context
                                .read<BoardBloc>()
                                .add(
                                  BoardLockToggled(
                                    organizationId: orgId.isEmpty
                                        ? board.orgId
                                        : orgId,
                                    lessonId: lessonId,
                                    boardId: board.id,
                                    lock: lock,
                                  ),
                                ),
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _BoardStudioTab(
                                board: board,
                                canControlBoard: _canControlBoard,
                                includeTeacherOnly: _canControlBoard,
                              ),
                              BoardPlanSection(
                                plan: board.plan,
                                canEdit: _canControlBoard,
                                isSubmitting: isSubmitting,
                                onSavePlan:
                                    ({
                                      required learningObjectives,
                                      required topicsCovered,
                                      teachingNotes,
                                      homeworkDescription,
                                    }) {
                                      context.read<BoardBloc>().add(
                                        BoardPlanSaved(
                                          organizationId: orgId.isEmpty
                                              ? board.orgId
                                              : orgId,
                                          lessonId: lessonId,
                                          boardId: board.id,
                                          learningObjectives:
                                              learningObjectives,
                                          topicsCovered: topicsCovered,
                                          teachingNotes: teachingNotes,
                                          homeworkDescription:
                                              homeworkDescription,
                                        ),
                                      );
                                    },
                                onCompletePlan: () =>
                                    context.read<BoardBloc>().add(
                                      BoardPlanCompleted(
                                        organizationId: orgId.isEmpty
                                            ? board.orgId
                                            : orgId,
                                        lessonId: lessonId,
                                        boardId: board.id,
                                      ),
                                    ),
                              ),
                              _BoardQuestionsTab(
                                board: board,
                                state: state,
                                role: user.role,
                                onStudentSubmit: (question) =>
                                    _openStudentAnswerSheet(
                                      context,
                                      board,
                                      question,
                                      state
                                          .myResponsesByQuestionId[question.id]
                                          ?.textContent,
                                    ),
                                onTeacherReview: (question) =>
                                    _openTeacherResponsesSheet(
                                      context,
                                      board,
                                      question,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardStudioTab extends StatefulWidget {
  const _BoardStudioTab({
    required this.board,
    required this.canControlBoard,
    required this.includeTeacherOnly,
  });

  final LessonBoard board;
  final bool canControlBoard;
  final bool includeTeacherOnly;

  @override
  State<_BoardStudioTab> createState() => _BoardStudioTabState();
}

class _BoardStudioTabState extends State<_BoardStudioTab> {
  BoardSurfaceStyle _surfaceStyle = BoardSurfaceStyle.whiteboard;
  final List<String> _pinnedNotes = [];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final sections = widget.board.visibleSections(
      includeTeacherOnly: widget.includeTeacherOnly,
    );
    final isReadOnly = widget.board.isLocked && !widget.canControlBoard;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      children: [
        BoardCanvasSurface(
          isReadOnly: isReadOnly,
          surfaceStyle: _surfaceStyle,
          onSurfaceStyleChanged: (style) =>
              setState(() => _surfaceStyle = style),
          onAddBoardNote: isReadOnly
              ? null
              : (note) => setState(() => _pinnedNotes.insert(0, note)),
          onOpenClasswork: () => DefaultTabController.maybeOf(context)?.animateTo(2),
        ),
        if (_pinnedNotes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Pinned Notebook Notes', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < _pinnedNotes.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            EduviaCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 18,
                    color: pallet.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _pinnedNotes[i],
                      style: textTheme.bodyMedium?.copyWith(
                        color: pallet.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'Board Notebook Sections',
                style: textTheme.titleMedium,
              ),
            ),
            EduviaBadge(
              label: '${sections.length}',
              variant: EduviaBadgeVariant.secondary,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (sections.isEmpty)
          const EduviaEmptyState(
            icon: Icons.edit_note_outlined,
            title: 'Notebook sections appear here',
            description:
                'Sketch directly on the whiteboard above, pin worked examples, or open Classwork & Plan tabs.',
          )
        else
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            EduviaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      EduviaBadge(
                        label: sections[i].type.toUpperCase(),
                        variant: EduviaBadgeVariant.outline,
                      ),
                      if (sections[i].isTeacherOnly)
                        const EduviaBadge(
                          label: 'Teacher only',
                          variant: EduviaBadgeVariant.secondary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    sections[i].content,
                    style: textTheme.bodyLarge?.copyWith(
                      color: pallet.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _BoardQuestionsTab extends StatelessWidget {
  const _BoardQuestionsTab({
    required this.board,
    required this.state,
    required this.role,
    required this.onStudentSubmit,
    required this.onTeacherReview,
  });

  final LessonBoard board;
  final BoardLoaded state;
  final UserRole role;
  final ValueChanged<BoardQuestion> onStudentSubmit;
  final ValueChanged<BoardQuestion> onTeacherReview;

  @override
  Widget build(BuildContext context) {
    if (board.questions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: EduviaEmptyState(
          icon: Icons.quiz_outlined,
          title: 'No questions attached',
          description:
              'Classwork and assignment questions attached to this board will appear here.',
        ),
      );
    }

    final sorted = [...board.questions]
      ..sort((a, b) => a.position.compareTo(b.position));

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      itemCount: sorted.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final question = sorted[index];
        return BoardQuestionCard(
          question: question,
          role: role,
          isBoardLocked: board.isLocked,
          myResponse: state.myResponsesByQuestionId[question.id],
          onStudentSubmit: () => onStudentSubmit(question),
          onTeacherReviewResponses: () => onTeacherReview(question),
        );
      },
    );
  }
}

class _TeacherResponsesSheet extends StatelessWidget {
  const _TeacherResponsesSheet({
    required this.board,
    required this.question,
  });

  final LessonBoard board;
  final BoardQuestion question;

  Future<void> _openMarkDialog(
    BuildContext context,
    String responseId,
  ) async {
    final marksController = TextEditingController();
    final feedbackController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Mark response (max ${question.maxMarks})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: marksController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Marks awarded (0-${question.maxMarks})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: feedbackController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Feedback (optional)',
              ),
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
            child: const Text('Save mark'),
          ),
        ],
      ),
    );

    final marks = num.tryParse(marksController.text.trim());
    final feedback = feedbackController.text.trim();
    marksController.dispose();
    feedbackController.dispose();

    if (confirmed == true && marks != null && context.mounted) {
      context.read<BoardBloc>().add(
        BoardResponseMarked(
          boardId: board.id,
          boardQuestionId: question.id,
          responseId: responseId,
          marksAwarded: marks,
          maxMarks: question.maxMarks,
          feedback: feedback.isEmpty ? null : feedback,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q${question.position + 1} Responses',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          BlocBuilder<BoardBloc, BoardState>(
            builder: (context, state) {
              if (state is! BoardLoaded) return const SizedBox.shrink();
              final responses = state.responsesByQuestionId[question.id];
              if (responses == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Loader()),
                );
              }
              if (responses.isEmpty) {
                return const EduviaEmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No responses yet',
                  description:
                      'Student submissions for this question will appear here.',
                );
              }

              return Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: responses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final resp = responses[index];
                    return EduviaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Student ${resp.studentId}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              EduviaBadge(
                                label: resp.isMarked
                                    ? '${resp.marksAwarded}/${resp.maxMarks ?? question.maxMarks}'
                                    : 'Unmarked',
                                variant: resp.isMarked
                                    ? EduviaBadgeVariant.primarySoft
                                    : EduviaBadgeVariant.outline,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            resp.selectedOption ??
                                resp.textContent ??
                                'Image response',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: EduviaButton(
                              label: resp.isMarked
                                  ? 'Update mark'
                                  : 'Mark answer',
                              variant: EduviaButtonVariant.outline,
                              size: EduviaButtonSize.sm,
                              fullWidth: false,
                              onPressed: () => _openMarkDialog(context, resp.id),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StudentAnswerSheet extends StatefulWidget {
  const _StudentAnswerSheet({
    required this.questionNumber,
    this.existingAnswer,
  });

  final int questionNumber;
  final String? existingAnswer;

  @override
  State<_StudentAnswerSheet> createState() => _StudentAnswerSheetState();
}

class _StudentAnswerSheetState extends State<_StudentAnswerSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existingAnswer ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Answer Q${widget.questionNumber}', style: textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Write your answer below and submit to your teacher.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Enter your answer...'),
          ),
          const SizedBox(height: 16),
          EduviaButton(
            label: 'Submit answer',
            onPressed: () {
              final value = _controller.text.trim();
              if (value.isNotEmpty) {
                Navigator.of(context).pop(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
