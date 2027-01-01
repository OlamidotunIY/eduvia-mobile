import 'package:eduvia_mobile/core/common/cubits/app_theme/app_theme_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/data/country_region_timezones.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class UserSettingsState {
  const UserSettingsState();
}

final class UserSettingsInitial extends UserSettingsState {
  const UserSettingsInitial();
}

final class UserSettingsLoading extends UserSettingsState {
  const UserSettingsLoading();
}

final class UserSettingsLoaded extends UserSettingsState {
  const UserSettingsLoaded({
    required this.settings,
    this.countryCode,
    this.stateName,
    this.saving = false,
    this.errorMessage,
  });

  final UserSettings settings;
  final String? countryCode;
  final String? stateName;
  final bool saving;
  final String? errorMessage;

  UserSettingsLoaded copyWith({
    UserSettings? settings,
    String? countryCode,
    String? stateName,
    bool clearStateName = false,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UserSettingsLoaded(
      settings: settings ?? this.settings,
      countryCode: countryCode ?? this.countryCode,
      stateName: clearStateName ? null : (stateName ?? this.stateName),
      saving: saving ?? this.saving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final class UserSettingsFailure extends UserSettingsState {
  const UserSettingsFailure(this.message);

  final String message;
}

class UserSettingsCubit extends Cubit<UserSettingsState> {
  UserSettingsCubit({
    required this.repository,
    required this.storage,
    required this.themeCubit,
    required this.userCubit,
    this.pushService,
  }) : super(const UserSettingsInitial());

  final ProfileRepository repository;
  final SecureStorageService storage;
  final AppThemeCubit themeCubit;
  final AppUserCubit userCubit;
  final PushNotificationService? pushService;

  Future<void> load({bool force = false}) async {
    if (!force && (state is UserSettingsLoaded || state is UserSettingsLoading)) {
      return;
    }
    emit(const UserSettingsLoading());
    final currentPushToken = await pushService?.readCurrentDeviceToken();
    final result = await repository.getSettings(pushToken: currentPushToken);
    final savedCountry = await storage.readRegionCountry();
    final savedState = await storage.readRegionState();

    await result.fold(
      (failure) async => emit(UserSettingsFailure(failure.message)),
      (settings) async {
        final inferredCountry =
            savedCountry ?? inferCountryForTimezone(settings.timezone);
        final inferredState = savedState ??
            (inferredCountry != null
                ? inferStateForTimezone(inferredCountry, settings.timezone)
                : null);

        await themeCubit.syncFromAppearance(settings.appearance);
        var resolvedSettings = settings;

        final push = pushService;
        if (push != null && settings.userId.isNotEmpty) {
          // Prompt on first launch when not yet decided, and register this
          // device whenever push delivery is enabled by default or explicitly
          // granted on this device.
          final outcome = await push.ensureRegisteredForUser(
            userId: settings.userId,
            promptOnFirstLaunch: true,
            forceSync: !settings.currentDeviceRegistered,
            registerIfAlreadyAuthorized:
                settings.notifications.push && !settings.currentDeviceRegistered,
          );
          if (outcome.promptedAndGranted && !settings.notifications.push) {
            final nextNotif = settings.notifications.copyWith(push: true);
            final liveToken = await push.readCurrentDeviceToken();
            final patchRes = await repository.updateSettings(
              {'notifications': nextNotif.toJson()},
              pushToken: liveToken,
            );
            patchRes.fold((_) {}, (updated) {
              resolvedSettings = updated.copyWith(
                currentDeviceRegistered: true,
                hasActivePushDevice: true,
              );
            });
          } else if (outcome.registered && !settings.currentDeviceRegistered) {
            resolvedSettings = settings.copyWith(
              currentDeviceRegistered: true,
              hasActivePushDevice: true,
            );
          } else if (!outcome.registered && currentPushToken == null) {
            resolvedSettings = settings.copyWith(
              currentDeviceRegistered: false,
            );
          }
        }

        emit(
          UserSettingsLoaded(
            settings: resolvedSettings,
            countryCode: inferredCountry,
            stateName: inferredState,
          ),
        );
      },
    );
  }

  Future<bool> patchSettings(
    Map<String, dynamic> patch, {
    UserSettings? optimistic,
  }) async {
    final current = state;
    final baseLoaded = current is UserSettingsLoaded ? current : null;
    if (baseLoaded != null) {
      emit(
        baseLoaded.copyWith(
          settings: optimistic ?? baseLoaded.settings,
          saving: true,
          clearError: true,
        ),
      );
    }

    final currentPushToken = await pushService?.readCurrentDeviceToken();
    final result = await repository.updateSettings(
      patch,
      pushToken: currentPushToken,
    );
    var succeeded = false;

    await result.fold(
      (failure) async {
        if (baseLoaded != null) {
          emit(
            baseLoaded.copyWith(
              saving: false,
              errorMessage: failure.message,
            ),
          );
        } else {
          emit(UserSettingsFailure(failure.message));
        }
      },
      (updated) async {
        succeeded = true;
        await themeCubit.syncFromAppearance(updated.appearance);
        if (patch.containsKey('timezone')) {
          final userRes = await repository.getCurrentUser();
          userRes.fold((_) {}, userCubit.setUser);
        }
        final latest = state;
        final country = latest is UserSettingsLoaded ? latest.countryCode : null;
        final regionState = latest is UserSettingsLoaded ? latest.stateName : null;
        emit(
          UserSettingsLoaded(
            settings: updated,
            countryCode: country ?? inferCountryForTimezone(updated.timezone),
            stateName: regionState,
          ),
        );
      },
    );

    return succeeded;
  }

  Future<bool> saveLocationAndRegional({
    required String countryCode,
    String? stateName,
    required String timezone,
    String? locale,
    String? defaultCurrency,
  }) async {
    await storage.writeRegionLocation(
      countryCode: countryCode,
      stateName: stateName,
    );

    final current = state;
    if (current is UserSettingsLoaded) {
      emit(
        current.copyWith(
          countryCode: countryCode,
          stateName: stateName,
          clearStateName: stateName == null || stateName.isEmpty,
        ),
      );
    }

    final patch = <String, dynamic>{
      'timezone': timezone,
      'locale': ?locale,
      if (defaultCurrency != null)
        'paymentMethods': {'defaultCurrency': defaultCurrency},
    };
    return patchSettings(patch);
  }

  void reset() {
    emit(const UserSettingsInitial());
  }
}
