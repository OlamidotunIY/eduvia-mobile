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
    this.isSubmitting = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final LessonBoard board;
  final Map<String, StudentBoardResponse> myResponsesByQuestionId;
  final Map<String, List<StudentBoardResponse>> responsesByQuestionId;
  final bool isSubmitting;
  final String? feedbackMessage;
  final bool feedbackIsError;

  BoardLoaded copyWith({
    LessonBoard? board,
    Map<String, StudentBoardResponse>? myResponsesByQuestionId,
    Map<String, List<StudentBoardResponse>>? responsesByQuestionId,
    bool? isSubmitting,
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
      isSubmitting: isSubmitting ?? this.isSubmitting,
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
