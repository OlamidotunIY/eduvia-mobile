import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';

class UserSettingsModel extends UserSettings {
  const UserSettingsModel({
    required super.userId,
    required super.timezone,
    required super.twoFactorEnabled,
    super.hasActivePushDevice,
    super.currentDeviceRegistered,
    super.activePushDeviceCount,
    super.phoneNumber,
    super.locale,
    super.defaultCurrency,
    super.appearance,
    super.notifications,
    super.learningBoard,
    super.audioVideo,
    super.teaching,
    super.catalog,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    final appearanceJson =
        (json['appearance'] as Map?)?.cast<String, dynamic>() ?? const {};
    final notificationsJson =
        (json['notifications'] as Map?)?.cast<String, dynamic>() ?? const {};
    final learningBoardJson =
        (json['learningBoard'] as Map?)?.cast<String, dynamic>() ?? const {};
    final audioVideoJson =
        (json['audioVideo'] as Map?)?.cast<String, dynamic>() ?? const {};
    final teachingJson =
        (json['teaching'] as Map?)?.cast<String, dynamic>() ?? const {};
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

    int parseInt(dynamic raw, int fallback) {
      if (raw is num) return raw.toInt();
      return int.tryParse(raw?.toString() ?? '') ?? fallback;
    }

    final activePushDeviceCount =
        (json['activePushDeviceCount'] as num?)?.toInt() ?? 0;

    final availabilityDays = teachingJson['availabilityDays'] is List
        ? (teachingJson['availabilityDays'] as List)
            .map((e) => e?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList(growable: false)
        : const <String>[];

    return UserSettingsModel(
      userId: json['userId']?.toString() ?? '',
      timezone: json['timezone']?.toString() ?? 'UTC',
      twoFactorEnabled: json['twoFactorEnabled'] == true,
      hasActivePushDevice: json['hasActivePushDevice'] == true,
      currentDeviceRegistered:
          json['currentDeviceRegistered'] == true,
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
      learningBoard: LearningBoardSettings(
        defaultSurface:
            learningBoardJson['defaultSurface']?.toString() ?? 'whiteboard',
        smoothingLevel:
            learningBoardJson['smoothingLevel']?.toString() ?? 'medium',
        autoSaveInterval:
            learningBoardJson['autoSaveInterval']?.toString() ?? '30',
        penWidth: (learningBoardJson['penWidth'] as num?) ?? 2,
        showGrid: (learningBoardJson['showGrid'] ?? true) == true,
        smartInk: (learningBoardJson['smartInk'] ?? true) == true,
        hardwareAcceleration:
            (learningBoardJson['hardwareAcceleration'] ?? true) == true,
      ),
      audioVideo: AudioVideoSettings(
        autoJoinAudio: audioVideoJson['autoJoinAudio'] == true,
        autoJoinVideo: audioVideoJson['autoJoinVideo'] == true,
        noiseSuppression: (audioVideoJson['noiseSuppression'] ?? true) == true,
        echoCancellation: (audioVideoJson['echoCancellation'] ?? true) == true,
        autoGain: (audioVideoJson['autoGain'] ?? true) == true,
      ),
      teaching: TeachingSettings(
        defaultDurationMins: parseInt(teachingJson['defaultDurationMins'], 60),
        bufferMins: parseInt(teachingJson['bufferMins'], 10),
        autoRecord: teachingJson['autoRecord'] == true,
        aiNoteDrafting: (teachingJson['aiNoteDrafting'] ?? true) == true,
        instantBooking: teachingJson['instantBooking'] == true,
        payoutSchedule:
            teachingJson['payoutSchedule']?.toString() ?? 'weekly',
        bankAccount: teachingJson['bankAccount']?.toString(),
        availabilityDays: availabilityDays,
        startHour: teachingJson['startHour']?.toString() ?? '09:00',
        endHour: teachingJson['endHour']?.toString() ?? '17:00',
        bookingPolicy: () {
          final bp = (teachingJson['bookingPolicy'] as Map?)
                  ?.cast<String, dynamic>() ??
              const {};
          return TeacherBookingPolicySettings(
            maxLessonsPerDay: parseInt(bp['maxLessonsPerDay'], 6),
            maxAdvanceBookingDays: parseInt(bp['maxAdvanceBookingDays'], 30),
            personalBufferMins: parseInt(bp['personalBufferMins'], 0),
            requireManualConfirmation: bp['requireManualConfirmation'] == true,
            bookingInstructions: bp['bookingInstructions']?.toString() ?? '',
          );
        }(),
      ),
      catalog: UserSettingsCatalog(
        timezones: parseOptions(catalogJson['timezones']),
        languages: parseOptions(catalogJson['languages']),
        currencies: parseOptions(catalogJson['currencies']),
        autoSaveIntervals: parseOptions(catalogJson['autoSaveIntervals']),
        smoothingLevels: parseOptions(catalogJson['smoothingLevels']),
        lessonDurations: parseOptions(catalogJson['lessonDurations']),
        bufferTimes: parseOptions(catalogJson['bufferTimes']),
        payoutSchedules: parseOptions(catalogJson['payoutSchedules']),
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
