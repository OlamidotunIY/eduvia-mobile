import 'dart:async';

import 'package:eduvia_mobile/core/common/cubits/active_lesson_session/active_lesson_session_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classroom_students.dart';
import 'package:eduvia_mobile/features/lessons/data/datasources/board_realtime_data_source.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:eduvia_mobile/features/lessons/presentation/controllers/board_orientation_guard.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_objects.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_code_studio_placeholder.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_bottom_overlay.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_modals.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_side_panel_host.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/student_boards_grid.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_video_sidebar.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/messages_chat_room_pane.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _BoardSurfaceView { board, split, code }

/// Lightweight Lesson Board page orchestrating:
/// - [BoardCanvasSurface] + [BoardCanvasObjectsLayer] (or [BoardCodeStudioPlaceholder] / split)
/// - [BoardTopHeaderBar] (info, mode, teacher actions, stylus toggle, sync indicator)
/// - [BoardBottomOverlay] (HUD + floating drawing dock)
/// - [BoardSidePanelHost] (Lesson Plan / Teacher Responses) & [BoardVideoSidebar] (LiveKit)
class LessonBoardPage extends StatefulWidget {
  const LessonBoardPage({super.key, required this.lessonId, this.lesson});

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

  _BoardSurfaceView _surfaceView = _BoardSurfaceView.board;
  bool _isPlanOpen = false;
  bool _isChatOpen = false;
  int _classworkPageIndex = 0;
  String? _expandedStudentId;
  bool _studentsLoading = false;
  String? _loadedStudentsClassroomId;
  List<StudentBoardEntry> _studentBoardEntries = const [];
  MessagesBloc? _chatBloc;
  final bool _cardsCollapsed = false;
  ({BoardQuestion question, int index})? _responsesPanelTarget;

  @override
  void dispose() {
    for (final sub in _rtSubs) {
      sub.cancel();
    }
    _rtSubs.clear();
    _realtime?.dispose();
    // Do NOT close or hang up the singleton BoardLiveKitCubit here:
    // navigating back keeps the call active via ActiveLessonSessionCubit.
    _chatBloc?.close();
    _scrollController.dispose();
    _canvasController?.dispose();
    _bloc?.close();
    super.dispose();
  }

  BoardBloc _ensureBloc(User? user) {
    _liveKitCubit ??= sl.isRegistered<BoardLiveKitCubit>()
        ? sl<BoardLiveKitCubit>()
        : BoardLiveKitCubit.idle();
    _realtime ??= sl.isRegistered<BoardRealtimeDataSource>()
        ? sl<BoardRealtimeDataSource>()
        : null;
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
    _rtSubs
      ..clear()
      ..addAll([
        rt.remoteStrokeStream.listen((s) => _canvasController?.applyRemoteStroke(s)),
        rt.remoteCanvasReplaceStream
            .listen((s) => _canvasController?.applyRemoteCanvasReplace(s)),
        rt.remoteClearStream.listen((_) => _canvasController?.applyRemoteClear()),
        rt.remoteModeStream.listen((_) {
          bloc.add(BoardLoadRequested(lessonId: widget.lessonId, loadStudentResponses: false));
        }),
      ]);
    unawaited(rt.connectAndJoin(boardId: board.id));
  }

  void _ensureStudentsLoaded(LessonBoard board, bool isTeacher) {
    if (!isTeacher) return;
    final classroomId = widget.lesson?.classroomId;
    if (classroomId == null || classroomId.isEmpty) return;
    if (_loadedStudentsClassroomId == classroomId) return;
    if (!sl.isRegistered<ListClassroomStudents>()) return;
    _loadedStudentsClassroomId = classroomId;
    _studentsLoading = true;
    unawaited(
      sl<ListClassroomStudents>()(
        ListClassroomStudentsParams(
          organizationId: board.orgId,
          classroomId: classroomId,
        ),
      ).then((result) {
        if (!mounted) return;
        result.fold(
          (_) => setState(() => _studentsLoading = false),
          (list) => setState(() {
            _studentsLoading = false;
            _studentBoardEntries = list
                .where((s) => s.isActive)
                .map(
                  (s) => StudentBoardEntry(
                    studentId: s.studentId,
                    displayName: s.displayName,
                    email: s.email,
                    imageUrl: s.imageUrl,
                  ),
                )
                .toList(growable: false);
          }),
        );
      }),
    );
  }

