import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/cancel_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/mark_lesson_no_show.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/reschedule_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/start_lesson.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

part 'lesson_detail_event.dart';
part 'lesson_detail_state.dart';

class LessonDetailBloc extends Bloc<LessonDetailEvent, LessonDetailState> {
  LessonDetailBloc({
    required this._getLesson,
    required this._startLesson,
    required this._completeLesson,
    required this._rescheduleLesson,
    required this._cancelLesson,
    required this._markLessonNoShow,
  }) : super(const LessonDetailInitial()) {
    on<LessonDetailLoadRequested>(_onLoadRequested);
    on<LessonStarted>(_onStarted);
    on<LessonCompleted>(_onCompleted);
    on<LessonRescheduled>(_onRescheduled);
    on<LessonCancelled>(_onCancelled);
    on<LessonNoShowMarked>(_onNoShowMarked);
  }

  final GetLesson _getLesson;
  final StartLesson _startLesson;
  final CompleteLesson _completeLesson;
  final RescheduleLesson _rescheduleLesson;
  final CancelLesson _cancelLesson;
  final MarkLessonNoShow _markLessonNoShow;

  Future<void> _onLoadRequested(
    LessonDetailLoadRequested event,
    Emitter<LessonDetailState> emit,
  ) async {
    emit(const LessonDetailLoading());
    final res = await _getLesson(
      GetLessonParams(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
      ),
    );
    res.fold(
      (failure) => emit(LessonDetailFailure(failure.message)),
      (lesson) => emit(LessonDetailLoaded(lesson: lesson)),
    );
  }

  Future<void> _onStarted(
    LessonStarted event,
    Emitter<LessonDetailState> emit,
  ) => _runAction(
    emit: emit,
    organizationId: event.organizationId,
    lessonId: event.lessonId,
    action: () => _startLesson(
      StartLessonParams(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
      ),
    ),
    successMessage: 'Lesson started — learners can now join.',
  );

  Future<void> _onCompleted(
    LessonCompleted event,
    Emitter<LessonDetailState> emit,
  ) => _runAction(
    emit: emit,
    organizationId: event.organizationId,
    lessonId: event.lessonId,
    action: () => _completeLesson(
      CompleteLessonParams(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
      ),
    ),
    successMessage: 'Lesson ended and marked completed.',
  );

  Future<void> _onRescheduled(
    LessonRescheduled event,
    Emitter<LessonDetailState> emit,
  ) => _runAction(
    emit: emit,
    organizationId: event.organizationId,
    lessonId: event.lessonId,
    action: () => _rescheduleLesson(
      RescheduleLessonParams(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
        scheduledAt: event.scheduledAt,
        durationMins: event.durationMins,
      ),
    ),
    successMessage: 'Lesson rescheduled.',
  );

  Future<void> _onCancelled(
    LessonCancelled event,
    Emitter<LessonDetailState> emit,
  ) => _runAction(
    emit: emit,
    organizationId: event.organizationId,
    lessonId: event.lessonId,
    action: () => _cancelLesson(
      CancelLessonParams(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
        reason: event.reason,
      ),
    ),
    successMessage: 'Lesson cancelled.',
  );

  Future<void> _onNoShowMarked(
    LessonNoShowMarked event,
    Emitter<LessonDetailState> emit,
  ) => _runAction(
    emit: emit,
    organizationId: event.organizationId,
    lessonId: event.lessonId,
    action: () => _markLessonNoShow(
      MarkLessonNoShowParams(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
        isStudentNoShow: event.isStudentNoShow,
      ),
    ),
    successMessage: event.isStudentNoShow
        ? 'Marked as student no-show.'
        : 'Marked as teacher no-show.',
  );

  Future<void> _runAction({
    required Emitter<LessonDetailState> emit,
    required String organizationId,
    required String lessonId,
    required Future<Either<Failure, Unit>> Function() action,
    required String successMessage,
  }) async {
    final current = state;
    if (current is! LessonDetailLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final result = await action();
    await result.fold(
      (failure) async => emit(
        current.copyWith(
          isSubmitting: false,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (_) async {
        final refreshed = await _getLesson(
          GetLessonParams(
            organizationId: organizationId,
            lessonId: lessonId,
          ),
        );
        refreshed.fold(
          (failure) => emit(
            current.copyWith(
              isSubmitting: false,
              feedbackMessage: failure.message,
              feedbackIsError: true,
            ),
          ),
          (lesson) => emit(
            LessonDetailLoaded(
              lesson: lesson,
              isSubmitting: false,
              feedbackMessage: successMessage,
            ),
          ),
        );
      },
    );
  }
}
