import 'dart:async';

import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppWorkspaceMode { marketplace, dashboard }

/// Coordinates whether a teacher/parent is browsing Marketplace Mode or working
/// inside an active organization's Dashboard Mode.
///
/// - Accounts without an active organization are locked to
///   [AppWorkspaceMode.marketplace] until they create or join an organization.
/// - Accounts WITH an active organization (including newly created orgs and
///   invited teachers) default to [AppWorkspaceMode.dashboard].
/// - Explicit switches between Dashboard and Marketplace are persisted per
///   device (scoped per user) so reloads and re-logins restore the last mode.
class AppWorkspaceModeCubit extends Cubit<AppWorkspaceMode> {
  AppWorkspaceModeCubit([this._storage]) : super(AppWorkspaceMode.dashboard);

  final SecureStorageService? _storage;
  String? _activeUserId;
  String? _loadedUserId;
  int _loadGeneration = 0;

  static bool hasActiveOrganization(User? user) {
    final orgId = user?.activeOrganizationId;
    return orgId != null && orgId.isNotEmpty;
  }

  static bool canAccessDashboard(User? user) {
    if (user == null) return false;
    if (user.isStudent || user.isAdmin) return true;
    return hasActiveOrganization(user);
  }

  static bool canAccessMarketplace(User? user) {
    if (user == null) return true;
    return !user.isStudent && !user.isAdmin;
  }

  AppWorkspaceMode effectiveModeFor(User? user) {
    if (user == null) return AppWorkspaceMode.marketplace;
    if (user.isStudent || user.isAdmin) return AppWorkspaceMode.dashboard;
    if (!hasActiveOrganization(user)) return AppWorkspaceMode.marketplace;
    return state;
  }

  void switchToMarketplace() {
    if (state != AppWorkspaceMode.marketplace) {
      emit(AppWorkspaceMode.marketplace);
    }
    final userId = _activeUserId;
    if (userId != null && userId.isNotEmpty) {
      unawaited(_persist(userId, AppWorkspaceMode.marketplace));
    }
  }

  /// Switches to [AppWorkspaceMode.dashboard] only when [user] has access
  /// (at least one active organization for teachers/parents, or student/admin).
  bool switchToDashboard(User? user) {
    if (user != null) {
      _activeUserId = user.id;
      _loadedUserId = user.id;
    }
    if (!canAccessDashboard(user)) {
      if (state != AppWorkspaceMode.marketplace) {
        emit(AppWorkspaceMode.marketplace);
      }
      return false;
    }
    if (state != AppWorkspaceMode.dashboard) {
      emit(AppWorkspaceMode.dashboard);
    }
    if (user != null && user.id.isNotEmpty) {
      unawaited(_persist(user.id, AppWorkspaceMode.dashboard));
    }
    return true;
  }

  void syncForUser(User? user) {
    if (user == null) {
      // Clear runtime pointer without erasing the persisted per-device choice
      // so logging back in restores the user's previous workspace mode.
      _activeUserId = null;
      _loadedUserId = null;
      _loadGeneration++;
      return;
    }

    _activeUserId = user.id;

    if (user.isStudent || user.isAdmin) {
      _loadedUserId = user.id;
      if (state != AppWorkspaceMode.dashboard) {
        emit(AppWorkspaceMode.dashboard);
      }
      return;
    }

    // Teachers/parents without an organization must stay in Marketplace Mode.
    // Do NOT persist this forced redirect so once they create or join an org
    // they naturally land in Dashboard Mode.
    if (!canAccessDashboard(user)) {
      _loadedUserId = null;
      if (state != AppWorkspaceMode.marketplace) {
        emit(AppWorkspaceMode.marketplace);
      }
      return;
    }

    // User has an active organization: restore persisted per-device preference
    // once per sign-in/hydration, defaulting to Dashboard Mode.
    if (_loadedUserId != user.id) {
      _loadedUserId = user.id;
      if (state != AppWorkspaceMode.dashboard) {
        emit(AppWorkspaceMode.dashboard);
      }
      unawaited(_restoreForUser(user.id));
    }
  }

  Future<void> _restoreForUser(String userId) async {
    final storage = _storage;
    if (storage == null || userId.isEmpty) return;
    final gen = ++_loadGeneration;
    try {
      final saved = await storage.readWorkspaceMode(userId);
      if (gen != _loadGeneration || _activeUserId != userId) return;
      final restored = saved == 'marketplace'
          ? AppWorkspaceMode.marketplace
          : AppWorkspaceMode.dashboard;
      if (state != restored) {
        emit(restored);
      }
    } on Object {
      // Keep default Dashboard Mode if storage read fails.
    }
  }

  Future<void> _persist(String userId, AppWorkspaceMode mode) async {
    final storage = _storage;
    if (storage == null) return;
    try {
      await storage.writeWorkspaceMode(userId, mode.name);
    } on Object {
      // Non-fatal: runtime state is already updated.
    }
  }
}
