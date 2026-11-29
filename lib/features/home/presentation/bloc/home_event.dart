part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {
  const HomeEvent();
}

final class HomeLoadRequested extends HomeEvent {
  const HomeLoadRequested({required this.organizationId});

  final String organizationId;
}

final class HomeMarkNotificationsRead extends HomeEvent {
  const HomeMarkNotificationsRead({this.notificationId});

  final String? notificationId;
}