  void _ensureCanvasController(LessonBoard board, BoardBloc bloc, bool isDark) {
    if (_canvasController != null) {
      _canvasController!.syncFromServer(board.canvasState);
      return;
    }
    final settingsState = sl.isRegistered<UserSettingsCubit>()
        ? sl<UserSettingsCubit>().state
        : null;
    final boardPrefs = settingsState is UserSettingsLoaded
        ? settingsState.settings.learningBoard
        : const LearningBoardSettings();
    final serverState = board.canvasState;
    BoardCanvasState resolvedInitial;
    if (serverState != null && serverState.strokes.isNotEmpty) {
      resolvedInitial = serverState;
    } else {
      final prefSurface = boardPrefs.defaultSurface.toLowerCase();
      final isBlackboard = prefSurface == 'blackboard';
      final isNotebook = prefSurface == 'notebook';
      resolvedInitial = (serverState ?? const BoardCanvasState()).copyWith(
        surfaceStyle: isNotebook
            ? BoardSurfaceStyle.notebook
            : BoardSurfaceStyle.blank,
        boardBgColor: serverState?.boardBgColor ??
            (isBlackboard ? '#11181C' : (prefSurface == 'whiteboard' ? '#FFFFFF' : null)),
      );
    }
    _canvasController = BoardCanvasController(
      initialState: resolvedInitial,
      initialIsDarkTheme: isDark || boardPrefs.defaultSurface.toLowerCase() == 'blackboard',
      onStrokeCommitted: (s) => _realtime?.emitStroke(board.id, s),
      onStrokesReplaced: (s) => _realtime?.emitCanvasReplace(board.id, s),
      onCanvasCleared: () => _realtime?.emitClear(board.id),
      onPersist: (cs) => bloc.add(BoardCanvasSaved(boardId: board.id, canvasState: cs)),
    );
  }

