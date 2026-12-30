import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/rbac_state.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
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

  // Student, Teacher & Admin
  classroomMedia,
  studentProgress,

  // Teacher personal settings
  educatorPortfolio,
  teacherAvailability,
  teacherBookingPolicy,
  teacherPayouts,
  teacherApplications,

  // Organization settings (strictly RBAC-gated via global RbacCubit)
  orgIdentityMarketplace,
  orgTeamAdmissions,
  orgSchedulingAutomation,
  orgPolicies,
  orgSubscriptionPlan,
  orgPaymentMethods,
  orgTuitionPlans,
  orgWalletPayouts,
  orgInvoicesRefunds,

  // Support
  helpSupport,
}

/// Inner segmented sub-tab inside a grouped [ProfileSectionDescriptor].
class ProfileSubTabItem {
  const ProfileSubTabItem({
    required this.id,
    required this.label,
    required this.icon,
    this.feature,
  });

  final String id;
  final String label;
  final IconData icon;
  final AppFeature? feature;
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
    ProfileSectionId.parentBilling => const ProfileSectionDescriptor(
        id: ProfileSectionId.parentBilling,
        routePath: MorePaths.billing,
        title: 'Tuition & billing',
        subtitle: 'Subscriptions, payment methods, invoices & refunds',
        icon: Icons.receipt_long_outlined,
        subTabs: [
          ProfileSubTabItem(
            id: 'subscriptions',
            label: 'Subscriptions',
            icon: Icons.autorenew_rounded,
          ),
          ProfileSubTabItem(
            id: 'payment_methods',
            label: 'Payment methods',
            icon: Icons.credit_card_outlined,
          ),
          ProfileSubTabItem(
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
    ProfileSectionId.studentProgress => const ProfileSectionDescriptor(
        id: ProfileSectionId.studentProgress,
        routePath: ProgressPaths.progress,
        title: 'Student progress',
        subtitle: 'Curriculum mastery graphs & learner reports',
        icon: Icons.auto_graph_rounded,
        feature: AppFeature.learnersProgress,
      ),
    ProfileSectionId.educatorPortfolio => const ProfileSectionDescriptor(
        id: ProfileSectionId.educatorPortfolio,
        routePath: MorePaths.educatorPortfolio,
        title: 'Educator portfolio',
        subtitle: 'Headline, subjects, bio & career track record',
        icon: Icons.workspace_premium_outlined,
      ),
    ProfileSectionId.teacherAvailability => const ProfileSectionDescriptor(
        id: ProfileSectionId.teacherAvailability,
        routePath: MorePaths.teacherAvailability,
        title: 'My availability',
        subtitle: 'Recurring weekly teaching hours & open booking slots',
        icon: Icons.calendar_today_outlined,
      ),
    ProfileSectionId.teacherBookingPolicy => const ProfileSectionDescriptor(
        id: ProfileSectionId.teacherBookingPolicy,
        routePath: MorePaths.teacherBookingPolicy,
        title: 'Booking policy',
        subtitle: 'Personal daily caps, prep buffer & confirmation rules',
        icon: Icons.event_available_outlined,
      ),
    ProfileSectionId.teacherPayouts => const ProfileSectionDescriptor(
        id: ProfileSectionId.teacherPayouts,
        routePath: MorePaths.teacherPayouts,
        title: 'Payouts',
        subtitle: 'Settlement frequency & payout destination reference',
        icon: Icons.account_balance_wallet_outlined,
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
            feature: AppFeature.orgProfileMarketplace,
          ),
          ProfileSubTabItem(
            id: 'listing',
            label: 'Listing & tuition',
            icon: Icons.public_outlined,
            feature: AppFeature.orgProfileMarketplace,
          ),
          ProfileSubTabItem(
            id: 'subjects',
            label: 'Subjects & hiring',
            icon: Icons.subject_rounded,
            feature: AppFeature.orgSubjects,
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
            feature: AppFeature.orgMembers,
          ),
          ProfileSubTabItem(
            id: 'roles',
            label: 'Roles & permissions',
            icon: Icons.admin_panel_settings_outlined,
            feature: AppFeature.orgRoles,
          ),
          ProfileSubTabItem(
            id: 'applications',
            label: 'Applications',
            icon: Icons.how_to_reg_outlined,
            feature: AppFeature.orgApplications,
          ),
          ProfileSubTabItem(
            id: 'parents',
            label: 'Parents & invites',
            icon: Icons.mark_email_read_outlined,
            feature: AppFeature.orgParents,
          ),
        ],
      ),
    ProfileSectionId.orgSchedulingAutomation => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgSchedulingAutomation,
        routePath: MorePaths.orgScheduling,
        title: 'Scheduling & automation',
        subtitle: 'Default lesson duration, buffers & booking automation',
        icon: Icons.event_note_outlined,
      ),
    ProfileSectionId.orgPolicies => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgPolicies,
        routePath: MorePaths.orgPolicies,
        title: 'Policies',
        subtitle: 'Booking notice, cancellation, no-show & report SLAs',
        icon: Icons.rule_outlined,
      ),
    ProfileSectionId.orgSubscriptionPlan => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgSubscriptionPlan,
        routePath: MorePaths.orgSubscriptionPlan,
        title: 'Subscription & AI quota',
        subtitle: 'Organization SaaS tier, billing cycle & monthly AI tokens',
        icon: Icons.workspace_premium_outlined,
      ),
    ProfileSectionId.orgPaymentMethods => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgPaymentMethods,
        routePath: MorePaths.orgPaymentMethods,
        title: 'Billing & payment methods',
        subtitle: 'Organization saved cards & default billing method',
        icon: Icons.credit_card_outlined,
      ),
    ProfileSectionId.orgTuitionPlans => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgTuitionPlans,
        routePath: MorePaths.orgTuitionPlans,
        title: 'Tuition plans',
        subtitle: 'Published parent enrollment tiers & billing intervals',
        icon: Icons.sell_outlined,
      ),
    ProfileSectionId.orgWalletPayouts => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgWalletPayouts,
        routePath: MorePaths.orgWalletPayouts,
        title: 'Wallet & payouts',
        subtitle: 'Tuition settlement account, Connect status & payouts',
        icon: Icons.account_balance_outlined,
      ),
    ProfileSectionId.orgInvoicesRefunds => const ProfileSectionDescriptor(
        id: ProfileSectionId.orgInvoicesRefunds,
        routePath: MorePaths.orgInvoicesRefunds,
        title: 'Invoices & refunds',
        subtitle: 'Organization billing invoices, receipts & refund records',
        icon: Icons.receipt_outlined,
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

/// Builds the role-aware, strictly RBAC-filtered navigation hierarchy for [user].
List<ProfileNavGroup> buildProfileNavGroups(
  User user, {
  required AppWorkspaceMode activeMode,
  RbacState? rbac,
}) {
  final effectiveRbac = rbac ?? RbacState.fromUser(user);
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
            ProfileSectionId.teacherAvailability,
            user: user,
          ),
          describeProfileSection(
            ProfileSectionId.teacherBookingPolicy,
            user: user,
          ),
          describeProfileSection(
            ProfileSectionId.teacherPayouts,
            user: user,
          ),
          describeProfileSection(ProfileSectionId.classroomMedia, user: user),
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
        ],
      ),
    );
  }

  if ((user.isTeacher || user.isAdmin) && hasActiveOrg) {
    final orgItems = <ProfileSectionDescriptor>[
      if (effectiveRbac.canView(AppFeature.learnersProgress))
        describeProfileSection(
          ProfileSectionId.studentProgress,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgProfileMarketplace))
        describeProfileSection(
          ProfileSectionId.orgIdentityMarketplace,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgTeamAdmissions))
        describeProfileSection(ProfileSectionId.orgTeamAdmissions, user: user),
      if (effectiveRbac.canView(AppFeature.orgSchedulingAutomation))
        describeProfileSection(
          ProfileSectionId.orgSchedulingAutomation,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgPolicies))
        describeProfileSection(ProfileSectionId.orgPolicies, user: user),
      if (effectiveRbac.canView(AppFeature.orgBillingSubscription))
        describeProfileSection(
          ProfileSectionId.orgSubscriptionPlan,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgBillingPaymentMethods))
        describeProfileSection(
          ProfileSectionId.orgPaymentMethods,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgBillingTuitionPlans))
        describeProfileSection(
          ProfileSectionId.orgTuitionPlans,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgBillingWalletPayouts))
        describeProfileSection(
          ProfileSectionId.orgWalletPayouts,
          user: user,
        ),
      if (effectiveRbac.canView(AppFeature.orgBillingInvoicesRefunds))
        describeProfileSection(
          ProfileSectionId.orgInvoicesRefunds,
          user: user,
        ),
    ];

    if (orgItems.isNotEmpty) {
      groups.add(
        ProfileNavGroup(
          title: 'Organization',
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
