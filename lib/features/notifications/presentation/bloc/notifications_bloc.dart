import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class NotificationsEvent {
  const NotificationsEvent();
}

final class NotificationsLoadRequested extends NotificationsEvent {
  const NotificationsLoadRequested();
}

final class NotificationsFilterChanged extends NotificationsEvent {
  const NotificationsFilterChanged({required this.unreadOnly});

  final bool unreadOnly;
}

final class NotificationsMarkOneReadRequested extends NotificationsEvent {
  const NotificationsMarkOneReadRequested(this.notificationId);

  final String notificationId;
}

final class NotificationsMarkAllReadRequested extends NotificationsEvent {
  const NotificationsMarkAllReadRequested();
}

@immutable
sealed class NotificationsState {
  const NotificationsState();
}

final class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

final class NotificationsLoaded extends NotificationsState {
  const NotificationsLoaded({
    required this.allItems,
    required this.filteredItems,
    required this.unreadCount,
    this.unreadOnly = false,
  });

  final List<AppNotification> allItems;
  final List<AppNotification> filteredItems;
  final int unreadCount;
  final bool unreadOnly;
}

final class NotificationsFailure extends NotificationsState {
  const NotificationsFailure(this.message);

  final String message;
}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(this._repository) : super(const NotificationsLoading()) {
    on<NotificationsLoadRequested>(_onLoad);
    on<NotificationsFilterChanged>(_onFilterChanged);
    on<NotificationsMarkOneReadRequested>(_onMarkOne);
    on<NotificationsMarkAllReadRequested>(_onMarkAll);
  }

  final NotificationsRepository _repository;

  Future<void> _onLoad(
    NotificationsLoadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final prev = state is NotificationsLoaded
        ? state as NotificationsLoaded
        : null;
    if (prev == null) emit(const NotificationsLoading());

    final result = await _repository.listNotifications(limit: 40);
    result.fold(
      (failure) => emit(NotificationsFailure(failure.message)),
      (items) => emit(
        _buildLoaded(items, unreadOnly: prev?.unreadOnly ?? false),
      ),
    );
  }

  void _onFilterChanged(
    NotificationsFilterChanged event,
    Emitter<NotificationsState> emit,
  ) {
    final current = state;
    if (current is! NotificationsLoaded) return;
    emit(_buildLoaded(current.allItems, unreadOnly: event.unreadOnly));
  }

  Future<void> _onMarkOne(
    NotificationsMarkOneReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    final now = DateTime.now();
    final updated = current.allItems
        .map(
          (item) => item.id == event.notificationId
              ? AppNotification(
                  id: item.id,
                  type: item.type,
                  title: item.title,
                  body: item.body,
                  status: 'read',
                  readAt: item.readAt ?? now,
                  createdAt: item.createdAt,
                )
              : item,
        )
        .toList(growable: false);

    emit(_buildLoaded(updated, unreadOnly: current.unreadOnly));
    await _repository.markAsRead(notificationId: event.notificationId);
  }

  Future<void> _onMarkAll(
    NotificationsMarkAllReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    final now = DateTime.now();
    final updated = current.allItems
        .map(
          (item) => AppNotification(
            id: item.id,
            type: item.type,
            title: item.title,
            body: item.body,
            status: 'read',
            readAt: item.readAt ?? now,
            createdAt: item.createdAt,
          ),
        )
        .toList(growable: false);

    emit(_buildLoaded(updated, unreadOnly: current.unreadOnly));
    await _repository.markAsRead();
  }

  NotificationsLoaded _buildLoaded(
    List<AppNotification> items, {
    required bool unreadOnly,
  }) {
    final unreadCount = items.where((n) => n.isUnread).length;
    final filtered = unreadOnly
        ? items.where((n) => n.isUnread).toList(growable: false)
        : items;
    return NotificationsLoaded(
      allItems: items,
      filteredItems: filtered,
      unreadCount: unreadCount,
      unreadOnly: unreadOnly,
    );
  }
}
