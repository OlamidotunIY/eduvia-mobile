import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_board_by_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_my_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_board_responses.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/save_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/set_board_lock.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/submit_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/switch_board_mode.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

part 'board_event.dart';
part 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardState> {
  BoardBloc({
    required this._getBoardByLesson,
    required this._saveBoardPlan,
    required this._completeBoardPlan,
    required this._switchBoardMode,
    required this._setBoardLock,
    required this._getMyBoardResponse,
    required this._listBoardResponses,
    required this._submitBoardResponse,
    required this._markBoardResponse,
  }) : super(const BoardInitial()) {
    on<BoardLoadRequested>(_onLoadRequested);
    on<BoardPlanSaved>(_onPlanSaved);
    on<BoardPlanCompleted>(_onPlanCompleted);
    on<BoardModeSwitched>(_onModeSwitched);
    on<BoardLockToggled>(_onLockToggled);
    on<BoardMyResponsesRequested>(_onLoadMyResponses);
    on<BoardQuestionResponsesRequested>(_onLoadQuestionResponses);
    on<BoardResponseSubmitted>(_onResponseSubmitted);
    on<BoardResponseMarked>(_onResponseMarked);
  }

  final GetBoardByLesson _getBoardByLesson;
  final SaveBoardPlan _saveBoardPlan;
  final CompleteBoardPlan _completeBoardPlan;
  final SwitchBoardMode _switchBoardMode;
  final SetBoardLock _setBoardLock;
  final GetMyBoardResponse _getMyBoardResponse;
  final ListBoardResponses _listBoardResponses;
  final SubmitBoardResponse _submitBoardResponse;
  final MarkBoardResponse _markBoardResponse;

  Future<void> _onLoadRequested(
    BoardLoadRequested event,
    Emitter<BoardState> emit,
  ) async {
    emit(const BoardLoading());
    final res = await _getBoardByLesson(
      GetBoardByLessonParams(lessonId: event.lessonId),
    );

    await res.fold(
      (failure) async => emit(BoardFailure(failure.message)),
      (board) async {
        emit(BoardLoaded(board: board));
        if (event.loadStudentResponses && board.questions.isNotEmpty) {
          add(BoardMyResponsesRequested(board: board));
        }
      },
    );
  }

  Future<void> _onPlanSaved(
    BoardPlanSaved event,
    Emitter<BoardState> emit,
  ) => _mutateBoard(
    emit: emit,
    lessonId: event.lessonId,
    action: () => _saveBoardPlan(
      SaveBoardPlanParams(
        organizationId: event.organizationId,
        boardId: event.boardId,
        learningObjectives: event.learningObjectives,
        topicsCovered: event.topicsCovered,
        teachingNotes: event.teachingNotes,
        homeworkDescription: event.homeworkDescription,
      ),
    ),
    successMessage: 'Lesson plan saved.',
  );

  Future<void> _onPlanCompleted(
    BoardPlanCompleted event,
    Emitter<BoardState> emit,
  ) => _mutateBoard(
    emit: emit,
    lessonId: event.lessonId,
    action: () => _completeBoardPlan(
      CompleteBoardPlanParams(
        organizationId: event.organizationId,
        boardId: event.boardId,
      ),
    ),
    successMessage: 'Lesson plan marked complete.',
  );

  Future<void> _onModeSwitched(
    BoardModeSwitched event,
    Emitter<BoardState> emit,
  ) => _mutateBoard(
    emit: emit,
    lessonId: event.lessonId,
    action: () => _switchBoardMode(
      SwitchBoardModeParams(
        organizationId: event.organizationId,
        boardId: event.boardId,
        mode: event.mode,
      ),
    ),
    successMessage: 'Switched board to ${event.mode.label} mode.',
  );

  Future<void> _onLockToggled(
    BoardLockToggled event,
    Emitter<BoardState> emit,
  ) => _mutateBoard(
    emit: emit,
    lessonId: event.lessonId,
    action: () => _setBoardLock(
      SetBoardLockParams(
        organizationId: event.organizationId,
        boardId: event.boardId,
        lock: event.lock,
      ),
    ),
    successMessage: event.lock ? 'Board locked.' : 'Board unlocked.',
  );

  Future<void> _onLoadMyResponses(
    BoardMyResponsesRequested event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    if (current is! BoardLoaded) return;

    final map = <String, StudentBoardResponse>{};
    for (final q in event.board.questions) {
      final res = await _getMyBoardResponse(
        GetMyBoardResponseParams(
          boardId: event.board.id,
          boardQuestionId: q.id,
        ),
      );
      res.fold((_) {}, (value) {
        if (value != null) {
          map[q.id] = value;
        }
      });
    }
    final latest = state;
    if (latest is BoardLoaded) {
      emit(latest.copyWith(myResponsesByQuestionId: map));
    }
  }

  Future<void> _onLoadQuestionResponses(
    BoardQuestionResponsesRequested event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    if (current is! BoardLoaded) return;

    final res = await _listBoardResponses(
      ListBoardResponsesParams(
        boardId: event.boardId,
        boardQuestionId: event.boardQuestionId,
      ),
    );
    res.fold(
      (failure) => emit(
        current.copyWith(
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (responses) {
        final next = Map<String, List<StudentBoardResponse>>.from(
          current.responsesByQuestionId,
        )..[event.boardQuestionId] = responses;
        emit(current.copyWith(responsesByQuestionId: next));
      },
    );
  }

  Future<void> _onResponseSubmitted(
    BoardResponseSubmitted event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    if (current is! BoardLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final res = await _submitBoardResponse(
      SubmitBoardResponseParams(
        boardId: event.boardId,
        boardQuestionId: event.boardQuestionId,
        responseType: event.responseType,
        textContent: event.textContent,
        selectedOption: event.selectedOption,
      ),
    );

    await res.fold(
      (failure) async => emit(
        current.copyWith(
          isSubmitting: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (_) async {
        final myRes = await _getMyBoardResponse(
          GetMyBoardResponseParams(
            boardId: event.boardId,
            boardQuestionId: event.boardQuestionId,
          ),
        );
        final updatedMap = Map<String, StudentBoardResponse>.from(
          current.myResponsesByQuestionId,
        );
        myRes.fold((_) {}, (value) {
          if (value != null) {
            updatedMap[event.boardQuestionId] = value;
          }
        });
        emit(
          current.copyWith(
            isSubmitting: false,
            myResponsesByQuestionId: updatedMap,
            feedbackMessage: 'Response submitted.',
            feedbackIsError: false,
          ),
        );
      },
    );
  }

  Future<void> _onResponseMarked(
    BoardResponseMarked event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    if (current is! BoardLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final res = await _markBoardResponse(
      MarkBoardResponseParams(
        boardId: event.boardId,
        boardQuestionId: event.boardQuestionId,
        responseId: event.responseId,
        marksAwarded: event.marksAwarded,
        maxMarks: event.maxMarks,
        feedback: event.feedback,
      ),
    );

    await res.fold(
      (failure) async => emit(
        current.copyWith(
          isSubmitting: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (_) async {
        final responsesRes = await _listBoardResponses(
          ListBoardResponsesParams(
            boardId: event.boardId,
            boardQuestionId: event.boardQuestionId,
          ),
        );
        final updatedMap = Map<String, List<StudentBoardResponse>>.from(
          current.responsesByQuestionId,
        );
        responsesRes.fold((_) {}, (list) {
          updatedMap[event.boardQuestionId] = list;
        });
        emit(
          current.copyWith(
            isSubmitting: false,
            responsesByQuestionId: updatedMap,
            feedbackMessage: 'Response marked.',
            feedbackIsError: false,
          ),
        );
      },
    );
  }

  Future<void> _mutateBoard({
    required Emitter<BoardState> emit,
    required String lessonId,
    required Future<Either<Failure, Unit>> Function() action,
    required String successMessage,
  }) async {
    final current = state;
    if (current is! BoardLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final res = await action();
    await res.fold(
      (failure) async => emit(
        current.copyWith(
          isSubmitting: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (_) async {
        final refreshed = await _getBoardByLesson(
          GetBoardByLessonParams(lessonId: lessonId),
        );
        refreshed.fold(
          (failure) => emit(
            current.copyWith(
              isSubmitting: false,
              feedbackMessage: failure.message,
              feedbackIsError: true,
            ),
          ),
          (board) => emit(
            current.copyWith(
              board: board,
              isSubmitting: false,
              feedbackMessage: successMessage,
              feedbackIsError: false,
            ),
          ),
        );
      },
    );
  }
}
