import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum CalendarViewMode { week, month }

@immutable
sealed class CalendarEvent {
  const CalendarEvent();
}

final class CalendarLoadRequested extends CalendarEvent {
  const CalendarLoadRequested({
    required this.organizationId,
    this.anchorDate,
    this.statusFilter,
    this.mineOnly = false,
    this.teacherId,
  });

  final String organizationId;
  final DateTime? anchorDate;
  final LessonStatus? statusFilter;
  final bool mineOnly;
  final String? teacherId;
}

final class CalendarDaySelected extends CalendarEvent {
  const CalendarDaySelected(this.day);
  final DateTime day;
}

final class CalendarViewModeChanged extends CalendarEvent {
  const CalendarViewModeChanged(this.mode);
  final CalendarViewMode mode;
}

final class CalendarStatusFilterChanged extends CalendarEvent {
  const CalendarStatusFilterChanged(this.status);
  final LessonStatus? status;
}

@immutable
class CalendarState {
  const CalendarState({
    this.isLoading = false,
    this.lessons = const [],
    required this.anchorDate,
    required this.selectedDay,
    this.viewMode = CalendarViewMode.week,
    this.statusFilter,
    this.errorMessage,
  });

  final bool isLoading;
  final List<Lesson> lessons;
  final DateTime anchorDate;
  final DateTime selectedDay;
  final CalendarViewMode viewMode;
  final LessonStatus? statusFilter;
  final String? errorMessage;

  List<Lesson> get filteredLessons {
    if (statusFilter == null) return lessons;
    return lessons.where((l) => l.status == statusFilter).toList();
  }

  List<Lesson> lessonsForDay(DateTime day) {
    return filteredLessons
        .where(
          (l) =>
              l.scheduledAt.year == day.year &&
              l.scheduledAt.month == day.month &&
              l.scheduledAt.day == day.day,
        )
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  CalendarState copyWith({
    bool? isLoading,
    List<Lesson>? lessons,
    DateTime? anchorDate,
    DateTime? selectedDay,
    CalendarViewMode? viewMode,
    LessonStatus? statusFilter,
    bool clearStatusFilter = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CalendarState(
      isLoading: isLoading ?? this.isLoading,
      lessons: lessons ?? this.lessons,
      anchorDate: anchorDate ?? this.anchorDate,
      selectedDay: selectedDay ?? this.selectedDay,
      viewMode: viewMode ?? this.viewMode,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc({required ListOrganizationLessons listOrganizationLessons})
    : _listOrganizationLessons = listOrganizationLessons,
      super(
        CalendarState(
          anchorDate: DateTime.now(),
          selectedDay: DateTime.now(),
        ),
      ) {
    on<CalendarLoadRequested>(_onLoad);
    on<CalendarDaySelected>(_onDaySelected);
    on<CalendarViewModeChanged>(_onViewModeChanged);
    on<CalendarStatusFilterChanged>(_onStatusFilterChanged);
  }

  final ListOrganizationLessons _listOrganizationLessons;

  Future<void> _onLoad(
    CalendarLoadRequested event,
    Emitter<CalendarState> emit,
  ) async {
    final anchor = event.anchorDate ?? state.anchorDate;
    emit(
      state.copyWith(
        isLoading: true,
        anchorDate: anchor,
        clearError: true,
      ),
    );

    final fromDate = DateTime(anchor.year, anchor.month - 1, 1);
    final toDate = DateTime(anchor.year, anchor.month + 2, 0, 23, 59, 59);

    final result = await _listOrganizationLessons(
      ListOrganizationLessonsParams(
        organizationId: event.organizationId,
        status: event.statusFilter,
        teacherId: event.mineOnly ? event.teacherId : null,
        fromDate: fromDate,
        toDate: toDate,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (lessons) => emit(
        state.copyWith(isLoading: false, lessons: lessons, clearError: true),
      ),
    );
  }

  void _onDaySelected(
    CalendarDaySelected event,
    Emitter<CalendarState> emit,
  ) {
    emit(
      state.copyWith(
        selectedDay: event.day,
        anchorDate: event.day,
      ),
    );
  }

  void _onViewModeChanged(
    CalendarViewModeChanged event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(viewMode: event.mode));
  }

  void _onStatusFilterChanged(
    CalendarStatusFilterChanged event,
    Emitter<CalendarState> emit,
  ) {
    emit(
      state.copyWith(
        statusFilter: event.status,
        clearStatusFilter: event.status == null,
      ),
    );
  }
}
