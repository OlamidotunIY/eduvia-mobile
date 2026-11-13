part of 'classroom_detail_bloc.dart';

@immutable
sealed class ClassroomDetailState {
  const ClassroomDetailState();
}

final class ClassroomDetailInitial extends ClassroomDetailState {
  const ClassroomDetailInitial();
}

final class ClassroomDetailLoading extends ClassroomDetailState {
  const ClassroomDetailLoading();
}

final class ClassroomDetailLoaded extends ClassroomDetailState {
  const ClassroomDetailLoaded({
    required this.classroom,
    required this.lessons,
    required this.students,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final Classroom classroom;
  final List<Lesson> lessons;
  final List<ClassroomStudent> students;
  final bool isSubmitting;
  final String? feedbackMessage;
  final bool feedbackIsError;

  ClassroomDetailLoaded copyWith({
    Classroom? classroom,
    List<Lesson>? lessons,
    List<ClassroomStudent>? students,
    bool? isSubmitting,
    String? feedbackMessage,
    bool? feedbackIsError,
    bool clearFeedback = false,
  }) {
    return ClassroomDetailLoaded(
      classroom: classroom ?? this.classroom,
      lessons: lessons ?? this.lessons,
      students: students ?? this.students,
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

final class ClassroomDetailFailure extends ClassroomDetailState {
  const ClassroomDetailFailure(this.message);

  final String message;
}