  Future<void> _handleBack(BuildContext context) async {
    // Back minimizes the classroom call so audio stays live across navigation.
    if (sl.isRegistered<ActiveLessonSessionCubit>()) {
      sl<ActiveLessonSessionCubit>().minimize();
    }
    await BoardOrientationGuard.restoreSystemDefaults();
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(HomePaths.home);
    }
  }

  Future<void> _handleHangUp(BuildContext context) async {
    await _liveKitCubit?.leaveRoom();
    if (sl.isRegistered<ActiveLessonSessionCubit>()) {
      sl<ActiveLessonSessionCubit>().clear();
    }
    await _realtime?.disconnect();
    await BoardOrientationGuard.restoreSystemDefaults();
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(HomePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final s = cubit.state;
      return s is AppUserAuthenticated ? s.user : null;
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
              _ensureCanvasController(
                board,
                bloc,
                Theme.of(context).brightness == Brightness.dark,
              );
              _ensureRealtimeConnected(board, bloc);
              _ensureStudentsLoaded(board, isTeacher);
              final canvasCtrl = _canvasController!;
              final isTeacherStudentGrid =
                  isTeacher &&
                  (board.mode == BoardMode.classwork ||
                      board.mode == BoardMode.assignment) &&
                  _expandedStudentId == null;
              final isStudentTeachView =
                  !isTeacher && board.mode == BoardMode.teach;
              final isReadOnly =
                  isStudentTeachView ||
                  (!isTeacher && board.isLocked) ||
                  (!isTeacher && board.mode == BoardMode.locked);
              final visibleSections =
                  board.visibleSections(includeTeacherOnly: isTeacher);
              final totalPinnedCount =
                  board.questions.length + visibleSections.length;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final maxW = constraints.maxWidth;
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
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: canvasCtrl.isDarkSurface
                                        ? context.pallet.card.withValues(alpha: 0.45)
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
                      onAnswerQuestion: (q, idx) => BoardModals.openStudentAnswerSheet(
                        context, loaded, q, idx, isReadOnly,
                      ),
                      onOpenResponses: (q, idx) {
                        bloc.add(BoardQuestionResponsesRequested(
                          boardId: board.id,
                          boardQuestionId: q.id,
                        ));
                        setState(() {
                          _isPlanOpen = false;
                          _responsesPanelTarget = (question: q, index: idx);
                        });
                      },
                      onRemoveQuestion: (q) => bloc.add(BoardQuestionRemoved(
                        organizationId: board.orgId,
                        lessonId: board.lessonId,
                        boardId: board.id,
                        boardQuestionId: q.id,
                      )),
                      onEditSection: (sec) => BoardModals.openStickyNoteDialog(
                        context, loaded, editing: sec,
                      ),
                      onRemoveSection: (sec) => bloc.add(BoardSectionRemoved(
                        organizationId: board.orgId,
                        lessonId: board.lessonId,
                        boardId: board.id,
                        sectionId: sec.id,
                      )),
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
                              Container(width: 1, color: context.pallet.border),
                              Expanded(child: codeStudio),
                            ],
                          )
                        : codeStudio,
                  };

                  final sidePanel = BoardSidePanelHost(
                    loaded: loaded,
                    bloc: bloc,
                    isTeacher: isTeacher,
                    responsesTarget: _responsesPanelTarget,
                    onClosePlan: () => setState(() => _isPlanOpen = false),
                    onCloseResponses: () =>
                        setState(() => _responsesPanelTarget = null),
                  );

                  final isDarkCanvas = canvasCtrl.isDarkSurface;
                  final workspace = AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle(
                      statusBarColor: Colors.transparent,
                      statusBarIconBrightness:
                          isDarkCanvas ? Brightness.light : Brightness.dark,
                      statusBarBrightness:
                          isDarkCanvas ? Brightness.dark : Brightness.light,
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(child: mainSurface),

                        // Subtle floating Top-Left Back button pill
                        Positioned(
                          top: 12,
                          left: 12,
                          child: SafeArea(
                            bottom: false,
                            child: Material(
                              color: isDarkCanvas
                                  ? const Color(0xFF141820).withValues(alpha: 0.82)
                                  : context.pallet.card.withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(999),
                              elevation: 4,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => _handleBack(context),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDarkCanvas
                                          ? Colors.white.withValues(alpha: 0.14)
                                          : context.pallet.border,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                    color: isDarkCanvas
                                        ? Colors.white
                                        : context.pallet.foreground,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Floating Top-Right Participants Pill + Dropdown
                        BoardVideoSidebar(
                          boardId: board.id,
                          lessonId: board.lessonId,
                          sessionTitle: 'Lesson Session',
                          displayName: displayName,
                          isDarkSurface: isDarkCanvas,
                        ),

                        if (isReadOnly)
                          Positioned(
                            top: 14,
                            left: 0,
                            right: 0,
                            child: SafeArea(
                              bottom: false,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.pallet.card.withValues(
                                      alpha: 0.94,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: context.pallet.border,
                                    ),
                                  ),
                                  child: Text(
                                    isStudentTeachView
                                        ? 'Teach mode · View only'
                                        : 'Locked · View only',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Classwork / Assignment Mode:
                        // - Teachers see StudentBoardsGrid until they tap a student card
                        // - Students (or expanded teacher view) see the paginated mode strip
                        if (isTeacherStudentGrid)
                          Positioned.fill(
                            child: StudentBoardsGrid(
                              mode: board.mode,
                              students: _studentBoardEntries,
                              allStrokes: canvasCtrl.strokes,
                              isDarkSurface: canvasCtrl.isDarkSurface,
                              surfaceColor: canvasCtrl.effectiveBgColor,
                              isLoading: _studentsLoading,
                              onSelectStudent: (studentId) {
                                setState(() => _expandedStudentId = studentId);
                              },
                            ),
                          ),
                        if (isTeacher &&
                            !isTeacherStudentGrid &&
                            (board.mode == BoardMode.classwork ||
                                board.mode == BoardMode.assignment))
                          Positioned(
                            top: 12,
                            left: 12,
                            child: SafeArea(
                              bottom: false,
                              child: FilledButton.tonalIcon(
                                onPressed: () =>
                                    setState(() => _expandedStudentId = null),
                                icon: const Icon(LucideIcons.arrowLeft, size: 15),
                                label: const Text('All boards'),
                              ),
                            ),
                          ),
                        if (!isTeacherStudentGrid &&
                            (board.mode == BoardMode.classwork ||
                                board.mode == BoardMode.assignment))
                          Positioned(
                            top: 56,
                            left: 60,
                            right: 60,
                            child: SafeArea(
                              bottom: false,
                              child: _BoardClassworkModeStrip(
                                mode: board.mode,
                                questions: board.questions
                                    .where(
                                      (q) =>
                                          q.mode.toLowerCase() ==
                                          board.mode.apiValue,
                                    )
                                    .toList(growable: false),
                                pageIndex: _classworkPageIndex,
                                isTeacher: isTeacher,
                                questionDetailsById: loaded.questionDetailsById,
                                onPageChanged: (idx) =>
                                    setState(() => _classworkPageIndex = idx),
                                onOpenQuestionBank: () =>
                                    BoardModals.openAttachQuestionSheet(
                                  context,
                                  loaded,
                                  onWriteQuestion:
                                      canvasCtrl.writeQuestionToBoard,
                                  onWriteSolution:
                                      canvasCtrl.writeSolutionToBoard,
                                ),
                                onOpenAnswer: (q, idx) =>
                                    BoardModals.openStudentAnswerSheet(
                                  context,
                                  loaded,
                                  q,
                                  idx,
                                  isReadOnly,
                                ),
                              ),
                            ),
                          ),

                        // Bottom Dock: Hidden completely for students in Teach mode (zero controls)
                        if (!isStudentTeachView)
                          Positioned.fill(
                            child: BoardBottomOverlay(
                              controller: canvasCtrl,
                              scrollController: _scrollController,
                              board: board,
                              isReadOnly: isReadOnly || isTeacherStudentGrid,
                              maxWidth: maxW,
                              isTeacher: isTeacher,
                              isPlanOpen: _isPlanOpen,
                              isChatOpen: _isChatOpen,
                              surfaceViewKey: switch (_surfaceView) {
                                _BoardSurfaceView.board => 'board',
                                _BoardSurfaceView.code => 'code',
                                _BoardSurfaceView.split => 'split',
                              },
                              onSwitchMode: (m) {
                                setState(() {
                                  _classworkPageIndex = 0;
                                  _expandedStudentId = null;
                                });
                                bloc.add(
                                  BoardModeSwitched(
                                    organizationId: board.orgId,
                                    lessonId: board.lessonId,
                                    boardId: board.id,
                                    mode: m,
                                  ),
                                );
                              },
                              onTogglePlan: () => setState(() {
                                _responsesPanelTarget = null;
                                _isChatOpen = false;
                                _isPlanOpen = !_isPlanOpen;
                              }),
                              onToggleChat: () => setState(() {
                                _responsesPanelTarget = null;
                                _isPlanOpen = false;
                                _isChatOpen = !_isChatOpen;
                                if (_isChatOpen && _chatBloc == null) {
                                  _chatBloc = sl<MessagesBloc>()
                                    ..add(
                                      MessagesLoadRequested(
                                        orgId: board.orgId,
                                      ),
                                    );
                                }
                              }),
                              onAttachQuestion: () =>
                                  BoardModals.openAttachQuestionSheet(
                                context,
                                loaded,
                                onWriteQuestion:
                                    canvasCtrl.writeQuestionToBoard,
                                onWriteSolution:
                                    canvasCtrl.writeSolutionToBoard,
                              ),
                              onInsertImage: () => showSnackBar(
                                context,
                                'Image upload coming soon on mobile board.',
                              ),
                              onInsertPdf: () => showSnackBar(
                                context,
                                'PDF attachment coming soon on mobile board.',
                              ),
                              onInsertCodeBlock: () => setState(
                                () => _surfaceView = isExpanded
                                    ? _BoardSurfaceView.split
                                    : _BoardSurfaceView.code,
                              ),
                              onInsertGraph: () => showSnackBar(
                                context,
                                'Interactive graph insertion coming soon on mobile board.',
                              ),
                              onSelectSurfaceView: (viewKey) => setState(() {
                                _surfaceView = switch (viewKey) {
                                  'code' => _BoardSurfaceView.code,
                                  'split' => _BoardSurfaceView.split,
                                  _ => _BoardSurfaceView.board,
                                };
                              }),
                              onLeaveSession: () => _handleHangUp(context),
                            ),
                          ),

                        // Overlay Drawer with blurred backdrop (never pushes board)
                        if (hasSidePanel || _isChatOpen)
                          Positioned.fill(
                            child: BoardCompactSideDrawerOverlay(
                              maxWidth: maxW,
                              onDismiss: () => setState(() {
                                _isPlanOpen = false;
                                _isChatOpen = false;
                                _responsesPanelTarget = null;
                              }),
                              child: _isChatOpen
                                  ? _BoardChatDrawerHost(
                                      chatBloc: _chatBloc!,
                                      currentUserId: user?.id ?? '',
                                      onClose: () =>
                                          setState(() => _isChatOpen = false),
                                    )
                                  : sidePanel,
                            ),
                          ),
                      ],
                    ),
                  );

                  return workspace;
                },
              );
            },
          ),
        ),
      ),
    );
  }
}


