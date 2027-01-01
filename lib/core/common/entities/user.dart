enum UserRole {
  teacher,
  student,
  parent,
  admin,
  pending;

  static UserRole fromString(String value) {
    return switch (value.toLowerCase()) {
      'teacher' => UserRole.teacher,
      'student' => UserRole.student,
      'parent' => UserRole.parent,
      'admin' => UserRole.admin,
      _ => UserRole.pending,
    };
  }
}

class OrganizationMembership {
  const OrganizationMembership({
    required this.id,
    required this.name,
    required this.slug,
    required this.role,
    this.status = 'active',
    this.memberCount = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String role;
  final String status;
  final int memberCount;
}

class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.imageUrl,
    this.userType = 'pending',
    this.onboardingStatus = 'pending',
    this.emailVerified = false,
    this.timezone = 'UTC',
    this.activeOrganizationId,
    this.activeOrganizationName,
    this.activeOrganizationSlug,
    this.activeOrganizationRole,
    this.activeOrganizationRoleName,
    this.activeOrganizationPermissions = const [],
    this.activePlanTier,
    this.activePlanName,
    this.organizations = const [],
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? imageUrl;
  final String userType;
  final String onboardingStatus;
  final bool emailVerified;
  final String timezone;
  final String? activeOrganizationId;
  final String? activeOrganizationName;
  final String? activeOrganizationSlug;
  final String? activeOrganizationRole;
  final String? activeOrganizationRoleName;
  final List<String> activeOrganizationPermissions;
  final String? activePlanTier;
  final String? activePlanName;
  final List<OrganizationMembership> organizations;

  String get displayName => '$firstName $lastName'.trim();

  bool get isOnboardingCompleted => onboardingStatus == 'completed';

  UserRole get role => UserRole.fromString(userType);

  bool get isTeacher => role == UserRole.teacher;

  bool get isStudent => role == UserRole.student;

  bool get isParent => role == UserRole.parent;

  bool get isAdmin => role == UserRole.admin;

  bool hasPermission(String permission) =>
      activeOrganizationPermissions.contains(permission);
}
