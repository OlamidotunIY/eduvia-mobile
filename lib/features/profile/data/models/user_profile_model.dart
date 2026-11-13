import 'package:eduvia_mobile/core/common/entities/user.dart';

class UserProfileModel extends User {
  const UserProfileModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    super.imageUrl,
    super.userType,
    super.onboardingStatus,
    super.emailVerified,
    super.timezone,
    super.activeOrganizationId,
    super.activeOrganizationName,
    super.activeOrganizationRole,
    super.activeOrganizationPermissions,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;
    final orgMap = json['activeOrganization'] is Map<String, dynamic>
        ? json['activeOrganization'] as Map<String, dynamic>
        : null;
    final rawPermissions = orgMap?['permissions'];
    final permissions = rawPermissions is List
        ? rawPermissions.whereType<String>().toList(growable: false)
        : const <String>[];

    return UserProfileModel(
      id: userMap['id']?.toString() ?? '',
      firstName: userMap['firstName'] as String? ?? '',
      lastName: userMap['lastName'] as String? ?? '',
      email: userMap['email'] as String? ?? '',
      imageUrl: userMap['image'] as String?,
      userType: userMap['userType'] as String? ?? 'pending',
      onboardingStatus: userMap['onboardingStatus'] as String? ?? 'pending',
      emailVerified: userMap['emailVerified'] == true,
      timezone: userMap['timezone'] as String? ?? 'UTC',
      activeOrganizationId: orgMap?['id']?.toString(),
      activeOrganizationName: orgMap?['name'] as String?,
      activeOrganizationRole: orgMap?['role'] as String?,
      activeOrganizationPermissions: permissions,
    );
  }
}
