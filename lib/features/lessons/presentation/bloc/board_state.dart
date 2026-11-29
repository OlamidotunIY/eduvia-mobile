part of 'board_bloc.dart';

@immutable
sealed class BoardState {
  const BoardState();
}

final class BoardInitial extends BoardState {
  const BoardInitial();
}

final class BoardLoading extends BoardState {
  const BoardLoading();
}

final class BoardLoaded extends BoardState {
  const BoardLoaded({
    required this.board,
    this.myResponsesByQuestionId = const {},
    this.responsesByQuestionId = const {},
    this.questionBankItems = const [],
    this.questionDetailsById = const {},
    this.importCandidateLessons = const [],
    this.isSubmitting = false,
    this.isSavingCanvas = false,
    this.lastCanvasSavedAt,
    this.isLoadingQuestionBank = false,
    this.isLoadingImportLessons = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final LessonBoard board;
  final Map<String, StudentBoardResponse> myResponsesByQuestionId;
  final Map<String, List<StudentBoardResponse>> responsesByQuestionId;
  final List<QuestionBankItem> questionBankItems;
  final Map<String, QuestionBankItem> questionDetailsById;
  final List<Lesson> importCandidateLessons;
  final bool isSubmitting;
  final bool isSavingCanvas;
  final DateTime? lastCanvasSavedAt;
  final bool isLoadingQuestionBank;
  final bool isLoadingImportLessons;
  final String? feedbackMessage;
  final bool feedbackIsError;

  BoardLoaded copyWith({
    LessonBoard? board,
    Map<String, StudentBoardResponse>? myResponsesByQuestionId,
    Map<String, List<StudentBoardResponse>>? responsesByQuestionId,
    List<QuestionBankItem>? questionBankItems,
    Map<String, QuestionBankItem>? questionDetailsById,
    List<Lesson>? importCandidateLessons,
    bool? isSubmitting,
    bool? isSavingCanvas,
    DateTime? lastCanvasSavedAt,
    bool? isLoadingQuestionBank,
    bool? isLoadingImportLessons,
    String? feedbackMessage,
    bool? feedbackIsError,
    bool clearFeedback = false,
  }) {
    return BoardLoaded(
      board: board ?? this.board,
      myResponsesByQuestionId:
          myResponsesByQuestionId ?? this.myResponsesByQuestionId,
      responsesByQuestionId:
          responsesByQuestionId ?? this.responsesByQuestionId,
      questionBankItems: questionBankItems ?? this.questionBankItems,
      questionDetailsById: questionDetailsById ?? this.questionDetailsById,
      importCandidateLessons:
          importCandidateLessons ?? this.importCandidateLessons,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSavingCanvas: isSavingCanvas ?? this.isSavingCanvas,
      lastCanvasSavedAt: lastCanvasSavedAt ?? this.lastCanvasSavedAt,
      isLoadingQuestionBank:
          isLoadingQuestionBank ?? this.isLoadingQuestionBank,
      isLoadingImportLessons:
          isLoadingImportLessons ?? this.isLoadingImportLessons,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: clearFeedback
          ? false
          : (feedbackIsError ?? this.feedbackIsError),
    );
  }
}

final class BoardFailure extends BoardState {
  const BoardFailure(this.message);

  final String message;
}
