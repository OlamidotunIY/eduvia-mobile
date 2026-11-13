import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classrooms.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'classrooms_event.dart';
part 'classrooms_state.dart';

class ClassroomsBloc extends Bloc<ClassroomsEvent, ClassroomsState> {
  ClassroomsBloc({required this._listClassrooms})
    : super(const ClassroomsInitial()) {
    on<ClassroomsLoadRequested>(_onLoadRequested);
  }

  final ListClassrooms _listClassrooms;

  Future<void> _onLoadRequested(
    ClassroomsLoadRequested event,
    Emitter<ClassroomsState> emit,
  ) async {
    emit(const ClassroomsLoading());
    final result = await _listClassrooms(
      ListClassroomsParams(
        organizationId: event.organizationId,
        teacherId: event.teacherId,
      ),
    );
    result.fold(
      (failure) => emit(ClassroomsFailure(failure.message)),
      (classrooms) => emit(ClassroomsLoaded(classrooms)),
    );
  }
}
