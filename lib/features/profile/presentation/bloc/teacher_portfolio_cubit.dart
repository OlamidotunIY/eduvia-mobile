import 'package:eduvia_mobile/features/profile/domain/entities/teacher_portfolio.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class TeacherPortfolioState {
  const TeacherPortfolioState();
}

final class TeacherPortfolioInitial extends TeacherPortfolioState {
  const TeacherPortfolioInitial();
}

final class TeacherPortfolioLoading extends TeacherPortfolioState {
  const TeacherPortfolioLoading();
}

final class TeacherPortfolioLoaded extends TeacherPortfolioState {
  const TeacherPortfolioLoaded({
    required this.portfolio,
    this.availableSubjects = const [],
    this.saving = false,
    this.errorMessage,
  });

  final TeacherPortfolio portfolio;
  final List<String> availableSubjects;
  final bool saving;
  final String? errorMessage;

  TeacherPortfolioLoaded copyWith({
    TeacherPortfolio? portfolio,
    List<String>? availableSubjects,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TeacherPortfolioLoaded(
      portfolio: portfolio ?? this.portfolio,
      availableSubjects: availableSubjects ?? this.availableSubjects,
      saving: saving ?? this.saving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final class TeacherPortfolioFailure extends TeacherPortfolioState {
  const TeacherPortfolioFailure(this.message);

  final String message;
}

class TeacherPortfolioCubit extends Cubit<TeacherPortfolioState> {
  TeacherPortfolioCubit(this._repository)
      : super(const TeacherPortfolioInitial());

  final ProfileRepository _repository;

  Future<void> load({bool force = false}) async {
    if (!force &&
        (state is TeacherPortfolioLoaded || state is TeacherPortfolioLoading)) {
      return;
    }
    emit(const TeacherPortfolioLoading());

    final profileFuture = _repository.getMyTeacherProfile();
    final subjectsFuture = _repository.listPlatformSubjects();

    final profileResult = await profileFuture;
    final subjectsResult = await subjectsFuture;

    final subjects = subjectsResult.getOrElse((_) => const []);

    profileResult.fold(
      (failure) => emit(TeacherPortfolioFailure(failure.message)),
      (portfolio) => emit(
        TeacherPortfolioLoaded(
          portfolio: portfolio,
          availableSubjects: subjects,
        ),
      ),
    );
  }

  Future<bool> updatePortfolio(
    Map<String, dynamic> patch, {
    TeacherPortfolio? optimistic,
  }) async {
    final current = state;
    final baseLoaded = current is TeacherPortfolioLoaded ? current : null;

    if (baseLoaded != null) {
      emit(
        baseLoaded.copyWith(
          portfolio: optimistic ?? baseLoaded.portfolio,
          saving: true,
          clearError: true,
        ),
      );
    }

    final result = await _repository.updateMyTeacherProfile(patch);
    var succeeded = false;

    result.fold(
      (failure) {
        if (baseLoaded != null) {
          emit(
            baseLoaded.copyWith(
              saving: false,
              errorMessage: failure.message,
            ),
          );
        } else {
          emit(TeacherPortfolioFailure(failure.message));
        }
      },
      (updated) {
        succeeded = true;
        emit(
          TeacherPortfolioLoaded(
            portfolio: updated,
            availableSubjects: baseLoaded?.availableSubjects ?? const [],
          ),
        );
      },
    );

    return succeeded;
  }
}
