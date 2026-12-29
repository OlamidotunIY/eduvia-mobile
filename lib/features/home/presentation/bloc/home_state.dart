part of 'home_bloc.dart';

@immutable
sealed class HomeState {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeFailure extends HomeState {
  const HomeFailure(this.message);

  final String message;
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.lessons,
    this.classrooms = const [],
    this.notifications = const [],
    this.unreadNotificationsCount = 0,
  });

  final List<Lesson> lessons;
  final List<Classroom> classrooms;
  final List<AppNotification> notifications;
  final int unreadNotificationsCount;

  List<Lesson> get liveLessons =>
      lessons.where((l) => l.isCurrentlyLiveNow()).toList();

  List<Lesson> get upcomingLessons => lessons
      .where((l) => l.status.isScheduled || (l.status.isLive && !l.isCurrentlyLiveNow()))
      .toList();

  List<Lesson> get recentLessons => lessons
      .where((l) => l.status.isEnded)
      .toList()
      .reversed
      .take(5)
      .toList();

  HomeLoaded copyWith({
    List<Lesson>? lessons,
    List<Classroom>? classrooms,
    List<AppNotification>? notifications,
    int? unreadNotificationsCount,
  }) {
    return HomeLoaded(
      lessons: lessons ?? this.lessons,
      classrooms: classrooms ?? this.classrooms,
      notifications: notifications ?? this.notifications,
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
    );
  }
}
