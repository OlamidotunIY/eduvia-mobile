import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_header_bar.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_tab_bar.dart';
import 'package:flutter/material.dart';

/// Displays one of the 4 grouped Organization Settings domains with live active
/// academy metadata, segmented inner sub-tabs, and zero-static-data empty states.
class ProfileOrganizationSectionView extends StatefulWidget {
  const ProfileOrganizationSectionView({
    super.key,
    required this.sectionId,
    required this.user,
  });

  final ProfileSectionId sectionId;
  final User user;

  @override
  State<ProfileOrganizationSectionView> createState() =>
      _ProfileOrganizationSectionViewState();
}

class _ProfileOrganizationSectionViewState
    extends State<ProfileOrganizationSectionView> {
  final Map<ProfileSectionId, String> _selectedSubTabByDomain = {};

  @override
  Widget build(BuildContext context) {
    final descriptor = describeProfileSection(
      widget.sectionId,
      user: widget.user,
    );
    final subTabs = descriptor.subTabs;
    final activeSubTabId =
        _selectedSubTabByDomain[widget.sectionId] ??
        (subTabs.isNotEmpty ? subTabs.first.id : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ActiveAcademySummaryCard(user: widget.user),
        if (subTabs.isNotEmpty) ...[
          const SizedBox(height: 18),
          ProfileSubTabBar(
            tabs: subTabs,
            selectedId: activeSubTabId,
            onSelected: (tabId) => setState(
              () => _selectedSubTabByDomain[widget.sectionId] = tabId,
            ),
          ),
        ],
        const SizedBox(height: 28),
        _buildSubTabEmptyState(widget.sectionId, activeSubTabId),
      ],
    );
  }

  Widget _buildSubTabEmptyState(ProfileSectionId sectionId, String subTabId) {
    final (icon, title, description) = switch ((sectionId, subTabId)) {
      (ProfileSectionId.orgIdentityMarketplace, 'identity') => (
          Icons.badge_outlined,
          'Academy profile not loaded',
          'Organization name, description, logo, showcase banner, FAQs, and public contact info will edit here.',
        ),
      (ProfileSectionId.orgIdentityMarketplace, 'listing') => (
          Icons.public_outlined,
          'Marketplace listing status',
          'Toggle marketplace visibility, configure supported countries, and track publishing readiness here.',
        ),
      (ProfileSectionId.orgIdentityMarketplace, 'subjects') => (
          Icons.subject_rounded,
          'Subjects & teacher hiring',
          'Manage academy subjects, open or pause teacher recruitment, and select hiring subjects here.',
        ),
      (ProfileSectionId.orgTeamAdmissions, 'members') => (
          Icons.people_outline_rounded,
          'No team members loaded',
          'View active academy staff, send email invitations, update member roles, or suspend access here.',
        ),
      (ProfileSectionId.orgTeamAdmissions, 'roles') => (
          Icons.admin_panel_settings_outlined,
          'No custom roles loaded',
          'Inspect system roles and configure custom permission sets across organization modules here.',
        ),
      (ProfileSectionId.orgTeamAdmissions, 'applications') => (
          Icons.how_to_reg_outlined,
          'No teacher applications loaded',
          'Review incoming educator applications, assign approved subjects and roles, or decline with feedback.',
        ),
      (ProfileSectionId.orgTeamAdmissions, 'parents') => (
          Icons.mark_email_read_outlined,
          'No parent directory loaded',
          'Browse enrolled families and create, resend, or revoke direct parent tuition invitations here.',
        ),
      (ProfileSectionId.orgPoliciesAi, 'policy') => (
          Icons.rule_outlined,
          'Booking & lesson policy',
          'Configure minimum booking notice, cancellation windows, no-show handling, and report deadlines here.',
        ),
      (ProfileSectionId.orgPoliciesAi, 'availability') => (
          Icons.calendar_today_outlined,
          'No teaching schedule configured',
          'Set your recurring weekly teaching slots and date exceptions for this organization.',
        ),
      (ProfileSectionId.orgPoliciesAi, 'ai') => (
          Icons.smart_toy_outlined,
          'AI assistant & delegation',
          'Choose AI tone, voice output, and approval modes across scheduling, enrollment, and reporting.',
        ),
      (ProfileSectionId.orgPoliciesAi, 'knowledge') => (
          Icons.library_books_outlined,
          'No knowledge documents loaded',
          'Upload organization policies and curriculum guides grounded for your AI assistant here.',
        ),
      (ProfileSectionId.orgPlanWallet, 'plan') => (
          Icons.workspace_premium_outlined,
          'Subscription plan & AI quota',
          'View your academy tier, manage auto-renewal or Stripe Billing Portal, and monitor AI token balance.',
        ),
      (ProfileSectionId.orgPlanWallet, 'tuition_plans') => (
          Icons.sell_outlined,
          'No tuition plans loaded',
          'Create recurring parent tuition plans, group/1:1 upgrades, and promotional discount codes here.',
        ),
      (ProfileSectionId.orgPlanWallet, 'wallet') => (
          Icons.account_balance_outlined,
          'Tuition wallet & payouts',
          'Connect Stripe or payout accounts, inspect escrow holds, and submit withdrawal requests here.',
        ),
      (ProfileSectionId.orgPlanWallet, 'invoices') => (
          Icons.receipt_outlined,
          'No invoices or refunds loaded',
          'Inspect platform invoices, payment transactions, and parent refund requests for this academy.',
        ),
      _ => (
          Icons.apartment_rounded,
          'Organization settings',
          'Settings for your active academy will appear here once connected.',
        ),
    };

    return EduviaEmptyState(
      icon: icon,
      title: title,
      description: description,
    );
  }
}

class _ActiveAcademySummaryCard extends StatelessWidget {
  const _ActiveAcademySummaryCard({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final orgName = user.activeOrganizationName;
    final roleLabel = user.activeOrganizationRoleName ?? user.activeOrganizationRole;
    final activeOrg = user.organizations
        .where((o) => o.id == user.activeOrganizationId)
        .firstOrNull;

    return EduviaCard(
      borderless: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: pallet.accent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.apartment_rounded,
              size: 20,
              color: pallet.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (orgName != null && orgName.isNotEmpty)
                      ? orgName
                      : 'Active organization',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (roleLabel != null && roleLabel.isNotEmpty)
                      EduviaBadge(
                        label: roleLabel,
                        variant: EduviaBadgeVariant.primarySoft,
                        compact: true,
                      ),
                    if (activeOrg != null)
                      EduviaBadge(
                        label: '${activeOrg.memberCount} members',
                        variant: EduviaBadgeVariant.secondary,
                        compact: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (user.organizations.length > 1)
            TextButton(
              onPressed: () => showOrganizationSwitcherSheet(context, user),
              child: const Text('Switch'),
            ),
        ],
      ),
    );
  }
}
