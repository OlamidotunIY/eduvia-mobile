import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/onboarding_completion_result.dart';
import 'package:eduvia_mobile/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:eduvia_mobile/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:eduvia_mobile/features/onboarding/domain/usecases/create_organization.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    required OnboardingRepository onboardingRepository,
    required CompleteOnboarding completeOnboarding,
    required CreateOrganization createOrganization,
    required ProfileRepository profileRepository,
    Duration workspacePollInterval = const Duration(milliseconds: 1200),
  }) : _onboardingRepository = onboardingRepository,
       _completeOnboarding = completeOnboarding,
       _createOrganization = createOrganization,
       _profileRepository = profileRepository,
       _workspacePollInterval = workspacePollInterval,
       super(const OnboardingInitial()) {
    on<OnboardingContextLoaded>(_onContextLoaded);
    on<OnboardingRoleSelected>(_onRoleSelected);
    on<OnboardingOrganizationSubmitted>(_onOrganizationSubmitted);
  }

  final OnboardingRepository _onboardingRepository;
  final CompleteOnboarding _completeOnboarding;
  final CreateOrganization _createOrganization;
  final ProfileRepository _profileRepository;
  final Duration _workspacePollInterval;

  String? _preferredRole;
  String? _signupCountry;

  Future<void> _onContextLoaded(
    OnboardingContextLoaded event,
    Emitter<OnboardingState> emit,
  ) async {
    _preferredRole = await _onboardingRepository.consumePreferredRole();
    _signupCountry = await _onboardingRepository.readSignupCountry();
    emit(
      OnboardingInitial(
        preferredRole: _preferredRole,
        signupCountry: _signupCountry,
      ),
    );
  }

  Future<void> _onRoleSelected(
    OnboardingRoleSelected event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(OnboardingRoleSubmitting(userType: event.userType, stepIndex: 1));
    final stepResult = await _onboardingRepository.completeOnboarding(
      userType: event.userType,
      firstName: event.firstName,
      lastName: event.lastName,
      timezone: event.timezone,
    );

    await stepResult.fold(
      (failure) async => emit(
        OnboardingFailure(
          message: failure.message,
          preferredRole: _preferredRole,
          signupCountry: _signupCountry,
        ),
      ),
      (completion) async {
        emit(OnboardingRoleSubmitting(userType: event.userType, stepIndex: 2));
        final refreshed = await _completeOnboardingRefreshAndLoad(
          event: event,
          completion: completion,
          emit: emit,
        );
        if (!refreshed) return;
      },
    );
  }

  Future<bool> _completeOnboardingRefreshAndLoad({
    required OnboardingRoleSelected event,
    required OnboardingCompletionResult completion,
    required Emitter<OnboardingState> emit,
  }) async {
    // Re-use domain CompleteOnboarding's downstream refresh/profile flow or
    // drive steps 2 and 3 sequentially so UI stays synchronized with web.
    await _completeOnboarding.refreshSession();
    emit(OnboardingRoleSubmitting(userType: event.userType, stepIndex: 3));
    final profileResult = await _profileRepository.getCurrentUser();
    return profileResult.fold(
      (failure) {
        emit(
          OnboardingFailure(
            message: failure.message,
            preferredRole: _preferredRole,
            signupCountry: _signupCountry,
          ),
        );
        return false;
      },
      (user) {
        emit(
          OnboardingRoleCompleted(
            user: user,
            nextStep: completion.nextStep,
          ),
        );
        return true;
      },
    );
  }

  Future<void> _onOrganizationSubmitted(
    OnboardingOrganizationSubmitted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(const OnboardingOrganizationSubmitting());
    final created = await _createOrganization(event.input);
    await created.fold(
      (failure) async => emit(
        OnboardingFailure(
          message: failure.message,
          preferredRole: _preferredRole,
          signupCountry: _signupCountry,
        ),
      ),
      (_) async {
        emit(const OnboardingOrganizationProvisioning());
        User? latestUser;
        for (var attempt = 0; attempt < 15; attempt++) {
          if (isClosed) return;
          final profile = await _profileRepository.getCurrentUser();
          profile.fold((_) {}, (user) => latestUser = user);
          final orgId = latestUser?.activeOrganizationId;
          if (orgId != null && orgId.isNotEmpty) {
            emit(OnboardingOrganizationCreated(latestUser!));
            return;
          }
          if (attempt < 14) {
            await Future<void>.delayed(_workspacePollInterval);
          }
        }
        if (latestUser != null) {
          emit(OnboardingOrganizationCreated(latestUser!));
        } else {
          emit(
            OnboardingFailure(
              message:
                  'Organization created, but workspace setup timed out. Sign in again to refresh.',
              preferredRole: _preferredRole,
              signupCountry: _signupCountry,
            ),
          );
        }
      },
    );
  }
}
