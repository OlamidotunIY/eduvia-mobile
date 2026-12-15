import 'dart:async';
import 'dart:math' as math;

import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/data/datasources/board_realtime_data_source.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:eduvia_mobile/features/lessons/presentation/controllers/board_orientation_guard.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_objects.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_classwork_panels.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_code_studio_placeholder.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_instrument_dock.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_plan_panel.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_video_sidebar.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/question_bank_sheet.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum _BoardSurfaceView { board, split, code }

/// Full-bleed interactive classroom whiteboard, notebook, plan & classwork
/// workspace mirroring `eduvia-web/src/features/classroom/presentation/pages/lesson-board.page.tsx`.
///
/// Adapts across phone portrait, phone horizontal fullscreen (forced landscape),
/// and tablet multi-panel workspace (`>= 840dp`).
class LessonBoardPage extends StatefulWidget {
  const LessonBoardPage({
    super.key,
    required this.lessonId,
    this.lesson,
  });

  final String lessonId;
  final Lesson? lesson;

  @override
  State<LessonBoardPage> createState() => _LessonBoardPageState();
}

class _LessonBoardPageState extends State<LessonBoardPage> {
  BoardBloc? _bloc;
  BoardLiveKitCubit? _liveKitCubit;
  BoardRealtimeDataSource? _realtime;
  BoardCanvasController? _canvasController;
  final ScrollController _scrollController = ScrollController();

  final List<StreamSubscription<dynamic>> _rtSubs = [];
  String? _connectedBoardId;
  bool _isRealtimeConnected = false;

  _BoardSurfaceView _surfaceView = _BoardSurfaceView.board;
  bool _isPlanOpen = false;
  bool _cardsCollapsed = false;
  ({BoardQuestion question, int index})? _responsesPanelTarget;

  @override
  void dispose() {
    for (final sub in _rtSubs) {
      sub.cancel();
    }
    _rtSubs.clear();
    _realtime?.dispose();
    _liveKitCubit?.close();
    _scrollController.dispose();
    _canvasController?.dispose();
    _bloc?.close();
    super.dispose();
  }

  BoardBloc _ensureBloc(User? user) {
    _liveKitCubit ??= sl<BoardLiveKitCubit>();
    _realtime ??= sl<BoardRealtimeDataSource>();
    return _bloc ??= sl<BoardBloc>()
      ..add(
        BoardLoadRequested(
          lessonId: widget.lessonId,
          loadStudentResponses: user != null && !user.isTeacher && !user.isAdmin,
        ),
      );
  }

  void _ensureRealtimeConnected(LessonBoard board, BoardBloc bloc) {
    if (_connectedBoardId == board.id) return;
    _connectedBoardId = board.id;
    final rt = _realtime;
    if (rt == null) return;

    for (final sub in _rtSubs) {
      sub.cancel();
    }
    _rtSubs.clear();

    _rtSubs.addAll([
      rt.connectionStream.listen((connected) {
        if (mounted) setState(() => _isRealtimeConnected = connected);
      }),
      rt.remoteStrokeStream.listen((stroke) {
        _canvasController?.applyRemoteStroke(stroke);
      }),
      rt.remoteCanvasReplaceStream.listen((strokes) {
        _canvasController?.applyRemoteCanvasReplace(strokes);
      }),
      rt.remoteClearStream.listen((_) {
        _canvasController?.applyRemoteClear();
      }),
      rt.remoteModeStream.listen((mode) {
        bloc.add(
          BoardLoadRequested(
            lessonId: widget.lessonId,
            loadStudentResponses: false,
          ),
        );
      }),
    ]);

    unawaited(rt.connectAndJoin(boardId: board.id));
  }

