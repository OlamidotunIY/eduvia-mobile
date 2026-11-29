part of 'lesson_detail_bloc.dart';

@immutable
sealed class LessonDetailState {
  const LessonDetailState();
}

final class LessonDetailInitial extends LessonDetailState {
  const LessonDetailInitial();
}

final class LessonDetailLoading extends LessonDetailState {
  const LessonDetailLoading();
}

final class LessonDetailLoaded extends LessonDetailState {
  const LessonDetailLoaded({
    required this.lesson,
    this.board,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final Lesson lesson;
  final LessonBoard? board;
  final bool isSubmitting;
  final String? feedbackMessage;
  final bool feedbackIsError;

  LessonDetailLoaded copyWith({
    Lesson? lesson,
    LessonBoard? board,
    bool? isSubmitting,
    String? feedbackMessage,
    bool? feedbackIsError,
    bool clearFeedback = false,
  }) {
    return LessonDetailLoaded(
      lesson: lesson ?? this.lesson,
      board: board ?? this.board,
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

final class LessonDetailFailure extends LessonDetailState {
  const LessonDetailFailure(this.message);

  final String message;
}
