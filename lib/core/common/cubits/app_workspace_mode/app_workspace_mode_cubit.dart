import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppWorkspaceMode { marketplace, dashboard }

/// Coordinates whether a teacher/parent is browsing Marketplace Mode or working
/// inside an active organization's Dashboard Mode.
///
/// Accounts without an active organization are locked to [AppWorkspaceMode.marketplace]
/// until they create or join an organization.
class AppWorkspaceModeCubit extends Cubit<AppWorkspaceMode> {
  AppWorkspaceModeCubit() : super(AppWorkspaceMode.dashboard);

  static bool hasActiveOrganization(User? user) {
    final orgId = user?.activeOrganizationId;
    return orgId != null && orgId.isNotEmpty;
  }

  static bool canAccessDashboard(User? user) {
    if (user == null || user.isParent) return false;
    if (user.isStudent || user.isAdmin) return true;
    return hasActiveOrganization(user);
  }

  static bool canAccessMarketplace(User? user) {
    if (user == null) return true;
    return !user.isStudent && !user.isAdmin;
  }

  AppWorkspaceMode effectiveModeFor(User? user) {
    if (user == null || user.isParent) return AppWorkspaceMode.marketplace;
    if (user.isStudent || user.isAdmin) return AppWorkspaceMode.dashboard;
    if (!hasActiveOrganization(user)) return AppWorkspaceMode.marketplace;
    return state;
  }

  void switchToMarketplace() {
    if (state != AppWorkspaceMode.marketplace) {
      emit(AppWorkspaceMode.marketplace);
    }
  }

  /// Switches to [AppWorkspaceMode.dashboard] only when [user] has access
  /// (at least one active organization for teachers/parents, or student/admin).
  bool switchToDashboard(User? user) {
    if (!canAccessDashboard(user)) {
      if (state != AppWorkspaceMode.marketplace) {
        emit(AppWorkspaceMode.marketplace);
      }
      return false;
    }
    if (state != AppWorkspaceMode.dashboard) {
      emit(AppWorkspaceMode.dashboard);
    }
    return true;
  }

  void syncForUser(User? user) {
    if (!canAccessDashboard(user) && state != AppWorkspaceMode.marketplace) {
      emit(AppWorkspaceMode.marketplace);
    }
  }
}
