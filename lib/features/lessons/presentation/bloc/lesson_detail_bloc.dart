/// Purpose: Manages lesson detail state, board summary, active learner roster, and lifecycle actions.
/// Responsibilities: Loads Lesson, LessonBoard, and active ClassroomStudent roster via domain use cases.
/// Non-responsibilities: Performs no direct HTTP/Dio calls or UI rendering.
/// Collaborators: GetLesson, GetBoardByLesson, ListClassroomStudents, LessonDetailPage.
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classroom_students.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/cancel_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/complete_lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/get_board_by_lesson.dart';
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
    required GetLesson getLesson,
    required StartLesson startLesson,
    required CompleteLesson completeLesson,
    required RescheduleLesson rescheduleLesson,
    required CancelLesson cancelLesson,
    required MarkLessonNoShow markLessonNoShow,
    this.getBoardByLesson,
    this.listClassroomStudents,
  }) : _getLesson = getLesson,
       _startLesson = startLesson,
       _completeLesson = completeLesson,
       _rescheduleLesson = rescheduleLesson,
       _cancelLesson = cancelLesson,
       _markLessonNoShow = markLessonNoShow,
       super(const LessonDetailInitial()) {
    on<LessonDetailLoadRequested>(_onLoad);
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
  final GetBoardByLesson? getBoardByLesson;
  final ListClassroomStudents? listClassroomStudents;

  Future<void> _onLoad(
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
    await res.fold(
      (failure) async => emit(LessonDetailFailure(failure.message)),
      (lesson) async {
        LessonBoard? board;
        List<ClassroomStudent> students = const [];
        final boardFetcher = getBoardByLesson;
        final studentsFetcher = listClassroomStudents;
        final futures = <Future<void>>[
          if (boardFetcher != null)
            boardFetcher(GetBoardByLessonParams(lessonId: event.lessonId))
                .then((r) => r.fold((_) {}, (v) => board = v)),
          if (studentsFetcher != null && lesson.classroomId.isNotEmpty)
            studentsFetcher(
              ListClassroomStudentsParams(
                organizationId: event.organizationId,
                classroomId: lesson.classroomId,
              ),
            ).then((r) => r.fold((_) {}, (v) => students = v)),
        ];
        if (futures.isNotEmpty) {
          await Future.wait(futures);
        }
        emit(
          LessonDetailLoaded(
            lesson: lesson,
            board: board,
            students: students,
          ),
        );
      },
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
    successMessage: 'Lesson is now live.',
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
    successMessage: 'Lesson marked completed.',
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
              board: current.board,
              students: current.students,
              teacherName: current.teacherName,
              teacherImageUrl: current.teacherImageUrl,
              coverTeacherName: current.coverTeacherName,
              isSubmitting: false,
              feedbackMessage: successMessage,
            ),
          ),
        );
      },
    );
  }
}
