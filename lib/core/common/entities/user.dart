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
    this.activeOrganizationRole,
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
  final String? activeOrganizationRole;

  String get displayName => '$firstName $lastName'.trim();

  bool get isOnboardingCompleted => onboardingStatus == 'completed';
}
