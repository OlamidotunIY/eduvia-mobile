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

class LearningBoardSettings {
  const LearningBoardSettings({
    this.defaultSurface = 'whiteboard',
    this.smoothingLevel = 'medium',
    this.autoSaveInterval = '30',
    this.penWidth = 2,
    this.showGrid = true,
    this.smartInk = true,
    this.hardwareAcceleration = true,
  });

  final String defaultSurface;
  final String smoothingLevel;
  final String autoSaveInterval;
  final num penWidth;
  final bool showGrid;
  final bool smartInk;
  final bool hardwareAcceleration;

  LearningBoardSettings copyWith({
    String? defaultSurface,
    String? smoothingLevel,
    String? autoSaveInterval,
    num? penWidth,
    bool? showGrid,
    bool? smartInk,
    bool? hardwareAcceleration,
  }) {
    return LearningBoardSettings(
      defaultSurface: defaultSurface ?? this.defaultSurface,
      smoothingLevel: smoothingLevel ?? this.smoothingLevel,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
      penWidth: penWidth ?? this.penWidth,
      showGrid: showGrid ?? this.showGrid,
      smartInk: smartInk ?? this.smartInk,
      hardwareAcceleration: hardwareAcceleration ?? this.hardwareAcceleration,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultSurface': defaultSurface,
        'smoothingLevel': smoothingLevel,
        'autoSaveInterval': autoSaveInterval,
        'penWidth': penWidth,
        'showGrid': showGrid,
        'smartInk': smartInk,
        'hardwareAcceleration': hardwareAcceleration,
      };
}

class AudioVideoSettings {
  const AudioVideoSettings({
    this.autoJoinAudio = false,
    this.autoJoinVideo = false,
    this.noiseSuppression = true,
    this.echoCancellation = true,
    this.autoGain = true,
  });

  final bool autoJoinAudio;
  final bool autoJoinVideo;
  final bool noiseSuppression;
  final bool echoCancellation;
  final bool autoGain;

  AudioVideoSettings copyWith({
    bool? autoJoinAudio,
    bool? autoJoinVideo,
    bool? noiseSuppression,
    bool? echoCancellation,
    bool? autoGain,
  }) {
    return AudioVideoSettings(
      autoJoinAudio: autoJoinAudio ?? this.autoJoinAudio,
      autoJoinVideo: autoJoinVideo ?? this.autoJoinVideo,
      noiseSuppression: noiseSuppression ?? this.noiseSuppression,
      echoCancellation: echoCancellation ?? this.echoCancellation,
      autoGain: autoGain ?? this.autoGain,
    );
  }

  Map<String, dynamic> toJson() => {
        'autoJoinAudio': autoJoinAudio,
        'autoJoinVideo': autoJoinVideo,
        'noiseSuppression': noiseSuppression,
        'echoCancellation': echoCancellation,
        'autoGain': autoGain,
      };
}

class TeacherBookingPolicySettings {
  const TeacherBookingPolicySettings({
    this.maxLessonsPerDay = 6,
    this.maxAdvanceBookingDays = 30,
    this.personalBufferMins = 0,
    this.requireManualConfirmation = false,
    this.bookingInstructions = '',
  });

  final int maxLessonsPerDay;
  final int maxAdvanceBookingDays;
  final int personalBufferMins;
  final bool requireManualConfirmation;
  final String bookingInstructions;

  TeacherBookingPolicySettings copyWith({
    int? maxLessonsPerDay,
    int? maxAdvanceBookingDays,
    int? personalBufferMins,
    bool? requireManualConfirmation,
    String? bookingInstructions,
  }) {
    return TeacherBookingPolicySettings(
      maxLessonsPerDay: maxLessonsPerDay ?? this.maxLessonsPerDay,
      maxAdvanceBookingDays:
          maxAdvanceBookingDays ?? this.maxAdvanceBookingDays,
      personalBufferMins: personalBufferMins ?? this.personalBufferMins,
      requireManualConfirmation:
          requireManualConfirmation ?? this.requireManualConfirmation,
      bookingInstructions: bookingInstructions ?? this.bookingInstructions,
    );
  }

  Map<String, dynamic> toJson() => {
        'maxLessonsPerDay': maxLessonsPerDay,
        'maxAdvanceBookingDays': maxAdvanceBookingDays,
        'personalBufferMins': personalBufferMins,
        'requireManualConfirmation': requireManualConfirmation,
        'bookingInstructions': bookingInstructions,
      };
}

class TeachingSettings {
  const TeachingSettings({
    this.defaultDurationMins = 60,
    this.bufferMins = 10,
    this.autoRecord = false,
    this.aiNoteDrafting = true,
    this.instantBooking = false,
    this.payoutSchedule = 'weekly',
    this.bankAccount,
    this.availabilityDays = const [],
    this.startHour = '09:00',
    this.endHour = '17:00',
    this.bookingPolicy = const TeacherBookingPolicySettings(),
  });

