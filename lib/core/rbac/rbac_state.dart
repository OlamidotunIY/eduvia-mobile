import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/router/paths/command_center_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';

/// Immutable global RBAC state computed from the active authenticated [User].
/// Strictly fail-closed: an empty `activeOrganizationPermissions` list NEVER
/// grants permission-gated organization features.
class RbacState {
  const RbacState({
    this.user,
    this.permissions = const <String>{},
  });

  factory RbacState.fromUser(User? user) {
    if (user == null) return const RbacState();
    return RbacState(
      user: user,
      permissions: Set<String>.unmodifiable(user.activeOrganizationPermissions),
    );
  }

  final User? user;
  final Set<String> permissions;

  bool get isAuthenticated => user != null;
  String? get activeOrganizationId => user?.activeOrganizationId;
  bool get hasActiveOrg =>
      activeOrganizationId != null && activeOrganizationId!.isNotEmpty;
  String? get activeRoleName =>
      user?.activeOrganizationRoleName ?? user?.activeOrganizationRole;

  bool hasPermission(String permission) => permissions.contains(permission);

  bool hasAnyPermission(Set<String> required) {
    if (required.isEmpty) return true;
    return required.any(permissions.contains);
  }

  bool canView(AppFeature feature) {
    final u = user;
    if (u == null) return false;
    final rule = kAppFeatureRules[feature];
    if (rule == null) return false;

    if (!rule.allowedRoles.contains(u.role)) return false;

    final isNonOrgRole = u.isParent || u.isStudent || u.isAdmin;
    if (isNonOrgRole && rule.bypassOrgPermissionsForNonOrgRoles) {
      return true;
    }

    if (rule.requiresActiveOrg && !hasActiveOrg) {
      return false;
    }

    if (!hasActiveOrg) {
      return rule.viewPermissions.isEmpty;
    }

    return hasAnyPermission(rule.viewPermissions);
  }

  bool canManage(AppFeature feature) {
    if (!canView(feature)) return false;
    final u = user;
    if (u == null) return false;
    final rule = kAppFeatureRules[feature]!;

    final isNonOrgRole = u.isParent || u.isStudent || u.isAdmin;
    if (isNonOrgRole && rule.bypassOrgPermissionsForNonOrgRoles) {
      return u.isAdmin;
    }

    if (rule.managePermissions.isEmpty) return true;
    return hasAnyPermission(rule.managePermissions);
  }

  /// Option C (Hybrid / Tiered Access): user can view this feature but cannot mutate it.
  bool isReadOnly(AppFeature feature) => canView(feature) && !canManage(feature);

  /// Centralized route-level RBAC check for GoRouter redirects.
  bool canAccessRoute(String location) {
    if (location == CommandCenterPaths.commandCenter) {
      return canView(AppFeature.aiCommandCenter);
    }
    if (location == MorePaths.orgTeamMembers) {
      return canView(AppFeature.orgMembers);
    }
    if (location == MorePaths.orgRoles) {
      return canView(AppFeature.orgRoles);
    }
    if (location == MorePaths.orgApplications) {
      return canView(AppFeature.orgApplications);
    }
    if (location == MorePaths.orgParents) {
      return canView(AppFeature.orgParents);
    }
    if (location == MorePaths.orgScheduling) {
      return canView(AppFeature.orgSchedulingAutomation);
    }
    if (location == MorePaths.orgPolicies) {
      return canView(AppFeature.orgPolicies);
    }
    if (location == MorePaths.orgSubscriptionPlan) {
      return canView(AppFeature.orgBillingSubscription);
    }
    if (location == MorePaths.orgPaymentMethods) {
      return canView(AppFeature.orgBillingPaymentMethods);
    }
    if (location == MorePaths.orgTuitionPlans) {
      return canView(AppFeature.orgBillingTuitionPlans);
    }
    if (location == MorePaths.orgWalletPayouts) {
      return canView(AppFeature.orgBillingWalletPayouts);
    }
    return true;
  }
}
