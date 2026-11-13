import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/features/lessons/domain/usecases/list_organization_lessons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required this._listOrganizationLessons})
    : super(const HomeInitial()) {
    on<HomeLoadRequested>(_onLoadRequested);
  }

  final ListOrganizationLessons _listOrganizationLessons;

  Future<void> _onLoadRequested(
    HomeLoadRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    final res = await _listOrganizationLessons(
      ListOrganizationLessonsParams(organizationId: event.organizationId),
    );

    res.fold(
      (failure) => emit(HomeFailure(failure.message)),
      (lessons) {
        final sorted = [...lessons]
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        emit(HomeLoaded(lessons: sorted));
      },
    );
  }
}