  final int defaultDurationMins;
  final int bufferMins;
  final bool autoRecord;
  final bool aiNoteDrafting;
  final bool instantBooking;
  final String payoutSchedule;
  final String? bankAccount;
  final List<String> availabilityDays;
  final String startHour;
  final String endHour;
  final TeacherBookingPolicySettings bookingPolicy;

  TeachingSettings copyWith({
    int? defaultDurationMins,
    int? bufferMins,
    bool? autoRecord,
    bool? aiNoteDrafting,
    bool? instantBooking,
    String? payoutSchedule,
    String? bankAccount,
    bool clearBankAccount = false,
    List<String>? availabilityDays,
    String? startHour,
    String? endHour,
    TeacherBookingPolicySettings? bookingPolicy,
  }) {
    return TeachingSettings(
      defaultDurationMins: defaultDurationMins ?? this.defaultDurationMins,
      bufferMins: bufferMins ?? this.bufferMins,
      autoRecord: autoRecord ?? this.autoRecord,
      aiNoteDrafting: aiNoteDrafting ?? this.aiNoteDrafting,
      instantBooking: instantBooking ?? this.instantBooking,
      payoutSchedule: payoutSchedule ?? this.payoutSchedule,
      bankAccount:
          clearBankAccount ? null : (bankAccount ?? this.bankAccount),
      availabilityDays: availabilityDays ?? this.availabilityDays,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      bookingPolicy: bookingPolicy ?? this.bookingPolicy,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultDurationMins': defaultDurationMins,
        'bufferMins': bufferMins,
        'autoRecord': autoRecord,
        'aiNoteDrafting': aiNoteDrafting,
        'instantBooking': instantBooking,
        'payoutSchedule': payoutSchedule,
        if (bankAccount != null && bankAccount!.trim().isNotEmpty)
          'bankAccount': bankAccount!.trim(),
        if (availabilityDays.isNotEmpty) 'availabilityDays': availabilityDays,
        'startHour': startHour,
        'endHour': endHour,
        'bookingPolicy': bookingPolicy.toJson(),
      };
}

class UserSettingsCatalog {
  const UserSettingsCatalog({
    this.timezones = const [],
    this.languages = const [],
    this.currencies = const [],
    this.autoSaveIntervals = const [],
    this.smoothingLevels = const [],
    this.lessonDurations = const [],
    this.bufferTimes = const [],
    this.payoutSchedules = const [],
  });

  final List<SettingsCatalogOption> timezones;
  final List<SettingsCatalogOption> languages;
  final List<SettingsCatalogOption> currencies;
  final List<SettingsCatalogOption> autoSaveIntervals;
  final List<SettingsCatalogOption> smoothingLevels;
  final List<SettingsCatalogOption> lessonDurations;
  final List<SettingsCatalogOption> bufferTimes;
  final List<SettingsCatalogOption> payoutSchedules;
}

class UserSettings {
  const UserSettings({
    required this.userId,
    required this.timezone,
    required this.twoFactorEnabled,
    this.hasActivePushDevice = false,
    this.currentDeviceRegistered = false,
    this.activePushDeviceCount = 0,
    this.phoneNumber,
    this.locale = 'en-US',
    this.defaultCurrency = 'NGN',
    this.appearance = const AppearanceSettings(),
    this.notifications = const NotificationSettings(),
    this.learningBoard = const LearningBoardSettings(),
    this.audioVideo = const AudioVideoSettings(),
    this.teaching = const TeachingSettings(),
    this.catalog = const UserSettingsCatalog(),
  });

  final String userId;
  final String timezone;
  final bool twoFactorEnabled;
  final bool hasActivePushDevice;
  final bool currentDeviceRegistered;
  final int activePushDeviceCount;
  final String? phoneNumber;
  final String locale;
  final String defaultCurrency;
  final AppearanceSettings appearance;
  final NotificationSettings notifications;
  final LearningBoardSettings learningBoard;
  final AudioVideoSettings audioVideo;
  final TeachingSettings teaching;
  final UserSettingsCatalog catalog;

  UserSettings copyWith({
    String? timezone,
    bool? twoFactorEnabled,
    bool? hasActivePushDevice,
    bool? currentDeviceRegistered,
    int? activePushDeviceCount,
    String? phoneNumber,
    String? locale,
    String? defaultCurrency,
    AppearanceSettings? appearance,
    NotificationSettings? notifications,
    LearningBoardSettings? learningBoard,
    AudioVideoSettings? audioVideo,
    TeachingSettings? teaching,
    UserSettingsCatalog? catalog,
  }) {
    return UserSettings(
      userId: userId,
      timezone: timezone ?? this.timezone,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      hasActivePushDevice: hasActivePushDevice ?? this.hasActivePushDevice,
      currentDeviceRegistered:
          currentDeviceRegistered ?? this.currentDeviceRegistered,
      activePushDeviceCount:
          activePushDeviceCount ?? this.activePushDeviceCount,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      locale: locale ?? this.locale,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      appearance: appearance ?? this.appearance,
      notifications: notifications ?? this.notifications,
      learningBoard: learningBoard ?? this.learningBoard,
      audioVideo: audioVideo ?? this.audioVideo,
      teaching: teaching ?? this.teaching,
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
