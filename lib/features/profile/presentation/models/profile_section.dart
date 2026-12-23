import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';

/// All profile, preference, role-hub, and organization setting pages
/// surfaced across Mobile push navigation and Tablet Master-Detail split view.
enum ProfileSectionId {
  // Universal
  generalProfile,
  accountSecurity,
  notifications,
  appearance,

  // Parent
  parentChildren,
  parentFamilyControls,
  parentBilling,

  // Student
  studentAcademics,

  // Student & Teacher
  classroomMedia,

  // Teacher
  educatorPortfolio,
  teachingPreferences,
  teacherApplications,

  // Organization (4 grouped domains for Teachers/Admins with an active org)
  orgIdentityMarketplace,
  orgTeamAdmissions,
  orgPoliciesAi,
  orgPlanWallet,

  // Support
  helpSupport,
}

/// Inner segmented sub-tab inside a grouped [ProfileSectionDescriptor].
class ProfileSubTabItem {
  const ProfileSubTabItem({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

/// Metadata describing a single navigable profile/settings page.
class ProfileSectionDescriptor {
  const ProfileSectionDescriptor({
    required this.id,
    required this.routePath,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.subTabs = const [],
  });

  final ProfileSectionId id;
  final String routePath;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<ProfileSubTabItem> subTabs;
}

/// Named group of sections displayed in the Profile Root or Tablet Master Pane.
class ProfileNavGroup {
  const ProfileNavGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<ProfileSectionDescriptor> items;
}

/// Returns the catalog descriptor for [id].
ProfileSectionDescriptor describeProfileSection(
  ProfileSectionId id, {
  User? user,
}) {
  return switch (id) {
    ProfileSectionId.generalProfile => ProfileSectionDescriptor(
        id: id,
        routePath: MorePaths.generalProfile,
        title: 'General profile',
        subtitle: user?.email ?? 'Name, contact & regional info',
        icon: Icons.person_outline_rounded,
      ),
    ProfileSectionId.accountSecurity => const ProfileSectionDescriptor(
        id: ProfileSectionId.accountSecurity,
        routePath: MorePaths.security,
        title: 'Security & sessions',
        subtitle: 'Two-factor status & active device sessions',
        icon: Icons.lock_outline_rounded,
      ),
    ProfileSectionId.notifications => const ProfileSectionDescriptor(
        id: ProfileSectionId.notifications,
        routePath: MorePaths.notifications,
        title: 'Notifications',
        subtitle: 'Delivery channels & alert triggers',
        icon: Icons.notifications_none_rounded,
      ),
    ProfileSectionId.appearance => const ProfileSectionDescriptor(
        id: ProfileSectionId.appearance,
        routePath: MorePaths.appearance,
        title: 'Appearance & accessibility',
        subtitle: 'Theme mode, density & reduced motion',
        icon: Icons.palette_outlined,
      ),
    ProfileSectionId.parentChildren => const ProfileSectionDescriptor(
        id: ProfileSectionId.parentChildren,
        routePath: MorePaths.children,
        title: 'My children',
        subtitle: 'Linked learner accounts & academic overview',
        icon: Icons.family_restroom_outlined,
      ),
    ProfileSectionId.parentFamilyControls => const ProfileSectionDescriptor(
        id: ProfileSectionId.parentFamilyControls,
        routePath: MorePaths.familyControls,
        title: 'Family & oversight',
        subtitle: 'Booking approval, recordings & digest schedule',
        icon: Icons.shield_outlined,
      ),
    ProfileSectionId.parentBilling => ProfileSectionDescriptor(
        id: ProfileSectionId.parentBilling,
        routePath: MorePaths.billing,
        title: user != null && !user.isParent
            ? 'Billing & payment'
            : 'Tuition & billing',
        subtitle: user != null && !user.isParent
            ? 'Saved cards & payment preferences'
            : 'Subscriptions, payment methods, invoices & refunds',
        icon: Icons.receipt_long_outlined,
        subTabs: [
          if (user == null || user.isParent)
            const ProfileSubTabItem(
              id: 'subscriptions',
              label: 'Subscriptions',
              icon: Icons.autorenew_rounded,
            ),
          const ProfileSubTabItem(
            id: 'payment_methods',
            label: 'Payment methods',
            icon: Icons.credit_card_outlined,
          ),
          const ProfileSubTabItem(
            id: 'invoices',
            label: 'Invoices & refunds',
            icon: Icons.description_outlined,
          ),
        ],
      ),
    ProfileSectionId.studentAcademics => const ProfileSectionDescriptor(
        id: ProfileSectionId.studentAcademics,
        routePath: MorePaths.academics,
        title: 'Learning & guardians',
        subtitle: 'Curriculum profile, enrollments & linked parent',
        icon: Icons.menu_book_outlined,
      ),
    ProfileSectionId.classroomMedia => const ProfileSectionDescriptor(
        id: ProfileSectionId.classroomMedia,
        routePath: MorePaths.classroomMedia,
        title: 'Learning board & A/V',
        subtitle: 'Canvas surface defaults & camera/mic preferences',
        icon: Icons.tune_rounded,
      ),
    ProfileSectionId.educatorPortfolio => const ProfileSectionDescriptor(
        id: ProfileSectionId.educatorPortfolio,
        routePath: MorePaths.educatorPortfolio,
        title: 'Educator portfolio',
        subtitle: 'Headline, subjects, bio & career track record',
        icon: Icons.workspace_premium_outlined,
      ),
    ProfileSectionId.teachingPreferences => const ProfileSectionDescriptor(
        id: ProfileSectionId.teachingPreferences,
        routePath: MorePaths.teachingPreferences,
        title: 'Teaching preferences',
        subtitle: 'Lesson duration, buffer time & automation',
        icon: Icons.event_note_outlined,
      ),
    ProfileSectionId.teacherApplications => const ProfileSectionDescriptor(
        id: ProfileSectionId.teacherApplications,
        routePath: MorePaths.applications,
        title: 'My applications',
        subtitle: 'Review submitted academy teaching requests',
        icon: Icons.assignment_turned_in_outlined,
      ),
    ProfileSectionId.orgIdentityMarketplace => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgIdentityMarketplace,
        routePath: MorePaths.orgIdentity,
        title: 'Profile & marketplace',
        subtitle: 'Academy branding, listing status & hiring',
        icon: Icons.storefront_outlined,
        subTabs: [
          ProfileSubTabItem(
            id: 'identity',
            label: 'Identity & branding',
            icon: Icons.badge_outlined,
          ),
          ProfileSubTabItem(
            id: 'listing',
            label: 'Listing & tuition',
            icon: Icons.public_outlined,
          ),
          ProfileSubTabItem(
            id: 'subjects',
            label: 'Subjects & hiring',
            icon: Icons.subject_rounded,
          ),
        ],
      ),
    ProfileSectionId.orgTeamAdmissions => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgTeamAdmissions,
        routePath: MorePaths.orgTeam,
        title: 'Team & admissions',
        subtitle: 'Members, RBAC roles, applications & parents',
        icon: Icons.groups_outlined,
        subTabs: [
          ProfileSubTabItem(
            id: 'members',
            label: 'Team & members',
            icon: Icons.people_outline_rounded,
          ),
          ProfileSubTabItem(
            id: 'roles',
            label: 'Roles & permissions',
            icon: Icons.admin_panel_settings_outlined,
          ),
          ProfileSubTabItem(
            id: 'applications',
            label: 'Applications',
            icon: Icons.how_to_reg_outlined,
          ),
          ProfileSubTabItem(
            id: 'parents',
            label: 'Parents & invites',
            icon: Icons.mark_email_read_outlined,
          ),
        ],
      ),
    ProfileSectionId.orgPoliciesAi => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgPoliciesAi,
        routePath: MorePaths.orgPolicies,
        title: 'Policies & AI',
        subtitle: 'Booking rules, availability & AI delegation',
        icon: Icons.auto_awesome_outlined,
        subTabs: [
          ProfileSubTabItem(
            id: 'policy',
            label: 'Booking policy',
            icon: Icons.rule_outlined,
          ),
          ProfileSubTabItem(
            id: 'availability',
            label: 'My availability',
            icon: Icons.calendar_today_outlined,
          ),
          ProfileSubTabItem(
            id: 'ai',
            label: 'AI & delegation',
            icon: Icons.smart_toy_outlined,
          ),
          ProfileSubTabItem(
            id: 'knowledge',
            label: 'Knowledge base',
            icon: Icons.library_books_outlined,
          ),
        ],
      ),
    ProfileSectionId.orgPlanWallet => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgPlanWallet,
        routePath: MorePaths.orgPlan,
        title: 'Plan & wallet',
        subtitle: 'SaaS plan, AI quota, tuition tiers & payouts',
        icon: Icons.account_balance_wallet_outlined,
        subTabs: [
          ProfileSubTabItem(
            id: 'plan',
            label: 'Plan & AI quota',
            icon: Icons.workspace_premium_outlined,
          ),
          ProfileSubTabItem(
            id: 'payment_methods',
            label: 'Payment methods',
            icon: Icons.credit_card_outlined,
          ),
          ProfileSubTabItem(
            id: 'tuition_plans',
            label: 'Tuition plans',
            icon: Icons.sell_outlined,
          ),
          ProfileSubTabItem(
            id: 'wallet',
            label: 'Wallet & payouts',
            icon: Icons.account_balance_outlined,
          ),
          ProfileSubTabItem(
            id: 'invoices',
            label: 'Invoices & refunds',
            icon: Icons.receipt_outlined,
          ),
        ],
      ),
    ProfileSectionId.helpSupport => const ProfileSectionDescriptor(
        id: ProfileSectionId.helpSupport,
        routePath: MorePaths.support,
        title: 'Help & support',
        subtitle: 'Diagnostics & platform information',
        icon: Icons.help_outline_rounded,
      ),
  };
}

