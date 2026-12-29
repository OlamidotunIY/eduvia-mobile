import 'dart:async';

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
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_video_sidebar.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
  final bool _cardsCollapsed = false;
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
              final canvasCtrl = _canvasController!;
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

                        // Bottom Dock: Hidden completely for students in Teach mode (zero controls)
                        if (!isStudentTeachView)
                        Positioned.fill(
                          child: BoardBottomOverlay(
                            controller: canvasCtrl,
                            scrollController: _scrollController,
                            board: board,
                            isReadOnly: isReadOnly,
                            maxWidth: maxW,
                            isTeacher: isTeacher,
                            isPlanOpen: _isPlanOpen,
                            isCodeOrSplit:
                                _surfaceView != _BoardSurfaceView.board,
                            onSwitchMode: (m) => bloc.add(
                              BoardModeSwitched(
                                organizationId: board.orgId,
                                lessonId: board.lessonId,
                                boardId: board.id,
                                mode: m,
                              ),
                            ),
                            onTogglePlan: () => setState(() {
                              _responsesPanelTarget = null;
                              _isPlanOpen = !_isPlanOpen;
                            }),
                            onToggleLock: () => bloc.add(
                              BoardLockToggled(
                                organizationId: board.orgId,
                                lessonId: board.lessonId,
                                boardId: board.id,
                                lock: !board.isLocked,
                              ),
                            ),
                            onAttachQuestion: () =>
                                BoardModals.openAttachQuestionSheet(
                                  context,
                                  loaded,
                                ),
                            onAddStickyNote: () =>
                                BoardModals.openStickyNoteDialog(
                                  context,
                                  loaded,
                                ),
                            onImportFromLesson: () =>
                                BoardModals.openImportSheet(
                                  context,
                                  loaded,
                                  widget.lesson,
                                ),
                            onCycleSurfaceView: () => setState(() {
                              _surfaceView = switch (_surfaceView) {
                                _BoardSurfaceView.board => isExpanded
                                    ? _BoardSurfaceView.split
                                    : _BoardSurfaceView.code,
                                _BoardSurfaceView.split =>
                                    _BoardSurfaceView.code,
                                _BoardSurfaceView.code =>
                                    _BoardSurfaceView.board,
                              };
                            }),
                            onLeaveSession: () => _handleBack(context),
                          ),
                        ),
                        if (!isExpanded && hasSidePanel)
                          Positioned.fill(
                            child: BoardCompactSideDrawerOverlay(
                              maxWidth: maxW,
                              onDismiss: () => setState(() {
                                _isPlanOpen = false;
                                _responsesPanelTarget = null;
                              }),
                              child: sidePanel,
                            ),
                          ),
                      ],
                    ),
                  );

                  if (!isExpanded) return workspace;

                  return Row(
                    children: [
                      Expanded(child: workspace),
                      if (hasSidePanel)
                        Container(
                          width: 360,
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(color: context.pallet.border),
                            ),
                          ),
                          child: sidePanel,
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
