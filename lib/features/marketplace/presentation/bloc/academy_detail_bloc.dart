import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/domain/usecases/marketplace_usecases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class AcademyDetailEvent {
  const AcademyDetailEvent();
}

final class AcademyDetailLoadRequested extends AcademyDetailEvent {
  const AcademyDetailLoadRequested(this.slugOrId);

  final String slugOrId;
}

final class AcademyApplicationSubmitted extends AcademyDetailEvent {
  const AcademyApplicationSubmitted({
    required this.organizationId,
    required this.appliedSubjects,
    this.coverLetter,
    this.qualifications,
  });

  final String organizationId;
  final List<String> appliedSubjects;
  final String? coverLetter;
  final String? qualifications;
}

@immutable
sealed class AcademyDetailState {
  const AcademyDetailState();
}

final class AcademyDetailLoading extends AcademyDetailState {
  const AcademyDetailLoading();
}

final class AcademyDetailLoaded extends AcademyDetailState {
  const AcademyDetailLoaded({
    required this.detail,
    this.isSubmittingApplication = false,
    this.applicationSubmitted = false,
    this.applicationError,
  });

  final MarketplaceOrganizationDetail detail;
  final bool isSubmittingApplication;
  final bool applicationSubmitted;
  final String? applicationError;
}

final class AcademyDetailFailure extends AcademyDetailState {
  const AcademyDetailFailure(this.message);

  final String message;
}

class AcademyDetailBloc extends Bloc<AcademyDetailEvent, AcademyDetailState> {
  AcademyDetailBloc({
    required GetMarketplaceOrganizationDetail getDetail,
    required ApplyToOrganization applyToOrganization,
  }) : _getDetail = getDetail,
       _applyToOrganization = applyToOrganization,
       super(const AcademyDetailLoading()) {
    on<AcademyDetailLoadRequested>(_onLoad);
    on<AcademyApplicationSubmitted>(_onApply);
  }

  final GetMarketplaceOrganizationDetail _getDetail;
  final ApplyToOrganization _applyToOrganization;

  Future<void> _onLoad(
    AcademyDetailLoadRequested event,
    Emitter<AcademyDetailState> emit,
  ) async {
    emit(const AcademyDetailLoading());
    final result = await _getDetail(event.slugOrId);
    result.fold(
      (failure) => emit(AcademyDetailFailure(failure.message)),
      (detail) => emit(AcademyDetailLoaded(detail: detail)),
    );
  }

  Future<void> _onApply(
    AcademyApplicationSubmitted event,
    Emitter<AcademyDetailState> emit,
  ) async {
    final current = state;
    if (current is! AcademyDetailLoaded) return;

    emit(
      AcademyDetailLoaded(
        detail: current.detail,
        isSubmittingApplication: true,
      ),
    );

    final result = await _applyToOrganization(
      ApplyToOrganizationParams(
        organizationId: event.organizationId,
        appliedSubjects: event.appliedSubjects,
        coverLetter: event.coverLetter,
        qualifications: event.qualifications,
      ),
    );

    result.fold(
      (failure) => emit(
        AcademyDetailLoaded(
          detail: current.detail,
          applicationError: failure.message,
        ),
      ),
      (_) => emit(
        AcademyDetailLoaded(
          detail: current.detail,
          applicationSubmitted: true,
        ),
      ),
    );
  }
}