bool _hasAnyPermission(User user, Set<String> required) {
  final perms = user.activeOrganizationPermissions;
  if (perms.isEmpty) return true;
  return required.any(perms.contains);
}

/// Builds the role-aware, RBAC-filtered navigation hierarchy for [user].
List<ProfileNavGroup> buildProfileNavGroups(
  User user, {
  required AppWorkspaceMode activeMode,
}) {
  final hasActiveOrg = AppWorkspaceModeCubit.hasActiveOrganization(user);

  final groups = <ProfileNavGroup>[
    ProfileNavGroup(
      title: 'Account',
      items: [
        describeProfileSection(ProfileSectionId.generalProfile, user: user),
        describeProfileSection(ProfileSectionId.accountSecurity, user: user),
        describeProfileSection(ProfileSectionId.notifications, user: user),
        describeProfileSection(ProfileSectionId.appearance, user: user),
      ],
    ),
  ];

  if (user.isParent) {
    groups.add(
      ProfileNavGroup(
        title: 'Family & Tuition',
        items: [
          describeProfileSection(ProfileSectionId.parentChildren, user: user),
          describeProfileSection(
            ProfileSectionId.parentFamilyControls,
            user: user,
          ),
          describeProfileSection(ProfileSectionId.parentBilling, user: user),
        ],
      ),
    );
  } else if (user.isStudent) {
    groups.add(
      ProfileNavGroup(
        title: 'Learning & Classroom',
        items: [
          describeProfileSection(ProfileSectionId.studentAcademics, user: user),
          describeProfileSection(ProfileSectionId.classroomMedia, user: user),
        ],
      ),
    );
  } else if (user.isTeacher) {
    groups.add(
      ProfileNavGroup(
        title: 'Educator & Teaching',
        items: [
          describeProfileSection(
            ProfileSectionId.educatorPortfolio,
            user: user,
          ),
          describeProfileSection(
            ProfileSectionId.teachingPreferences,
            user: user,
          ),
          describeProfileSection(ProfileSectionId.classroomMedia, user: user),
          describeProfileSection(ProfileSectionId.parentBilling, user: user),
          if (!hasActiveOrg || activeMode == AppWorkspaceMode.marketplace)
            describeProfileSection(
              ProfileSectionId.teacherApplications,
              user: user,
            ),
        ],
      ),
    );
  } else if (user.isAdmin) {
    groups.add(
      ProfileNavGroup(
        title: 'Classroom & Tools',
        items: [
          describeProfileSection(ProfileSectionId.classroomMedia, user: user),
          describeProfileSection(ProfileSectionId.parentBilling, user: user),
        ],
      ),
    );
  }

  if ((user.isTeacher || user.isAdmin) && hasActiveOrg) {
    final orgItems = <ProfileSectionDescriptor>[
      if (_hasAnyPermission(user, const {
        'organization:update',
        'organization:marketplace:manage',
        'subjects:read',
        'applications:review',
      }))
        describeProfileSection(
          ProfileSectionId.orgIdentityMarketplace,
          user: user,
        ),
      if (_hasAnyPermission(user, const {
        'members:read',
        'roles:read',
        'applications:read',
        'organization:update',
      }))
        describeProfileSection(ProfileSectionId.orgTeamAdmissions, user: user),
      if (_hasAnyPermission(user, const {
        'organization:policy:update',
        'lessons:read',
        'ai:assistant:use',
        'ai:delegation:manage',
      }))
        describeProfileSection(ProfileSectionId.orgPoliciesAi, user: user),
      if (_hasAnyPermission(user, const {
        'billing:read',
        'billing:manage',
        'organization:update',
      }))
        describeProfileSection(ProfileSectionId.orgPlanWallet, user: user),
    ];

    if (orgItems.isNotEmpty) {
      final orgName = user.activeOrganizationName;
      groups.add(
        ProfileNavGroup(
          title: (orgName != null && orgName.isNotEmpty)
              ? 'Organization · $orgName'
              : 'Organization Settings',
          items: orgItems,
        ),
      );
    }
  }

  groups.add(
    ProfileNavGroup(
      title: 'Support',
      items: [
        describeProfileSection(ProfileSectionId.helpSupport, user: user),
      ],
    ),
  );

  return groups;
}
