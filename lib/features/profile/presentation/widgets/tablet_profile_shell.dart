import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/appearance_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/classroom_media_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/educator_portfolio_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/family_oversight_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/general_profile_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/help_support_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/notification_preferences_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_applications_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_parents_invites_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_payment_methods_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_policies_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_roles_permissions_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_scheduling_automation_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_subscription_plan_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_team_members_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_tuition_plans_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_wallet_payouts_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/parent_children_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/security_sessions_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/student_academics_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_applications_section_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_availability_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_booking_policy_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_payouts_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/tuition_billing_page.dart';
import 'package:eduvia_mobile/features/progress/presentation/pages/progress_hub_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/master_nav_item.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_context_card.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/tablet_detail_top_bar.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/tablet_master_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tablet 2-column Master-Detail shell displaying categorized profile links in
/// the Master rail and the active dedicated page widget in the Detail canvas.
class TabletProfileShell extends StatelessWidget {
  const TabletProfileShell({
    super.key,
    required this.user,
    required this.activeMode,
    required this.groups,
    required this.selectedSection,
    required this.switchingOrgId,
    required this.onSelectSection,
  });

  final User user;
  final AppWorkspaceMode activeMode;
  final List<ProfileNavGroup> groups;
  final ProfileSectionId selectedSection;
  final String? switchingOrgId;
  final ValueChanged<ProfileSectionId> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final roleLabel = profileRoleLabel(user.role);
    final descriptor = describeProfileSection(selectedSection, user: user);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: density.sidebarWidth,
          decoration: BoxDecoration(
            color: pallet.card,
            border: Border(
              right: BorderSide(
                width: density.borderWidth,
                color: density.highContrast
                    ? pallet.border
                    : pallet.border.withValues(alpha: 0.6),
              ),
            ),
          ),
          child: SafeArea(
            left: false,
            right: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TabletMasterHeader(user: user, roleLabel: roleLabel),
                if ((user.isTeacher || user.isAdmin || user.isParent) &&
                    AppWorkspaceModeCubit.hasActiveOrganization(user) &&
                    AppWorkspaceModeCubit.canAccessMarketplace(user))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: ProfileContextCard(
                      user: user,
                      activeMode: activeMode,
                      switchingOrgId: switchingOrgId,
                      compact: true,
                    ),
                  ),
                Divider(
                  height: 1,
                  thickness: density.dividerThickness,
                  color: density.highContrast
                      ? pallet.border
                      : pallet.border.withValues(alpha: 0.45),
                ),
                Expanded(
                  child: ListView(
                    padding: density.compactMode
                        ? const EdgeInsets.fromLTRB(10, 8, 10, 10)
                        : const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    children: [
                      for (var gi = 0; gi < groups.length; gi++) ...[
                        if (gi > 0) SizedBox(height: density.compactMode ? 10 : 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            groups[gi].title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10.5,
                              letterSpacing: 1.2,
                              color: pallet.mutedForeground,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        for (final item in groups[gi].items) ...[
                          MasterNavItem(
                            item: item,
                            selected: item.id == selectedSection,
                            onTap: () => onSelectSection(item.id),
                          ),
                          const SizedBox(height: 2),
                        ],
                      ],
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: density.dividerThickness,
                  color: density.highContrast
                      ? pallet.border
                      : pallet.border.withValues(alpha: 0.45),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => confirmProfileSignOut(
                      context,
                      onConfirm: () => context.read<AuthBloc>().add(
                        const LogoutRequested(),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: pallet.destructive,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Sign out',
                            style: textTheme.labelLarge?.copyWith(
                              color: pallet.destructive,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: pallet.background,
            child: SafeArea(
              left: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TabletDetailTopBar(descriptor: descriptor),
                  Expanded(child: _buildDetailPage(selectedSection)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailPage(ProfileSectionId sectionId) {
    return switch (sectionId) {
      ProfileSectionId.generalProfile =>
        const GeneralProfilePage(embedded: true),
      ProfileSectionId.accountSecurity =>
        const SecuritySessionsPage(embedded: true),
      ProfileSectionId.notifications =>
        const NotificationPreferencesPage(embedded: true),
      ProfileSectionId.appearance => const AppearancePage(embedded: true),
      ProfileSectionId.parentChildren =>
        const ParentChildrenPage(embedded: true),
      ProfileSectionId.parentFamilyControls =>
        const FamilyOversightPage(embedded: true),
      ProfileSectionId.parentBilling =>
        const TuitionBillingPage(embedded: true),
      ProfileSectionId.studentAcademics =>
        const StudentAcademicsPage(embedded: true),
      ProfileSectionId.classroomMedia =>
        const ClassroomMediaPage(embedded: true),
      ProfileSectionId.educatorPortfolio =>
        const EducatorPortfolioPage(embedded: true),
      ProfileSectionId.teacherAvailability =>
        const TeacherAvailabilityPage(embedded: true),
      ProfileSectionId.teacherBookingPolicy =>
        const TeacherBookingPolicyPage(embedded: true),
      ProfileSectionId.teacherPayouts =>
        const TeacherPayoutsPage(embedded: true),
      ProfileSectionId.teacherApplications =>
        const TeacherApplicationsSectionPage(embedded: true),
      ProfileSectionId.orgTeamMembers =>
        const OrgTeamMembersPage(embedded: true),
      ProfileSectionId.orgRolesPermissions =>
        const OrgRolesPermissionsPage(embedded: true),
      ProfileSectionId.orgApplications =>
        const OrgApplicationsPage(embedded: true),
      ProfileSectionId.orgParentsInvites =>
        const OrgParentsInvitesPage(embedded: true),
      ProfileSectionId.orgSchedulingAutomation =>
        const OrgSchedulingAutomationPage(embedded: true),
      ProfileSectionId.orgPolicies => const OrgPoliciesPage(embedded: true),
      ProfileSectionId.orgSubscriptionPlan =>
        const OrgSubscriptionPlanPage(embedded: true),
      ProfileSectionId.orgPaymentMethods =>
        const OrgPaymentMethodsPage(embedded: true),
      ProfileSectionId.orgTuitionPlans =>
        const OrgTuitionPlansPage(embedded: true),
      ProfileSectionId.orgWalletPayouts =>
        const OrgWalletPayoutsPage(embedded: true),
      ProfileSectionId.studentProgress => const ProgressHubPage(embedded: true),
      ProfileSectionId.helpSupport => const HelpSupportPage(embedded: true),
    };
  }
}