  void _ensureCanvasController(
    LessonBoard board,
    BoardBloc bloc,
    bool isDarkTheme,
  ) {
    if (_canvasController != null) {
      _canvasController!.syncFromServer(board.canvasState);
      return;
    }
    _canvasController = BoardCanvasController(
      initialState: board.canvasState ?? const BoardCanvasState(),
      initialIsDarkTheme: isDarkTheme,
      onStrokeCommitted: (stroke) {
        _realtime?.emitStroke(board.id, stroke);
      },
      onStrokesReplaced: (strokes) {
        _realtime?.emitCanvasReplace(board.id, strokes);
      },
      onCanvasCleared: () {
        _realtime?.emitClear(board.id);
      },
      onPersist: (canvasState) {
        bloc.add(
          BoardCanvasSaved(boardId: board.id, canvasState: canvasState),
        );
      },
    );
  }

  Future<void> _handleBack(BuildContext context) async {
    await _liveKitCubit?.leaveRoom();
    await _realtime?.disconnect();
    await BoardOrientationGuard.restoreSystemDefaults();
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(HomePaths.home);
    }
  }

  void _openAttachQuestionSheet(
    BuildContext context,
    BoardLoaded state,
  ) {
    final bloc = context.read<BoardBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: QuestionBankSheet(
          organizationId: state.board.orgId,
          lessonId: state.board.lessonId,
          boardId: state.board.id,
          attachedQuestionIds: state.board.questions
              .map((q) => q.questionId)
              .toSet(),
        ),
      ),
    );
  }

  Future<void> _openStickyNoteDialog(
    BuildContext context,
    BoardLoaded state, {
    BoardSection? editing,
  }) async {
    final bloc = context.read<BoardBloc>();
    final result = await showDialog<({String content, bool isTeacherOnly})>(
      context: context,
      builder: (_) => StickyNoteDialog(
        initialContent: editing?.content ?? '',
        initialTeacherOnly: editing?.isTeacherOnly ?? false,
        isEditing: editing != null,
      ),
    );
    if (result == null || !mounted) return;

    if (editing != null) {
      bloc.add(
        BoardSectionUpdated(
          organizationId: state.board.orgId,
          lessonId: state.board.lessonId,
          boardId: state.board.id,
          sectionId: editing.id,
          content: result.content,
        ),
      );
    } else {
      bloc.add(
        BoardSectionAdded(
          organizationId: state.board.orgId,
          lessonId: state.board.lessonId,
          boardId: state.board.id,
          type: 'note',
          content: result.content,
          isTeacherOnly: result.isTeacherOnly,
        ),
      );
    }
  }

  void _openImportSheet(BuildContext context, BoardLoaded state) {
    final classroomId = widget.lesson?.classroomId;
    if (classroomId == null || classroomId.isEmpty) {
      showSnackBar(
        context,
        'Open board from a classroom lesson to import earlier content.',
      );
      return;
    }

    final bloc = context.read<BoardBloc>();
    bloc.add(
      BoardImportLessonsRequested(
        organizationId: state.board.orgId,
        classroomId: classroomId,
      ),
    );

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<BoardBloc, BoardState>(
          builder: (_, sheetState) {
            final loaded = sheetState is BoardLoaded ? sheetState : state;
            return ImportFromLessonSheet(
              lessons: loaded.importCandidateLessons,
              currentLessonId: state.board.lessonId,
              isLoading: loaded.isLoadingImportLessons,
              onSelectLesson: (sourceLessonId) {
                bloc.add(
                  BoardImportFromLessonRequested(
                    organizationId: state.board.orgId,
                    targetLessonId: state.board.lessonId,
                    targetBoardId: state.board.id,
                    sourceLessonId: sourceLessonId,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _openStudentAnswerSheet(
    BuildContext context,
    BoardLoaded state,
    BoardQuestion question,
    int index,
    bool isReadOnly,
  ) {
    final bloc = context.read<BoardBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StudentAnswerSheet(
        question: question,
        index: index,
        questionDetail: state.questionDetailsById[question.questionId],
        existingResponse: state.myResponsesByQuestionId[question.id],
        isReadOnly: isReadOnly,
        onSubmit: ({
          required String responseType,
          String? textContent,
          String? selectedOption,
        }) {
          bloc.add(
            BoardResponseSubmitted(
              boardId: state.board.id,
              boardQuestionId: question.id,
              responseType: responseType,
              textContent: textContent,
              selectedOption: selectedOption,
            ),
          );
        },
      ),
    );
  }

  void _openTeacherResponses(
    BuildContext context,
    BoardLoaded state,
    BoardQuestion question,
    int index,
  ) {
    final bloc = context.read<BoardBloc>();
    bloc.add(
      BoardQuestionResponsesRequested(
        boardId: state.board.id,
        boardQuestionId: question.id,
      ),
    );
    setState(() {
      _isPlanOpen = false;
      _responsesPanelTarget = (question: question, index: index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final state = cubit.state;
      return state is AppUserAuthenticated ? state.user : null;
    });
    final isTeacher = (user?.isTeacher ?? false) || (user?.isAdmin ?? false);
    final displayName = user != null
        ? '${user.firstName} ${user.lastName}'.trim().isNotEmpty
            ? '${user.firstName} ${user.lastName}'.trim()
            : user.email
        : 'Participant';
    final bloc = _ensureBloc(user);

    return BoardOrientationGuard(
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: _liveKitCubit!),
        ],
        child: Scaffold(
        body: BlocConsumer<BoardBloc, BoardState>(
          listener: (context, state) {
            if (state is BoardLoaded && state.feedbackMessage != null) {
              showSnackBar(context, state.feedbackMessage!);
            }
          },
          builder: (context, state) {
            if (state is BoardInitial || state is BoardLoading) {
              return const BoardSkeletonView();
            }
            if (state is BoardFailure) {
              return SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: EduviaErrorState(
                      message: state.message,
                      onRetry: () => bloc.add(
                        BoardLoadRequested(
                          lessonId: widget.lessonId,
                          loadStudentResponses: !isTeacher,
                        ),
                      ),
                      secondaryLabel: 'Leave board',
                      onSecondaryAction: () => _handleBack(context),
                    ),
                  ),
                ),
              );
            }

            final loaded = state as BoardLoaded;
            final board = loaded.board;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            _ensureCanvasController(board, bloc, isDark);
            _ensureRealtimeConnected(board, bloc);
            final canvasCtrl = _canvasController!;
            final isReadOnly =
                (!isTeacher && board.isLocked) ||
                (!isTeacher && board.mode == BoardMode.locked);
            final visibleSections = board.visibleSections(
              includeTeacherOnly: isTeacher,
            );
            final totalPinnedCount =
                board.questions.length + visibleSections.length;

            return LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth;
                final isCompact = maxW < 600;
                final isExpanded = maxW >= 840;
                final hasSidePanel =
                    _isPlanOpen || _responsesPanelTarget != null;

                final canvasStage = BoardCanvasSurface(
                  controller: canvasCtrl,
                  isReadOnly: isReadOnly,
                  scrollController: _scrollController,
                  emptyHint: totalPinnedCount == 0
                      ? Center(
                          child: Text(
                            'Whiteboard ready',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: canvasCtrl.isDarkSurface
                                      ? context.pallet.card.withValues(
                                          alpha: 0.45,
                                        )
                                      : context.pallet.mutedForeground
                                            .withValues(alpha: 0.55),
                                ),
                          ),
                        )
                      : null,
                  objectsOverlay: BoardCanvasObjectsLayer(
                    questions: board.questions,
                    sections: visibleSections,
                    questionDetailsById: loaded.questionDetailsById,
                    myResponsesByQuestionId: loaded.myResponsesByQuestionId,
                    isTeacher: isTeacher,
                    isReadOnly: isReadOnly,
                    cardsCollapsed: _cardsCollapsed,
                    onAnswerQuestion: (q, idx) => _openStudentAnswerSheet(
                      context,
                      loaded,
                      q,
                      idx,
                      isReadOnly,
                    ),
                    onOpenResponses: (q, idx) =>
                        _openTeacherResponses(context, loaded, q, idx),
                    onRemoveQuestion: (q) => bloc.add(
                      BoardQuestionRemoved(
                        organizationId: board.orgId,
                        lessonId: board.lessonId,
                        boardId: board.id,
                        boardQuestionId: q.id,
                      ),
                    ),
                    onEditSection: (sec) => _openStickyNoteDialog(
                      context,
                      loaded,
                      editing: sec,
                    ),
                    onRemoveSection: (sec) => bloc.add(
                      BoardSectionRemoved(
                        organizationId: board.orgId,
                        lessonId: board.lessonId,
                        boardId: board.id,
                        sectionId: sec.id,
                      ),
                    ),
                  ),
                );

                final codeStudio = BoardCodeStudioPlaceholder(
                  workspaceLabel: board.mode.label,
                  onSwitchToBoard: () =>
                      setState(() => _surfaceView = _BoardSurfaceView.board),
                );

                final mainSurface = switch (_surfaceView) {
                  _BoardSurfaceView.board => canvasStage,
                  _BoardSurfaceView.code => codeStudio,
                  _BoardSurfaceView.split => isExpanded
                      ? Row(
                          children: [
                            Expanded(child: canvasStage),
                            Container(
                              width: 1,
                              color: context.pallet.border,
                            ),
                            Expanded(child: codeStudio),
                          ],
                        )
                      : codeStudio,
                };

                final boardWorkspace = Stack(
                  children: [
                    Positioned.fill(child: mainSurface),

                    // Top Floating Header Bar (Top-Left Info + Top-Right Actions)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: _TopLeftBoardPill(
                                  lesson: widget.lesson,
                                  isSavingCanvas: loaded.isSavingCanvas,
                                  isCompact: isCompact,
                                  onBack: () => _handleBack(context),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _TopRightBoardActionsPill(
                                board: board,
                                isTeacher: isTeacher,
                                isCompact: isCompact,
                                isFullscreen: true,
                                isPlanOpen: _isPlanOpen,
                                cardsCollapsed: _cardsCollapsed,
                                totalPinnedCount: totalPinnedCount,
                                onSwitchMode: (mode) => bloc.add(
                                  BoardModeSwitched(
                                    organizationId: board.orgId,
                                    lessonId: board.lessonId,
                                    boardId: board.id,
                                    mode: mode,
                                  ),
                                ),
                                onToggleLock: () => bloc.add(
                                  BoardLockToggled(
                                    organizationId: board.orgId,
                                    lessonId: board.lessonId,
                                    boardId: board.id,
                                    lock: !board.isLocked,
                                  ),
                                ),
                                onAttachQuestion: () =>
                                    _openAttachQuestionSheet(context, loaded),
                                onAddStickyNote: () =>
                                    _openStickyNoteDialog(context, loaded),
                                onImportFromLesson: () =>
                                    _openImportSheet(context, loaded),
                                onTogglePlan: () => setState(() {
                                  _responsesPanelTarget = null;
                                  _isPlanOpen = !_isPlanOpen;
                                }),
                                onToggleCards: () => setState(
                                  () => _cardsCollapsed = !_cardsCollapsed,
                                ),
                                onToggleFullscreen: () {
                                  setState(() {
                                    _surfaceView = switch (_surfaceView) {
                                      _BoardSurfaceView.board =>
                                        isExpanded
                                            ? _BoardSurfaceView.split
                                            : _BoardSurfaceView.code,
                                      _BoardSurfaceView.split =>
                                        _BoardSurfaceView.code,
                                      _BoardSurfaceView.code =>
                                        _BoardSurfaceView.board,
                                    };
                                  });
                                },
                              ),
                              if (context.isTabletDevice) ...[
                                const SizedBox(width: 6),
                                ListenableBuilder(
                                  listenable: canvasCtrl,
                                  builder: (context, _) => Tooltip(
                                    message: canvasCtrl.stylusOnly
                                        ? 'Stylus-only drawing ON (fingers pan)'
                                        : 'Enable Stylus-only drawing',
                                    child: Material(
                                      color: canvasCtrl.stylusOnly
                                          ? context.pallet.primary
                                          : context.pallet.card
                                              .withValues(alpha: 0.94),
                                      borderRadius: BorderRadius.circular(999),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(999),
                                        onTap: () => canvasCtrl.setStylusOnly(
                                          !canvasCtrl.stylusOnly,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.stylus_note_rounded,
                                                size: 15,
                                                color: canvasCtrl.stylusOnly
                                                    ? Colors.white
                                                    : context.pallet.foreground,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Stylus',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: canvasCtrl.stylusOnly
                                                      ? Colors.white
                                                      : context
                                                          .pallet.foreground,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 6),
                              Tooltip(
                                message: _isRealtimeConnected
                                    ? 'Live sync connected'
                                    : 'Connecting live sync…',
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  margin: const EdgeInsets.only(top: 12),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _isRealtimeConnected
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    if (isReadOnly)
                      Positioned(
                        top: 66,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: context.pallet.card.withValues(alpha: 0.96),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: context.pallet.border,
                              ),
                            ),
                            child: Text(
                              'Locked · View only',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),

                    // Bottom HUD + Floating Drawing Dock
                    if (maxW >= 760)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: SafeArea(
                          top: false,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              BoardBottomLeftHud(
                                controller: canvasCtrl,
                                scrollController: _scrollController,
                                isReadOnly: isReadOnly,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: BoardInstrumentDock(
                                    controller: canvasCtrl,
                                    isReadOnly: isReadOnly,
                                    isCompact: false,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      Positioned(
                        left: 10,
                        bottom: isReadOnly ? 14 : 74,
                        child: SafeArea(
                          top: false,
                          child: BoardBottomLeftHud(
                            controller: canvasCtrl,
                            scrollController: _scrollController,
                            isReadOnly: isReadOnly,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 10,
                        right: 10,
                        bottom: 10,
                        child: SafeArea(
                          top: false,
                          child: Center(
                            child: BoardInstrumentDock(
                              controller: canvasCtrl,
                              isReadOnly: isReadOnly,
                              isCompact: true,
                            ),
                          ),
                        ),
                      ),
                    ],

                    // On compact phones (< 840dp), float the collapsible LiveKit PiP inside the stage
                    if (!isExpanded)
                      BoardVideoSidebar(
                        boardId: board.id,
                        displayName: displayName,
                      ),

                    // Modal side-drawer overlay on compact/medium screens.
                    if (!isExpanded && hasSidePanel)
                      Positioned.fill(
                        child: Stack(
                          children: [
                            GestureDetector(
                              onTap: () => setState(() {
                                _isPlanOpen = false;
                                _responsesPanelTarget = null;
                              }),
                              child: Container(
                                color: context.pallet.foreground.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                width: math.min(390.0, maxW * 0.9),
                                height: double.infinity,
                                child: _buildSidePanelContent(
                                  context,
                                  loaded,
                                  bloc,
                                  isTeacher,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );

                // On expanded tablets (>= 840dp), dock the LiveKit video sidebar
                // (and optional Plan/Responses side panel) beside the canvas!
                if (isExpanded) {
                  return Row(
                    children: [
                      Expanded(child: boardWorkspace),
                      if (hasSidePanel)
                        Container(
                          width: 360,
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(color: context.pallet.border),
                            ),
                          ),
                          child: _buildSidePanelContent(
                            context,
                            loaded,
                            bloc,
                            isTeacher,
                          ),
                        ),
                      BoardVideoSidebar(
                        boardId: board.id,
                        displayName: displayName,
                      ),
                    ],
                  );
                }

                return boardWorkspace;
              },
            );
          },
        ),
      ),
      ),
    );
  }

  Widget _buildSidePanelContent(
    BuildContext context,
    BoardLoaded loaded,
    BoardBloc bloc,
    bool isTeacher,
  ) {
    final target = _responsesPanelTarget;
    if (target != null) {
      return TeacherResponsesPanel(
        question: target.question,
        index: target.index,
        responses: loaded.responsesByQuestionId[target.question.id] ?? const [],
        isLoading: loaded.isSubmitting,
        onClose: () => setState(() => _responsesPanelTarget = null),
        onMark: ({required responseId, required marksAwarded, feedback}) {
          bloc.add(
            BoardResponseMarked(
              boardId: loaded.board.id,
              boardQuestionId: target.question.id,
              responseId: responseId,
              marksAwarded: marksAwarded,
              maxMarks: target.question.maxMarks,
              feedback: feedback,
            ),
          );
        },
      );
    }

    return BoardPlanPanel(
      plan: loaded.board.plan,
      isTeacher: isTeacher,
      isSubmitting: loaded.isSubmitting,
      onClose: () => setState(() => _isPlanOpen = false),
      onSave: ({
        required learningObjectives,
        required topicsCovered,
        homeworkDescription,
        teachingNotes,
      }) {
        bloc.add(
          BoardPlanSaved(
            organizationId: loaded.board.orgId,
            lessonId: loaded.board.lessonId,
            boardId: loaded.board.id,
            learningObjectives: learningObjectives,
            topicsCovered: topicsCovered,
            homeworkDescription: homeworkDescription,
            teachingNotes: teachingNotes,
          ),
        );
      },
      onComplete: () => bloc.add(
        BoardPlanCompleted(
          organizationId: loaded.board.orgId,
          lessonId: loaded.board.lessonId,
          boardId: loaded.board.id,
        ),
      ),
    );
  }
}

class _TopLeftBoardPill extends StatelessWidget {
  const _TopLeftBoardPill({
    this.lesson,
    required this.isSavingCanvas,
    required this.isCompact,
    required this.onBack,
  });

  final Lesson? lesson;
  final bool isSavingCanvas;
  final bool isCompact;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final dt = lesson?.scheduledAt.toLocal();
    final title = dt != null
        ? 'Board · ${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'
        : 'Lesson Board';

    return Material(
      color: pallet.card.withValues(alpha: 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: pallet.border),
      ),
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: 'Leave board',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!isCompact && lesson != null) ...[
                const SizedBox(width: 8),
                EduviaBadge(
                  label: lesson!.status.label,
                  variant: lesson!.status == LessonStatus.live
                      ? EduviaBadgeVariant.primarySoft
                      : EduviaBadgeVariant.secondary,
                ),
              ],
              if (isSavingCanvas) ...[
                const SizedBox(width: 6),
                Text(
                  'Saving…',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
              const SizedBox(width: 4),
            ],
          ),
        ),
    );
  }
}

class _TopRightBoardActionsPill extends StatelessWidget {
  const _TopRightBoardActionsPill({
    required this.board,
    required this.isTeacher,
    required this.isCompact,
    required this.isFullscreen,
    required this.isPlanOpen,
    required this.cardsCollapsed,
    required this.totalPinnedCount,
    required this.onSwitchMode,
    required this.onToggleLock,
    required this.onAttachQuestion,
    required this.onAddStickyNote,
    required this.onImportFromLesson,
    required this.onTogglePlan,
    required this.onToggleCards,
    required this.onToggleFullscreen,
  });

  final LessonBoard board;
  final bool isTeacher;
  final bool isCompact;
  final bool isFullscreen;
  final bool isPlanOpen;
  final bool cardsCollapsed;
  final int totalPinnedCount;
  final ValueChanged<BoardMode> onSwitchMode;
  final VoidCallback onToggleLock;
  final VoidCallback onAttachQuestion;
  final VoidCallback onAddStickyNote;
  final VoidCallback onImportFromLesson;
  final VoidCallback onTogglePlan;
  final VoidCallback onToggleCards;
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final transitions = BoardMode.allowedTransitions(board.mode);

    return Material(
      color: pallet.card.withValues(alpha: 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: pallet.border),
      ),
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isTeacher)
              PopupMenuButton<BoardMode>(
                tooltip: 'Switch board mode',
                onSelected: onSwitchMode,
                itemBuilder: (_) => [
                  for (final m in transitions)
                    PopupMenuItem(
                      value: m,
                      child: Text(m.label, style: theme.textTheme.bodyMedium),
                    ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        board.mode.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  board.mode.label,
                  style: theme.textTheme.labelMedium,
                ),
              ),

            if (isTeacher && !isCompact) ...[
              IconButton(
                onPressed: onToggleLock,
                tooltip: board.isLocked ? 'Unlock board' : 'Lock board',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: Icon(
                  board.isLocked
                      ? Icons.lock_rounded
                      : Icons.lock_open_rounded,
                  size: 17,
                  color: board.isLocked ? pallet.destructive : pallet.foreground,
                ),
              ),
              IconButton(
                onPressed: onAttachQuestion,
                tooltip: 'Attach question',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.quiz_outlined, size: 18),
              ),
              PopupMenuButton<String>(
                tooltip: 'Add or import content',
                onSelected: (value) {
                  if (value == 'note') onAddStickyNote();
                  if (value == 'import') onImportFromLesson();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'note',
                    child: Text(
                      'Add sticky note',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'import',
                    child: Text(
                      'Import from another lesson',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.add_box_outlined, size: 18),
                ),
              ),
            ],

            TextButton.icon(
              onPressed: onTogglePlan,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                backgroundColor: isPlanOpen
                    ? pallet.primary.withValues(alpha: 0.12)
                    : null,
              ),
              icon: Icon(
                Icons.menu_book_outlined,
                size: 16,
                color: isPlanOpen ? pallet.primary : pallet.foreground,
              ),
              label: Text(
                'Plan',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isPlanOpen ? pallet.primary : pallet.foreground,
                ),
              ),
            ),

            if (totalPinnedCount > 0)
              InkWell(
                onTap: onToggleCards,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: cardsCollapsed
                        ? pallet.primary.withValues(alpha: 0.12)
                        : pallet.muted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    cardsCollapsed
                        ? '+$totalPinnedCount'
                        : '$totalPinnedCount',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cardsCollapsed
                          ? pallet.primary
                          : pallet.foreground,
                    ),
                  ),
                ),
              ),

            if (isTeacher && isCompact)
              PopupMenuButton<String>(
                tooltip: 'Board teacher tools',
                onSelected: (value) {
                  if (value == 'lock') onToggleLock();
                  if (value == 'question') onAttachQuestion();
                  if (value == 'note') onAddStickyNote();
                  if (value == 'import') onImportFromLesson();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'lock',
                    child: Text(
                      board.isLocked ? 'Unlock board' : 'Lock board',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'question',
                    child: Text(
                      'Attach question',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'note',
                    child: Text(
                      'Add sticky note',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'import',
                    child: Text(
                      'Import from another lesson',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.more_vert_rounded, size: 18),
                ),
              ),

            IconButton(
              onPressed: onToggleFullscreen,
              tooltip: isFullscreen ? 'Exit fullscreen' : 'Fullscreen board',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              padding: EdgeInsets.zero,
              icon: Icon(
                isFullscreen
                    ? Icons.fullscreen_exit_rounded
                    : Icons.fullscreen_rounded,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
