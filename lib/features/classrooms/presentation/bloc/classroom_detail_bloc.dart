import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/get_classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classroom_students.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'classroom_detail_event.dart';
part 'classroom_detail_state.dart';

class ClassroomDetailBloc
    extends Bloc<ClassroomDetailEvent, ClassroomDetailState> {
  ClassroomDetailBloc({
    required this._getClassroom,
    required this._listClassroomStudents,
    required this._lessonsRepository,
  }) : super(const ClassroomDetailInitial()) {
    on<ClassroomDetailLoadRequested>(_onLoadRequested);
    on<ClassroomLessonScheduled>(_onScheduleRequested);
    on<ClassroomLessonStarted>(_onStartRequested);
    on<ClassroomLessonCompleted>(_onCompleteRequested);
  }

  final GetClassroom _getClassroom;
  final ListClassroomStudents _listClassroomStudents;
  final LessonsRepository _lessonsRepository;

  Future<void> _onLoadRequested(
    ClassroomDetailLoadRequested event,
    Emitter<ClassroomDetailState> emit,
  ) async {
    emit(const ClassroomDetailLoading());

    final classroomFuture = _getClassroom(
      GetClassroomParams(
        organizationId: event.organizationId,
        classroomId: event.classroomId,
      ),
    );
    final lessonsFuture = _lessonsRepository.listClassroomLessons(
      organizationId: event.organizationId,
      classroomId: event.classroomId,
    );
    final studentsFuture = event.includeStudents
        ? _listClassroomStudents(
            ListClassroomStudentsParams(
              organizationId: event.organizationId,
              classroomId: event.classroomId,
            ),
          )
        : null;

    final classroomRes = await classroomFuture;
    final lessonsRes = await lessonsFuture;
    final studentsRes = studentsFuture == null ? null : await studentsFuture;

    classroomRes.fold(
      (failure) => emit(ClassroomDetailFailure(failure.message)),
      (classroom) {
        final lessons = lessonsRes.getOrElse((_) => const []);
        final sortedLessons = [...lessons]
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        final students = studentsRes?.getOrElse((_) => const []) ?? const [];
        emit(
          ClassroomDetailLoaded(
            classroom: classroom,
            lessons: sortedLessons,
            students: students,
          ),
        );
      },
    );
  }

  Future<void> _onScheduleRequested(
    ClassroomLessonScheduled event,
    Emitter<ClassroomDetailState> emit,
  ) async {
    final current = state;
    if (current is! ClassroomDetailLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final res = await _lessonsRepository.scheduleLesson(
      organizationId: event.organizationId,
      classroomId: event.classroomId,
      scheduledAt: event.scheduledAt,
      durationMins: event.durationMins,
      teacherId: event.teacherId,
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
        final lessonsRes = await _lessonsRepository.listClassroomLessons(
          organizationId: event.organizationId,
          classroomId: event.classroomId,
        );
        final lessons = lessonsRes.getOrElse((_) => current.lessons);
        final sorted = [...lessons]
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        emit(
          current.copyWith(
            lessons: sorted,
            isSubmitting: false,
            feedbackMessage: 'Lesson scheduled.',
            feedbackIsError: false,
          ),
        );
      },
    );
  }

  Future<void> _onStartRequested(
    ClassroomLessonStarted event,
    Emitter<ClassroomDetailState> emit,
  ) async {
    await _runLessonTransition(
      emit: emit,
      organizationId: event.organizationId,
      classroomId: event.classroomId,
      action: () => _lessonsRepository.startLesson(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
      ),
      successMessage: 'Lesson is now live.',
    );
  }

  Future<void> _onCompleteRequested(
    ClassroomLessonCompleted event,
    Emitter<ClassroomDetailState> emit,
  ) async {
    await _runLessonTransition(
      emit: emit,
      organizationId: event.organizationId,
      classroomId: event.classroomId,
      action: () => _lessonsRepository.completeLesson(
        organizationId: event.organizationId,
        lessonId: event.lessonId,
      ),
      successMessage: 'Lesson marked completed.',
    );
  }

  Future<void> _runLessonTransition({
    required Emitter<ClassroomDetailState> emit,
    required String organizationId,
    required String classroomId,
    required Future<dynamic> Function() action,
    required String successMessage,
  }) async {
    final current = state;
    if (current is! ClassroomDetailLoaded) return;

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
        final lessonsRes = await _lessonsRepository.listClassroomLessons(
          organizationId: organizationId,
          classroomId: classroomId,
        );
        final lessons = lessonsRes.getOrElse((_) => current.lessons);
        final sorted = [...lessons]
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        emit(
          current.copyWith(
            lessons: sorted,
            isSubmitting: false,
            feedbackMessage: successMessage,
            feedbackIsError: false,
          ),
        );
      },
    );
  }
}
