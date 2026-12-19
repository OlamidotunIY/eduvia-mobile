import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/domain/usecases/marketplace_usecases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ApplicationStatusFilter { all, pendingReview, approved, rejected }

@immutable
sealed class MyApplicationsEvent {
  const MyApplicationsEvent();
}

final class MyApplicationsLoadRequested extends MyApplicationsEvent {
  const MyApplicationsLoadRequested();
}

final class MyApplicationsFilterChanged extends MyApplicationsEvent {
  const MyApplicationsFilterChanged(this.filter);

  final ApplicationStatusFilter filter;
}

@immutable
sealed class MyApplicationsState {
  const MyApplicationsState();
}

final class MyApplicationsLoading extends MyApplicationsState {
  const MyApplicationsLoading();
}

final class MyApplicationsLoaded extends MyApplicationsState {
  const MyApplicationsLoaded({
    required this.allItems,
    required this.filteredItems,
    this.filter = ApplicationStatusFilter.all,
  });

  final List<TeacherApplicationItem> allItems;
  final List<TeacherApplicationItem> filteredItems;
  final ApplicationStatusFilter filter;

  int get totalCount => allItems.length;
  int get pendingCount => allItems.where((a) => a.isPending).length;
  int get approvedCount => allItems.where((a) => a.isApproved).length;
  int get rejectedCount => allItems.where((a) => a.isRejected).length;
}

final class MyApplicationsFailure extends MyApplicationsState {
  const MyApplicationsFailure(this.message);

  final String message;
}

class MyApplicationsBloc
    extends Bloc<MyApplicationsEvent, MyApplicationsState> {
  MyApplicationsBloc({required ListMyApplications listMyApplications})
    : _listMyApplications = listMyApplications,
      super(const MyApplicationsLoading()) {
    on<MyApplicationsLoadRequested>(_onLoad);
    on<MyApplicationsFilterChanged>(_onFilterChanged);
  }

  final ListMyApplications _listMyApplications;

  Future<void> _onLoad(
    MyApplicationsLoadRequested event,
    Emitter<MyApplicationsState> emit,
  ) async {
    final prev = state is MyApplicationsLoaded
        ? state as MyApplicationsLoaded
        : null;
    if (prev == null) emit(const MyApplicationsLoading());

    final result = await _listMyApplications(NoParams());
    result.fold(
      (failure) => emit(MyApplicationsFailure(failure.message)),
      (items) => emit(
        _buildLoaded(
          items,
          prev?.filter ?? ApplicationStatusFilter.all,
        ),
      ),
    );
  }

  void _onFilterChanged(
    MyApplicationsFilterChanged event,
    Emitter<MyApplicationsState> emit,
  ) {
    final current = state;
    if (current is! MyApplicationsLoaded) return;
    emit(_buildLoaded(current.allItems, event.filter));
  }

  MyApplicationsLoaded _buildLoaded(
    List<TeacherApplicationItem> items,
    ApplicationStatusFilter filter,
  ) {
    final filtered = switch (filter) {
      ApplicationStatusFilter.all => items,
      ApplicationStatusFilter.pendingReview =>
        items.where((a) => a.isPending).toList(growable: false),
      ApplicationStatusFilter.approved =>
        items.where((a) => a.isApproved).toList(growable: false),
      ApplicationStatusFilter.rejected =>
        items.where((a) => a.isRejected).toList(growable: false),
    };
    return MyApplicationsLoaded(
      allItems: items,
      filteredItems: filtered,
      filter: filter,
    );
  }
}
