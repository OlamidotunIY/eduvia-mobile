import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/update_profile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileOrganizationSelected extends ProfileEvent {
  const ProfileOrganizationSelected(this.organizationId);

  final String organizationId;
}

final class ProfileNameUpdated extends ProfileEvent {
  const ProfileNameUpdated({
    required this.firstName,
    required this.lastName,
  });

  final String firstName;
  final String lastName;
}

@immutable
sealed class ProfileState {
  const ProfileState();
}

final class ProfileIdle extends ProfileState {
  const ProfileIdle();
}

final class ProfileUpdating extends ProfileState {
  const ProfileUpdating({this.switchingOrgId});

  final String? switchingOrgId;
}

final class ProfileUpdated extends ProfileState {
  const ProfileUpdated({required this.user, required this.message});

  final User user;
  final String message;
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required SelectActiveOrganization selectActiveOrganization,
    required UpdateProfile updateProfile,
  }) : _selectActiveOrganization = selectActiveOrganization,
       _updateProfile = updateProfile,
       super(const ProfileIdle()) {
    on<ProfileOrganizationSelected>(_onSelectOrg);
    on<ProfileNameUpdated>(_onUpdateName);
  }

  final SelectActiveOrganization _selectActiveOrganization;
  final UpdateProfile _updateProfile;

  Future<void> _onSelectOrg(
    ProfileOrganizationSelected event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileUpdating(switchingOrgId: event.organizationId));
    final result = await _selectActiveOrganization(event.organizationId);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (user) => emit(
        ProfileUpdated(
          user: user,
          message: 'Switched to ${user.activeOrganizationName ?? 'workspace'}.',
        ),
      ),
    );
  }

  Future<void> _onUpdateName(
    ProfileNameUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileUpdating());
    final result = await _updateProfile(
      UpdateProfileParams(
        firstName: event.firstName,
        lastName: event.lastName,
      ),
    );
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (user) => emit(
        ProfileUpdated(user: user, message: 'Profile updated.'),
      ),
    );
  }
}
