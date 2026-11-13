part of 'classrooms_bloc.dart';

@immutable
sealed class ClassroomsState {
  const ClassroomsState();
}

final class ClassroomsInitial extends ClassroomsState {
  const ClassroomsInitial();
}

final class ClassroomsLoading extends ClassroomsState {
  const ClassroomsLoading();
}

final class ClassroomsLoaded extends ClassroomsState {
  const ClassroomsLoaded(this.classrooms);

  final List<Classroom> classrooms;
}

final class ClassroomsFailure extends ClassroomsState {
  const ClassroomsFailure(this.message);

  final String message;
}
