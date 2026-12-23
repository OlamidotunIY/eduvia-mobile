import 'package:flutter/foundation.dart';

/// Holds a pending invite deep link received while unauthenticated or
/// before onboarding finishes, so [AppRouter] can resume it automatically.
class PendingDeepLinkCoordinator extends ChangeNotifier {
  String? _pendingRoute;

  String? get pendingRoute => _pendingRoute;

  bool get hasPendingRoute => _pendingRoute != null && _pendingRoute!.isNotEmpty;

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

  String? handleIncomingUri(Uri uri) {
    final route = extractSupportedRoute(uri);
    if (route == null) return null;
    setPendingRoute(route);
    return route;
  }

  void setPendingRoute(String route) {
    if (!isInviteRoute(route) || _pendingRoute == route) return;
    _pendingRoute = route;
    notifyListeners();
  }

  String? consumePendingRoute() {
    final route = _pendingRoute;
    if (route == null) return null;
    _pendingRoute = null;
    return route;
  }

  void clear() {
    if (_pendingRoute == null) return;
    _pendingRoute = null;
    notifyListeners();
  }
}
