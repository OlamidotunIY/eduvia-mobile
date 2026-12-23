import 'dart:convert';

import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:flutter/foundation.dart';

/// Holds a pending invite deep link received while unauthenticated or
/// before onboarding finishes, so [AppRouter] can resume it automatically,
/// and remembers completed/dismissed invite routes so sticky OS launch intents
/// do not reopen them on hot restart or relaunch.
class PendingDeepLinkCoordinator extends ChangeNotifier {
  PendingDeepLinkCoordinator({SecureStorageService? storage})
    : _storage = storage;

  final SecureStorageService? _storage;
  final Set<String> _handledRoutes = <String>{};
  bool _initialized = false;
  String? _pendingRoute;

  String? get pendingRoute => _pendingRoute;

  bool get hasPendingRoute => _pendingRoute != null && _pendingRoute!.isNotEmpty;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final storage = _storage;
    if (storage == null) return;
    try {
      final raw = await storage.readHandledInvitesRaw();
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _handledRoutes.addAll(
          decoded.whereType<String>().where(isInviteRoute),
        );
      }
    } on Object {
      // Ignore corrupt cached handled invite list.
    }
  }

  /// Extracts `{kind, token}` from a normalized `/invite/...` route.
  static ({String kind, String token})? parseInviteRoute(String? route) {
    if (route == null || route.isEmpty) return null;
    final clean = route.split('?').first.split('#').first;
    final segments = clean.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length >= 3 && segments[0] == 'invite') {
      final kind = segments[1];
      final token = Uri.decodeComponent(segments[2]);
      if ((kind == 'organization' || kind == 'parent') && token.isNotEmpty) {
        return (kind: kind, token: token);
      }
    }
    return null;
  }

  /// Converts an incoming app link or web invite URI into an in-app route
  /// if supported (`/invite/organization/<token>` or `/invite/parent/<token>`).
  static String? extractSupportedRoute(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length >= 3 && segments[0] == 'invite') {
      final kind = segments[1];
      final token = Uri.encodeComponent(segments[2]);
      if (kind == 'organization' || kind == 'parent') {
        return '/invite/$kind/$token';
      }
    }

    // Handle custom scheme variants such as eduvia://invite/parent/<token>
    if (uri.scheme == 'eduvia' && uri.host == 'invite' && segments.length >= 2) {
      final kind = segments[0];
      final token = Uri.encodeComponent(segments[1]);
      if (kind == 'organization' || kind == 'parent') {
        return '/invite/$kind/$token';
      }
    }

    return null;
  }

  static bool isInviteRoute(String location) {
    return location.startsWith('/invite/organization/') ||
        location.startsWith('/invite/parent/');
  }

  bool isHandled(String route) => _handledRoutes.contains(route);

  String? handleIncomingUri(Uri uri) {
    final route = extractSupportedRoute(uri);
    if (route == null || _handledRoutes.contains(route)) return null;
    setPendingRoute(route);
    return route;
  }

  void setPendingRoute(String route) {
    if (!isInviteRoute(route) ||
        _handledRoutes.contains(route) ||
        _pendingRoute == route) {
      return;
    }
    _pendingRoute = route;
    notifyListeners();
  }

  String? consumePendingRoute() {
    final route = _pendingRoute;
    if (route == null) return null;
    _pendingRoute = null;
    return route;
  }

  Future<void> markHandledAndClear(String route) async {
    final normalized = route.trim();
    if (normalized.isEmpty) return;
    _handledRoutes.add(normalized);
    if (_pendingRoute == normalized) {
      _pendingRoute = null;
    }
    notifyListeners();

    final storage = _storage;
    if (storage == null) return;
    try {
      final list = _handledRoutes.toList(growable: false);
      final trimmed = list.length > 30 ? list.sublist(list.length - 30) : list;
      await storage.writeHandledInvitesRaw(jsonEncode(trimmed));
    } on Object {
      // Non-fatal persistence failure.
    }
  }

  void clear() {
    if (_pendingRoute == null) return;
    _pendingRoute = null;
    notifyListeners();
  }
}