class _BoardClassworkModeStrip extends StatelessWidget {
  const _BoardClassworkModeStrip({
    required this.mode,
    required this.questions,
    required this.pageIndex,
    required this.isTeacher,
    required this.questionDetailsById,
    required this.onPageChanged,
    required this.onOpenQuestionBank,
    required this.onOpenAnswer,
  });

  final BoardMode mode;
  final List<BoardQuestion> questions;
  final int pageIndex;
  final bool isTeacher;
  final Map<String, dynamic> questionDetailsById;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onOpenQuestionBank;
  final void Function(BoardQuestion question, int index) onOpenAnswer;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final total = questions.isEmpty ? 1 : questions.length;
    final clamped = pageIndex.clamp(0, total - 1);
    final current = questions.isNotEmpty ? questions[clamped] : null;
    final stem = current == null
        ? null
        : (current.question?.stem ??
            (questionDetailsById[current.questionId]?.stem as String?) ??
            'Question ${clamped + 1}');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Material(
          color: pallet.card.withValues(alpha: 0.95),
          elevation: 6,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pallet.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: pallet.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${mode.label} · ${questions.isEmpty ? 'No questions yet' : 'Q${clamped + 1} of $total'}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: pallet.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (questions.isNotEmpty) ...[
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            clamped > 0 ? () => onPageChanged(clamped - 1) : null,
                        icon: const Icon(LucideIcons.chevronLeft, size: 15),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: clamped < total - 1
                            ? () => onPageChanged(clamped + 1)
                            : null,
                        icon: const Icon(LucideIcons.chevronRight, size: 15),
                      ),
                      if (!isTeacher && current != null)
                        FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          onPressed: () => onOpenAnswer(current, clamped),
                          child: const Text('Answer', style: TextStyle(fontSize: 11.5)),
                        ),
                    ] else if (isTeacher)
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        onPressed: onOpenQuestionBank,
                        icon: const Icon(LucideIcons.plus, size: 13),
                        label: const Text(
                          'Assign question',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ),
                  ],
                ),
                if (stem != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    stem,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardChatDrawerHost extends StatefulWidget {
  const _BoardChatDrawerHost({
    required this.chatBloc,
    required this.currentUserId,
    required this.onClose,
  });

  final MessagesBloc chatBloc;
  final String currentUserId;
  final VoidCallback onClose;

  @override
  State<_BoardChatDrawerHost> createState() => _BoardChatDrawerHostState();
}

class _BoardChatDrawerHostState extends State<_BoardChatDrawerHost> {
  bool _autoSelected = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.chatBloc,
      child: BlocBuilder<MessagesBloc, MessagesState>(
        builder: (context, state) {
          if (!_autoSelected &&
              state.selectedConversationId == null &&
              state.conversations.isNotEmpty) {
            _autoSelected = true;
            final preferred = state.conversations.firstWhere(
              (c) => c.type == 'classroom_group' || c.type == 'group',
              orElse: () => state.conversations.first,
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.chatBloc.add(MessagesConversationSelected(preferred.id));
            });
          }

          return MessagesChatRoomPane(
            conversation: state.selectedConversation,
            messages: state.activeMessages,
            currentUserId: widget.currentUserId,
            isLoading: state.isLoadingList || state.isLoadingRoom,
            isSending: state.isSending,
            showBackButton: true,
            onBack: widget.onClose,
            onSend: (text) {
              final convId = state.selectedConversationId;
              if (convId == null || widget.currentUserId.isEmpty) return;
              widget.chatBloc.add(
                MessagesSendRequested(
                  conversationId: convId,
                  senderId: widget.currentUserId,
                  content: text,
                ),
              );
            },
            onToggleReaction: (msgId, emoji) {
              final convId = state.selectedConversationId;
              if (convId == null || widget.currentUserId.isEmpty) return;
              widget.chatBloc.add(
                MessagesReactionToggled(
                  conversationId: convId,
                  messageId: msgId,
                  userId: widget.currentUserId,
                  emoji: emoji,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
