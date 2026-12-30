import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/add_board_section.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/attach_board_question.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_board_by_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_my_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/import_board_content.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_board_responses.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_classroom_lessons.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/remove_board_question.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/remove_board_section.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/save_board_canvas.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/save_board_plan.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/search_question_bank.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/set_board_lock.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/submit_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/switch_board_mode.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/update_board_section.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

part 'board_event.dart';
part 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardState> {
  BoardBloc({
    required GetBoardByLesson getBoardByLesson,
    required SaveBoardPlan saveBoardPlan,
    required CompleteBoardPlan completeBoardPlan,
    required SwitchBoardMode switchBoardMode,
    required SetBoardLock setBoardLock,
    required GetMyBoardResponse getMyBoardResponse,
    required ListBoardResponses listBoardResponses,
    required SubmitBoardResponse submitBoardResponse,
    required MarkBoardResponse markBoardResponse,
    this.searchQuestionBank,
    this.attachBoardQuestion,
    this.removeBoardQuestion,
    this.saveBoardCanvas,
    this.addBoardSection,
    this.updateBoardSection,
    this.removeBoardSection,
    this.importBoardContent,
    this.listClassroomLessons,
  }) : _getBoardByLesson = getBoardByLesson,
       _saveBoardPlan = saveBoardPlan,
       _completeBoardPlan = completeBoardPlan,
       _switchBoardMode = switchBoardMode,
       _setBoardLock = setBoardLock,
       _getMyBoardResponse = getMyBoardResponse,
       _listBoardResponses = listBoardResponses,
       _submitBoardResponse = submitBoardResponse,
       _markBoardResponse = markBoardResponse,
       super(const BoardInitial()) {
    on<BoardLoadRequested>(_onLoad);
    on<BoardPlanSaved>(_onPlanSaved);
    on<BoardPlanCompleted>(_onPlanCompleted);
    on<BoardModeSwitched>(_onModeSwitched);
    on<BoardLockToggled>(_onLockToggled);
    on<BoardMyResponsesRequested>(_onLoadMyResponses);
    on<BoardQuestionResponsesRequested>(_onLoadQuestionResponses);
    on<BoardResponseSubmitted>(_onResponseSubmitted);
    on<BoardResponseMarked>(_onResponseMarked);
    on<BoardQuestionBankSearched>(_onQuestionBankSearched);
    on<BoardQuestionAttached>(_onQuestionAttached);
    on<BoardQuestionRemoved>(_onQuestionRemoved);
    on<BoardCanvasSaved>(_onCanvasSaved);
    on<BoardSectionAdded>(_onSectionAdded);
    on<BoardSectionUpdated>(_onSectionUpdated);
    on<BoardSectionRemoved>(_onSectionRemoved);
    on<BoardImportLessonsRequested>(_onImportLessonsRequested);
    on<BoardContentImported>(_onContentImported);
    on<BoardImportFromLessonRequested>(_onImportFromLessonRequested);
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
  final SearchQuestionBank? searchQuestionBank;
  final AttachBoardQuestion? attachBoardQuestion;
  final RemoveBoardQuestion? removeBoardQuestion;
  final SaveBoardCanvas? saveBoardCanvas;
  final AddBoardSection? addBoardSection;
  final UpdateBoardSection? updateBoardSection;
  final RemoveBoardSection? removeBoardSection;
  final ImportBoardContent? importBoardContent;
  final ListClassroomLessons? listClassroomLessons;

  Future<void> _onLoad(
    BoardLoadRequested event,
    Emitter<BoardState> emit,
  ) async {
    emit(const BoardLoading());
    final res = await _getBoardByLesson(
      GetBoardByLessonParams(lessonId: event.lessonId),
    );
    await res.fold((failure) async => emit(BoardFailure(failure.message)), (
      board,
    ) async {
      final loaded = BoardLoaded(board: board);
      emit(loaded);
      if (event.loadStudentResponses && board.questions.isNotEmpty) {
        add(BoardMyResponsesRequested(board: board));
      }
    });
  }

  Future<void> _onPlanSaved(BoardPlanSaved event, Emitter<BoardState> emit) =>
      _mutateBoard(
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
        imageUrl: event.imageUrl,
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

  Future<void> _onQuestionBankSearched(
    BoardQuestionBankSearched event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    final searchUseCase = searchQuestionBank;
    if (current is! BoardLoaded || searchUseCase == null) return;

    emit(current.copyWith(isLoadingQuestionBank: true, clearFeedback: true));
    final res = await searchUseCase(
      SearchQuestionBankParams(
        organizationId: event.organizationId,
        search: event.search,
        curriculumNodeIds: event.curriculumNodeIds,
      ),
    );
    final latest = state;
    if (latest is! BoardLoaded) return;

    res.fold(
      (failure) => emit(
        latest.copyWith(
          isLoadingQuestionBank: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (items) {
        final mergedDetails = Map<String, QuestionBankItem>.from(
          latest.questionDetailsById,
        );
        for (final item in items) {
          mergedDetails[item.id] = item;
        }
        emit(
          latest.copyWith(
            questionBankItems: items,
            questionDetailsById: mergedDetails,
            isLoadingQuestionBank: false,
          ),
        );
      },
    );
  }

  Future<void> _onQuestionAttached(
    BoardQuestionAttached event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    final attachUseCase = attachBoardQuestion;
    if (current is! BoardLoaded || attachUseCase == null) return;

    final updatedDetails = Map<String, QuestionBankItem>.from(
      current.questionDetailsById,
    )..[event.question.id] = event.question;
    emit(current.copyWith(questionDetailsById: updatedDetails));

    await _mutateBoard(
      emit: emit,
      lessonId: event.lessonId,
      action: () => attachUseCase(
        AttachBoardQuestionParams(
          organizationId: event.organizationId,
          boardId: event.boardId,
          questionId: event.question.id,
          maxMarks: event.maxMarks,
          mode: event.mode,
        ),
      ),
      successMessage: 'Question attached to board.',
    );
  }

  Future<void> _onQuestionRemoved(
    BoardQuestionRemoved event,
    Emitter<BoardState> emit,
  ) async {
    final removeUseCase = removeBoardQuestion;
    if (removeUseCase == null) return;

    await _mutateBoard(
      emit: emit,
      lessonId: event.lessonId,
      action: () => removeUseCase(
        RemoveBoardQuestionParams(
          organizationId: event.organizationId,
          boardId: event.boardId,
          boardQuestionId: event.boardQuestionId,
        ),
      ),
      successMessage: 'Question removed from board.',
    );
  }

  Future<void> _onCanvasSaved(
    BoardCanvasSaved event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    if (current is! BoardLoaded) return;

    final updatedBoard = current.board.copyWith(canvasState: event.canvasState);
    final saveUseCase = saveBoardCanvas;
    if (saveUseCase == null) {
      emit(current.copyWith(board: updatedBoard));
      return;
    }

    emit(current.copyWith(board: updatedBoard, isSavingCanvas: true));
    final res = await saveUseCase(
      SaveBoardCanvasParams(
        boardId: event.boardId,
        canvasState: event.canvasState,
      ),
    );
    final latest = state;
    if (latest is! BoardLoaded) return;

    res.fold(
      (failure) => emit(
        latest.copyWith(
          isSavingCanvas: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (_) => emit(
        latest.copyWith(
          isSavingCanvas: false,
          lastCanvasSavedAt: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _onSectionAdded(
    BoardSectionAdded event,
    Emitter<BoardState> emit,
  ) async {
    final addUseCase = addBoardSection;
    if (addUseCase == null) return;

    await _mutateBoard(
      emit: emit,
      lessonId: event.lessonId,
      action: () => addUseCase(
        AddBoardSectionParams(
          organizationId: event.organizationId,
          boardId: event.boardId,
          type: event.type,
          content: event.content,
          position: event.position,
          isTeacherOnly: event.isTeacherOnly,
        ),
      ),
      successMessage: 'Pinned to board.',
    );
  }

  Future<void> _onSectionUpdated(
    BoardSectionUpdated event,
    Emitter<BoardState> emit,
  ) async {
    final updateUseCase = updateBoardSection;
    if (updateUseCase == null) return;

    await _mutateBoard(
      emit: emit,
      lessonId: event.lessonId,
      action: () => updateUseCase(
        UpdateBoardSectionParams(
          organizationId: event.organizationId,
          boardId: event.boardId,
          sectionId: event.sectionId,
          content: event.content,
        ),
      ),
      successMessage: 'Board item updated.',
    );
  }

  Future<void> _onSectionRemoved(
    BoardSectionRemoved event,
    Emitter<BoardState> emit,
  ) async {
    final removeUseCase = removeBoardSection;
    if (removeUseCase == null) return;

    await _mutateBoard(
      emit: emit,
      lessonId: event.lessonId,
      action: () => removeUseCase(
        RemoveBoardSectionParams(
          organizationId: event.organizationId,
          boardId: event.boardId,
          sectionId: event.sectionId,
        ),
      ),
      successMessage: 'Board item removed.',
    );
  }

  Future<void> _onImportLessonsRequested(
    BoardImportLessonsRequested event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    final listUseCase = listClassroomLessons;
    if (current is! BoardLoaded || listUseCase == null) return;

    emit(current.copyWith(isLoadingImportLessons: true, clearFeedback: true));
    final res = await listUseCase(
      ListClassroomLessonsParams(
        organizationId: event.organizationId,
        classroomId: event.classroomId,
      ),
    );
    final latest = state;
    if (latest is! BoardLoaded) return;

    res.fold(
      (failure) => emit(
        latest.copyWith(
          isLoadingImportLessons: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (lessons) => emit(
        latest.copyWith(
          importCandidateLessons: lessons,
          isLoadingImportLessons: false,
        ),
      ),
    );
  }

  Future<void> _onContentImported(
    BoardContentImported event,
    Emitter<BoardState> emit,
  ) async {
    final importUseCase = importBoardContent;
    if (importUseCase == null) return;

    await _mutateBoard(
      emit: emit,
      lessonId: event.lessonId,
      action: () => importUseCase(
        ImportBoardContentParams(
          organizationId: event.organizationId,
          targetBoardId: event.targetBoardId,
          sourceBoardId: event.sourceBoardId,
        ),
      ),
      successMessage: 'Lesson content imported onto board.',
    );
  }

  Future<void> _onImportFromLessonRequested(
    BoardImportFromLessonRequested event,
    Emitter<BoardState> emit,
  ) async {
    final current = state;
    final importUseCase = importBoardContent;
    if (current is! BoardLoaded || importUseCase == null) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final sourceRes = await _getBoardByLesson(
      GetBoardByLessonParams(lessonId: event.sourceLessonId),
    );
    await sourceRes.fold(
      (failure) async => emit(
        current.copyWith(
          isSubmitting: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (sourceBoard) async {
        await _mutateBoard(
          emit: emit,
          lessonId: event.targetLessonId,
          action: () => importUseCase(
            ImportBoardContentParams(
              organizationId: event.organizationId,
              targetBoardId: event.targetBoardId,
              sourceBoardId: sourceBoard.id,
            ),
          ),
          successMessage: 'Lesson content imported onto board.',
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
