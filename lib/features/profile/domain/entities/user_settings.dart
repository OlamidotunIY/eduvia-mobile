/// Catalog option item returned by `GET /users/me/settings`.
class SettingsCatalogOption {
  const SettingsCatalogOption({required this.value, required this.label});

  final String value;
  final String label;
}

class NotificationSettings {
  const NotificationSettings({
    this.email = false,
    this.push = false,
    this.sms = false,
    this.lessonReminders = false,
    this.messageAlerts = false,
    this.weeklyDigest = false,
    this.billingNotices = false,
    this.marketingNews = false,
  });

  final bool email;
  final bool push;
  final bool sms;
  final bool lessonReminders;
  final bool messageAlerts;
  final bool weeklyDigest;
  final bool billingNotices;
  final bool marketingNews;

  NotificationSettings copyWith({
    bool? email,
    bool? push,
    bool? sms,
    bool? lessonReminders,
    bool? messageAlerts,
    bool? weeklyDigest,
    bool? billingNotices,
    bool? marketingNews,
  }) {
    return NotificationSettings(
      email: email ?? this.email,
      push: push ?? this.push,
      sms: sms ?? this.sms,
      lessonReminders: lessonReminders ?? this.lessonReminders,
      messageAlerts: messageAlerts ?? this.messageAlerts,
      weeklyDigest: weeklyDigest ?? this.weeklyDigest,
      billingNotices: billingNotices ?? this.billingNotices,
      marketingNews: marketingNews ?? this.marketingNews,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'push': push,
        'sms': sms,
        'lessonReminders': lessonReminders,
        'messageAlerts': messageAlerts,
        'weeklyDigest': weeklyDigest,
        'billingNotices': billingNotices,
        'marketingNews': marketingNews,
      };
}

class AppearanceSettings {
  const AppearanceSettings({
    this.theme = 'system',
    this.compactMode = false,
    this.reducedMotion = false,
    this.highContrast = false,
  });

  final String theme;
  final bool compactMode;
  final bool reducedMotion;
  final bool highContrast;

  AppearanceSettings copyWith({
    String? theme,
    bool? compactMode,
    bool? reducedMotion,
    bool? highContrast,
  }) {
    return AppearanceSettings(
      theme: theme ?? this.theme,
      compactMode: compactMode ?? this.compactMode,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  Map<String, dynamic> toJson() => {
        'theme': theme,
        'compactMode': compactMode,
        'reducedMotion': reducedMotion,
        'highContrast': highContrast,
      };
}

class UserSettingsCatalog {
  const UserSettingsCatalog({
    this.timezones = const [],
    this.languages = const [],
    this.currencies = const [],
  });

  final List<SettingsCatalogOption> timezones;
  final List<SettingsCatalogOption> languages;
  final List<SettingsCatalogOption> currencies;
}

class UserSettings {
  const UserSettings({
    required this.userId,
    required this.timezone,
    required this.twoFactorEnabled,
    this.hasActivePushDevice = false,
    this.activePushDeviceCount = 0,
    this.phoneNumber,
    this.locale = 'en-US',
    this.defaultCurrency = 'NGN',
    this.appearance = const AppearanceSettings(),
    this.notifications = const NotificationSettings(),
    this.catalog = const UserSettingsCatalog(),
  });

  final String userId;
  final String timezone;
  final bool twoFactorEnabled;
  final bool hasActivePushDevice;
  final int activePushDeviceCount;
  final String? phoneNumber;
  final String locale;
  final String defaultCurrency;
  final AppearanceSettings appearance;
  final NotificationSettings notifications;
  final UserSettingsCatalog catalog;

  UserSettings copyWith({
    String? timezone,
    bool? twoFactorEnabled,
    bool? hasActivePushDevice,
    int? activePushDeviceCount,
    String? phoneNumber,
    String? locale,
    String? defaultCurrency,
    AppearanceSettings? appearance,
    NotificationSettings? notifications,
    UserSettingsCatalog? catalog,
  }) {
    return UserSettings(
      userId: userId,
      timezone: timezone ?? this.timezone,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      hasActivePushDevice: hasActivePushDevice ?? this.hasActivePushDevice,
      activePushDeviceCount:
          activePushDeviceCount ?? this.activePushDeviceCount,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      locale: locale ?? this.locale,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      appearance: appearance ?? this.appearance,
      notifications: notifications ?? this.notifications,
      catalog: catalog ?? this.catalog,
    );
  }
}

class AuthSessionItem {
  const AuthSessionItem({
    required this.id,
    this.deviceId,
    this.deviceName,
    required this.ipAddress,
    required this.userAgent,
    required this.createdAt,
    required this.updatedAt,
    required this.expiresAt,
    required this.isCurrent,
  });

  final String id;
  final String? deviceId;
  final String? deviceName;
  final String? ipAddress;
  final String? userAgent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime expiresAt;
  final bool isCurrent;
}
