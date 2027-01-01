import 'dart:async';
import 'dart:io' show Platform;

import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> eduviaFirebaseBackgroundMessageHandler(
  RemoteMessage message,
) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } on Object {
    // Non-fatal if Firebase isn't configured on this platform/build.
  }
}

/// Coordinates per-device Firebase Cloud Messaging permission & token
/// registration so each signed-in device maintains its own active push token
/// on the backend without overwriting other devices or falsely reporting
/// push alerts as active before permission is granted and a token is synced.
class PushNotificationService {
  PushNotificationService({
    required this._client,
    required this._storage,
  });

  final ApiClient _client;
  final SecureStorageService _storage;

  bool _firebaseInitialized = false;
  bool _firebaseUnavailable = false;
  static bool _backgroundHandlerRegistered = false;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;
  StreamSubscription<RemoteMessage>? _messageOpenedSub;
  String? _activeUserId;

  /// Optional callback fired when a foreground push notification arrives or a
  /// user taps a push notification to open the app.
  void Function(RemoteMessage message, {required bool openedFromTap})?
      onPushMessage;

  Future<bool> _ensureInitialized() async {
    if (_firebaseInitialized) return true;
    if (_firebaseUnavailable || kIsWeb) return false;
    if (!Platform.isAndroid && !Platform.isIOS) return false;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      if (!_backgroundHandlerRegistered) {
        FirebaseMessaging.onBackgroundMessage(
          eduviaFirebaseBackgroundMessageHandler,
        );
        _backgroundHandlerRegistered = true;
      }
      _firebaseInitialized = true;
      return true;
    } on Object {
      _firebaseUnavailable = true;
      return false;
    }
  }

  /// Registers FCM background & foreground listeners early during app startup
  /// without triggering an OS permission dialog before sign-in.
  Future<void> initializeListeners() async {
    if (!await _ensureInitialized()) return;
    _listenForMessages();
  }

  /// Returns `true` only when Firebase is initialized and the OS has granted
  /// notification permission (authorized or provisional) on THIS device.
  Future<bool> isPermissionGranted() async {
    if (!await _ensureInitialized()) return false;
    try {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } on Object {
      return false;
    }
  }

  /// Reads the live FCM token for THIS device ONLY if Firebase is available
  /// and OS notification permission is actually granted. Never falls back to
  /// a stale cached token when permission is denied or Firebase is unavailable.
  Future<String?> readCurrentDeviceToken() async {
    if (!await _ensureInitialized()) return null;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.getNotificationSettings();
      final authorized =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!authorized) return null;

      final token = await messaging.getToken();
      if (token != null && token.trim().isNotEmpty) {
        return token.trim();
      }
    } on Object {
      return null;
    }
    return null;
  }

  /// Registers the current physical device's FCM token with `/devices/tokens`
  /// if permission is granted (or requested on first setup / explicit toggle).
  ///
  /// Returns:
  /// - `registered`: true ONLY when permission is granted, a valid FCM token
  ///   was obtained, and the token was synced with `/devices/tokens`.
  /// - `promptedAndGranted`: true only if the interactive OS prompt ran now
  ///   and the user granted permission.
  /// - `firebaseUnavailable`: true when Firebase Messaging isn't configured
  ///   for this platform/build (e.g. missing `GoogleService-Info.plist` on iOS).
  Future<({bool registered, bool promptedAndGranted, bool firebaseUnavailable})>
      ensureRegisteredForUser({
    required String userId,
    bool promptOnFirstLaunch = true,
    bool forcePrompt = false,
    bool forceSync = false,
    bool registerIfAlreadyAuthorized = true,
  }) async {
    _activeUserId = userId;
    if (!await _ensureInitialized()) {
      return (
        registered: false,
        promptedAndGranted: false,
        firebaseUnavailable: true,
      );
    }

    try {
      final messaging = FirebaseMessaging.instance;
      var settings = await messaging.getNotificationSettings();

      final alreadyPrompted = await _storage.readPushPrompted();
      final notAuthorizedYet =
          settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional;
      final shouldRequest =
          forcePrompt ||
          (promptOnFirstLaunch && !alreadyPrompted && notAuthorizedYet);

      var promptedNow = false;
      if (shouldRequest && notAuthorizedYet) {
        promptedNow = true;
        settings = await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        // Persist prompted flag only after an actual OS prompt decision.
        if (settings.authorizationStatus != AuthorizationStatus.notDetermined) {
          await _storage.markPushPrompted();
        }
      }

      final authorized =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!authorized) {
        await _storage.clearPushRegistration();
        return (
          registered: false,
          promptedAndGranted: false,
          firebaseUnavailable: false,
        );
      }

      if (!promptedNow && !forcePrompt && !registerIfAlreadyAuthorized) {
        return (
          registered: false,
          promptedAndGranted: false,
          firebaseUnavailable: false,
        );
      }

      final token = await messaging.getToken();
      if (token == null || token.trim().isEmpty) {
        return (
          registered: false,
          promptedAndGranted: false,
          firebaseUnavailable: false,
        );
      }

      await _syncTokenIfNeeded(
        userId: userId,
        token: token.trim(),
        forceSync: forceSync || promptedNow || forcePrompt,
      );
      _listenForTokenRefresh();
      _listenForMessages();
      return (
        registered: true,
        promptedAndGranted: promptedNow,
        firebaseUnavailable: false,
      );
    } on Object {
      return (
        registered: false,
        promptedAndGranted: false,
        firebaseUnavailable: false,
      );
    }
  }

  Future<void> _syncTokenIfNeeded({
    required String userId,
    required String token,
    bool forceSync = false,
  }) async {
    final storedToken = await _storage.readPushToken();
    final storedUserId = await _storage.readPushUserId();
    if (!forceSync && storedToken == token && storedUserId == userId) {
      return;
    }

    final platform = Platform.isIOS ? 'ios' : 'android';
    await _client.dio.post<void>(
      '/devices/tokens',
      data: {
        'token': token,
        'platform': platform,
      },
    );
    await _storage.writePushRegistration(token: token, userId: userId);
  }

  void _listenForTokenRefresh() {
    if (_tokenRefreshSub != null || !_firebaseInitialized) return;
    _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen(
      (nextToken) async {
        final userId = _activeUserId;
        if (userId == null || nextToken.trim().isEmpty) return;
        try {
          await _syncTokenIfNeeded(userId: userId, token: nextToken.trim());
        } on Object {
          // Best-effort refresh sync; next launch will retry.
        }
      },
    );
  }

  void _listenForMessages() {
    if (!_firebaseInitialized) return;
    _foregroundMessageSub ??= FirebaseMessaging.onMessage.listen((message) {
      onPushMessage?.call(message, openedFromTap: false);
    });
    _messageOpenedSub ??=
        FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onPushMessage?.call(message, openedFromTap: true);
    });
  }

  /// Deactivates ONLY the current physical device's token when signing out so
  /// any other devices signed into the same account continue receiving alerts.
  Future<void> unregisterCurrentDeviceToken() async {
    _activeUserId = null;
    final token = await _storage.readPushToken();
    if (token == null || token.isEmpty) return;

    try {
      await _client.dio.delete<void>('/devices/tokens/$token');
    } on Object {
      // Non-fatal: continue logout even if offline.
    } finally {
      await _storage.clearPushRegistration();
    }
  }

  Future<bool> hasRegisteredCurrentDevice(String userId) async {
    final liveToken = await readCurrentDeviceToken();
    if (liveToken == null || liveToken.isEmpty) return false;
    final storedToken = await _storage.readPushToken();
    final storedUserId = await _storage.readPushUserId();
    return storedToken == liveToken && storedUserId == userId;
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    await _foregroundMessageSub?.cancel();
    _foregroundMessageSub = null;
    await _messageOpenedSub?.cancel();
    _messageOpenedSub = null;
  }
}
