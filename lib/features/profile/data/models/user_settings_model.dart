import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';

class UserSettingsModel extends UserSettings {
  const UserSettingsModel({
    required super.userId,
    required super.timezone,
    required super.twoFactorEnabled,
    super.hasActivePushDevice,
    super.activePushDeviceCount,
    super.phoneNumber,
    super.locale,
    super.defaultCurrency,
    super.appearance,
    super.notifications,
    super.catalog,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    final appearanceJson =
        (json['appearance'] as Map?)?.cast<String, dynamic>() ?? const {};
    final notificationsJson =
        (json['notifications'] as Map?)?.cast<String, dynamic>() ?? const {};
    final paymentMethodsJson =
        (json['paymentMethods'] as Map?)?.cast<String, dynamic>() ?? const {};
    final catalogJson =
        (json['catalog'] as Map?)?.cast<String, dynamic>() ?? const {};

    List<SettingsCatalogOption> parseOptions(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((item) => SettingsCatalogOption(
                value: item['value']?.toString() ?? '',
                label: item['label']?.toString() ?? '',
              ))
          .where((o) => o.value.isNotEmpty)
          .toList(growable: false);
    }

    final activePushDeviceCount =
        (json['activePushDeviceCount'] as num?)?.toInt() ?? 0;

    return UserSettingsModel(
      userId: json['userId']?.toString() ?? '',
      timezone: json['timezone']?.toString() ?? 'UTC',
      twoFactorEnabled: json['twoFactorEnabled'] == true,
      hasActivePushDevice: json['hasActivePushDevice'] == true,
      activePushDeviceCount: activePushDeviceCount,
      phoneNumber: json['phoneNumber']?.toString(),
      locale: json['locale']?.toString() ?? 'en-US',
      defaultCurrency:
          paymentMethodsJson['defaultCurrency']?.toString() ?? 'NGN',
      appearance: AppearanceSettings(
        theme: appearanceJson['theme']?.toString() ?? 'system',
        compactMode: appearanceJson['compactMode'] == true,
        reducedMotion: appearanceJson['reducedMotion'] == true,
        highContrast: appearanceJson['highContrast'] == true,
      ),
      notifications: NotificationSettings(
        email: notificationsJson['email'] == true,
        push: notificationsJson['push'] == true,
        sms: notificationsJson['sms'] == true,
        lessonReminders: notificationsJson['lessonReminders'] == true,
        messageAlerts: notificationsJson['messageAlerts'] == true,
        weeklyDigest: notificationsJson['weeklyDigest'] == true,
        billingNotices: notificationsJson['billingNotices'] == true,
        marketingNews: notificationsJson['marketingNews'] == true,
      ),
      catalog: UserSettingsCatalog(
        timezones: parseOptions(catalogJson['timezones']),
        languages: parseOptions(catalogJson['languages']),
        currencies: parseOptions(catalogJson['currencies']),
      ),
    );
  }
}

class AuthSessionModel extends AuthSessionItem {
  const AuthSessionModel({
    required super.id,
    super.deviceId,
    super.deviceName,
    required super.ipAddress,
    required super.userAgent,
    required super.createdAt,
    required super.updatedAt,
    required super.expiresAt,
    required super.isCurrent,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic raw) =>
        DateTime.tryParse(raw?.toString() ?? '') ?? DateTime.now();

    return AuthSessionModel(
      id: json['id']?.toString() ?? '',
      deviceId: json['deviceId']?.toString(),
      deviceName: json['deviceName']?.toString(),
      ipAddress: json['ipAddress']?.toString(),
      userAgent: json['userAgent']?.toString(),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      expiresAt: parseDate(json['expiresAt']),
      isCurrent: json['isCurrent'] == true,
    );
  }
}
