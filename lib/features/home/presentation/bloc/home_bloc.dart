import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/domain/usecases/list_classrooms.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._listOrganizationLessons,
    this._listClassrooms,
    this._notificationsRepository,
  }) : super(const HomeInitial()) {
    on<HomeLoadRequested>(_onLoadRequested);
    on<HomeMarkNotificationsRead>(_onMarkNotificationsRead);
  }

  final ListOrganizationLessons _listOrganizationLessons;
  final ListClassrooms? _listClassrooms;
  final NotificationsRepository? _notificationsRepository;

  Future<void> _onLoadRequested(
    HomeLoadRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());

    final lessonsFuture = _listOrganizationLessons(
      ListOrganizationLessonsParams(organizationId: event.organizationId),
    );
    final classroomsUsecase = _listClassrooms;
    final classroomsFuture = classroomsUsecase != null
        ? classroomsUsecase(
            ListClassroomsParams(organizationId: event.organizationId),
          )
        : Future.value(null);
    final notificationsRepo = _notificationsRepository;
    final notificationsFuture = notificationsRepo != null
        ? notificationsRepo.listNotifications(limit: 20)
        : Future.value(null);
    final unreadFuture = notificationsRepo != null
        ? notificationsRepo.getUnreadCount()
        : Future.value(null);

    final lessonsRes = await lessonsFuture;
    final classroomsRes = await classroomsFuture;
    final notificationsRes = await notificationsFuture;
    final unreadRes = await unreadFuture;

    final classrooms =
        classroomsRes?.fold((_) => null, (items) => items) ??
        const <Classroom>[];
    final notifications =
        notificationsRes?.fold((_) => null, (items) => items) ??
        const <AppNotification>[];
    final unreadCount =
        unreadRes?.fold((_) => null, (count) => count) ??
        notifications.where((n) => n.isUnread).length;

    lessonsRes.fold((failure) => emit(HomeFailure(failure.message)), (lessons) {
      final sorted = [...lessons]
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      emit(
        HomeLoaded(
          lessons: sorted,
          classrooms: classrooms,
          notifications: notifications,
          unreadNotificationsCount: unreadCount,
        ),
      );
    });
  }

  Future<void> _onMarkNotificationsRead(
    HomeMarkNotificationsRead event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is! HomeLoaded) return;

    final now = DateTime.now();
    final updatedNotifications = current.notifications
        .map((n) {
          if (event.notificationId == null || n.id == event.notificationId) {
            return AppNotification(
              id: n.id,
              type: n.type,
              title: n.title,
              body: n.body,
              status: 'read',
              readAt: n.readAt ?? now,
              createdAt: n.createdAt,
            );
          }
          return n;
        })
        .toList(growable: false);

    final updatedUnread = updatedNotifications.where((n) => n.isUnread).length;
    emit(
      current.copyWith(
        notifications: updatedNotifications,
        unreadNotificationsCount: event.notificationId == null
            ? 0
            : updatedUnread,
      ),
    );

    await _notificationsRepository?.markAsRead(
      notificationId: event.notificationId,
    );
  }
}
