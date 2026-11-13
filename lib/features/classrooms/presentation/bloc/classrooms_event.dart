part of 'classrooms_bloc.dart';

@immutable
sealed class ClassroomsEvent {
  const ClassroomsEvent();
}

final class ClassroomsLoadRequested extends ClassroomsEvent {
  const ClassroomsLoadRequested({
    required this.organizationId,
    this.teacherId,
  });

  final String organizationId;
  final String? teacherId;
}
