import 'dart:async';
import 'dart:io' show Platform;

import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Coordinates per-device Firebase Cloud Messaging permission & token
/// registration so each signed-in device maintains its own active push token
/// on the backend without overwriting other devices.
class PushNotificationService {
  PushNotificationService({
    required ApiClient client,
    required SecureStorageService storage,
  }) : _client = client,
       _storage = storage;

  final ApiClient _client;
  final SecureStorageService _storage;

  bool _firebaseInitialized = false;
  bool _firebaseUnavailable = false;
  StreamSubscription<String>? _tokenRefreshSub;
  String? _activeUserId;

  Future<bool> _ensureInitialized() async {
    if (_firebaseInitialized) return true;
    if (_firebaseUnavailable || kIsWeb) return false;
    if (!Platform.isAndroid && !Platform.isIOS) return false;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseInitialized = true;
      return true;
    } on Object {
      _firebaseUnavailable = true;
      return false;
    }
  }

  Future<String?> readCurrentDeviceToken() async {
    if (await _ensureInitialized()) {
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.trim().isNotEmpty) {
          return token.trim();
        }
      } on Object {
        // Fallback to cached token below.
      }
    }
    return _storage.readPushToken();
  }

  /// Registers the current physical device's FCM token with `/devices/tokens`
  /// if permission is granted (or requested on first setup).
  ///
  /// Returns `registered` (true when synced with backend) and
  /// `promptedAndGranted` (true only if the interactive OS prompt ran now
  /// and the user granted permission).
  Future<({bool registered, bool promptedAndGranted})> ensureRegisteredForUser({
    required String userId,
    bool promptOnFirstLaunch = true,
    bool forcePrompt = false,
    bool forceSync = false,
    bool registerIfAlreadyAuthorized = true,
  }) async {
    _activeUserId = userId;
    if (!await _ensureInitialized()) {
      return (registered: false, promptedAndGranted: false);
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
        await _storage.markPushPrompted();
        settings = await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      final authorized =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!authorized) {
        return (registered: false, promptedAndGranted: false);
      }

      if (!promptedNow && !forcePrompt && !registerIfAlreadyAuthorized) {
        return (registered: false, promptedAndGranted: false);
      }

      final token = await messaging.getToken();
      if (token == null || token.trim().isEmpty) {
        return (registered: false, promptedAndGranted: false);
      }

      await _syncTokenIfNeeded(
        userId: userId,
        token: token.trim(),
        forceSync: forceSync || promptedNow || forcePrompt,
      );
      _listenForTokenRefresh();
      return (registered: true, promptedAndGranted: promptedNow);
    } on Object {
      return (registered: false, promptedAndGranted: false);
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
    final storedToken = await _storage.readPushToken();
    final storedUserId = await _storage.readPushUserId();
    return storedToken != null &&
        storedToken.isNotEmpty &&
        storedUserId == userId;
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }
}
