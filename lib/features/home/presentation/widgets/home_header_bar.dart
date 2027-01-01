import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/data/countries.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_notifications_sheet.dart';
import 'package:eduvia_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

const int _kMaxVisibleOrganizations = 3;

String _orgInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'OR';
  if (parts.length == 1) {
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
}

String _stripHtmlTags(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '';
  return raw
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'&nbsp;'), ' ')
      .replaceAll(RegExp(r'&amp;'), '&')
      .replaceAll(RegExp(r'&lt;'), '<')
      .replaceAll(RegExp(r'&gt;'), '>')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _formatRoleLabel(String? role) {
  if (role == null || role.trim().isEmpty) return 'Member';
  final normalized = role.trim();
  return switch (normalized) {
    'OrgOwner' => 'Owner',
    'OrgAdmin' => 'Admin',
    'AcademicCoordinator' => 'Academic Coordinator',
    'LeadTeacher' => 'Lead Teacher',
    'TeachingAssistant' => 'Teaching Assistant',
    'parent' => 'Parent',
    'teacher' => 'Teacher',
    'student' => 'Student',
    'admin' => 'Admin',
    _ => normalized[0].toUpperCase() + normalized.substring(1),
  };
}

CountryOption? _findCountry(String? code) {
  if (code == null || code.trim().isEmpty) return null;
  final upper = code.trim().toUpperCase();
  for (final option in kCountryOptions) {
    if (option.code.toUpperCase() == upper) return option;
  }
  return null;
}

class _OrgPublicProfile {
  const _OrgPublicProfile({
    this.logoUrl,
    this.description,
    this.country,
    this.timezone,
    this.status,
    this.publicContactEmail,
    this.contactEmail,
    this.marketplaceListed = false,
    this.acceptingTeachers = false,
  });

  final String? logoUrl;
  final String? description;
  final String? country;
  final String? timezone;
  final String? status;
  final String? publicContactEmail;
  final String? contactEmail;
  final bool marketplaceListed;
  final bool acceptingTeachers;

  factory _OrgPublicProfile.fromJson(Map<String, dynamic> json) {
    return _OrgPublicProfile(
      logoUrl: json['logoUrl'] as String?,
      description: json['description'] as String?,
      country: json['country'] as String?,
      timezone: json['timezone'] as String?,
      status: json['status'] as String?,
      publicContactEmail: json['publicContactEmail'] as String?,
      contactEmail: json['contactEmail'] as String?,
      marketplaceListed: json['marketplaceListed'] == true,
      acceptingTeachers: json['acceptingTeachers'] == true,
    );
  }
}

/// Top header bar for [HomePage] showing an address-bar-style organization
/// dropdown selector and the notification bell action.
class HomeHeaderBar extends StatelessWidget {
  const HomeHeaderBar({
    super.key,
    required this.user,
    this.lessons = const [],
    this.notifications = const [],
    this.unreadCount = 0,
    this.onMarkAllRead,
    this.onMarkOneRead,
  });

  final User user;
  final List<Lesson> lessons;
  final List<AppNotification> notifications;
  final int unreadCount;
  final VoidCallback? onMarkAllRead;
  final ValueChanged<String>? onMarkOneRead;

  @override
  Widget build(BuildContext context) {
    final fallbackRole = switch (user.role) {
      UserRole.teacher => 'Teacher',
      UserRole.student => 'Student',
      UserRole.parent => 'Parent',
      UserRole.admin => 'Admin',
      UserRole.pending => 'Member',
    };
    final orgName = user.activeOrganizationName;
    final orgSlug = user.activeOrganizationSlug;
    final roleLabel = _formatRoleLabel(
      user.activeOrganizationRoleName ?? user.activeOrganizationRole ?? fallbackRole,
    );

    return EduviaHeader(
      leading: _OrganizationAddressBar(
        organizationName: (orgName != null && orgName.isNotEmpty)
            ? orgName
            : 'Select organization',
        organizationSlug: orgSlug,
        roleLabel: roleLabel,
        hasMultiple: user.organizations.length > 1,
        onTap: () => showOrganizationSwitcherSheet(context, user),
      ),
      actions: [
        EduviaHeaderIconAction(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          showDot: unreadCount > 0,
          badgeCount: unreadCount,
          onPressed: () => showHomeNotificationsSheet(
            context,
            user: user,
            notifications: notifications,
            unreadCount: unreadCount,
            onMarkAllRead: onMarkAllRead,
            onMarkOneRead: onMarkOneRead,
          ),
        ),
      ],
    );
  }
}

/// Address-bar-style organization switcher trigger shown in the Home header.
class _OrganizationAddressBar extends StatelessWidget {
  const _OrganizationAddressBar({
    required this.organizationName,
    this.organizationSlug,
    required this.roleLabel,
    required this.hasMultiple,
    required this.onTap,
  });

  final String organizationName;
  final String? organizationSlug;
  final String roleLabel;
  final bool hasMultiple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final metaLine = (organizationSlug != null && organizationSlug!.isNotEmpty)
        ? '$roleLabel · @$organizationSlug'
        : roleLabel;

    return Semantics(
      button: true,
      label: 'Active organization: $organizationName. Tap to view details or switch organization.',
      child: Material(
        color: pallet.muted.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 7, 12, 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: pallet.border.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: pallet.primary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.apartment_rounded,
                    size: 18,
                    color: pallet.primaryForeground,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        organizationName,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        metaLine,
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.mutedForeground,
                          fontSize: 11.5,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  hasMultiple
                      ? Icons.unfold_more_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: pallet.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive pill displaying the active organization & role (reused by
/// profile sub-surfaces).
class OrganizationSwitcherPill extends StatelessWidget {
  const OrganizationSwitcherPill({
    super.key,
    required this.organizationName,
    required this.roleLabel,
    required this.hasMultiple,
    required this.onTap,
  });

  final String organizationName;
  final String roleLabel;
  final bool hasMultiple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'Switch organization workspace: $organizationName',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: pallet.muted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: pallet.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '$organizationName · $roleLabel',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                hasMultiple
                    ? Icons.unfold_more_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: pallet.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the rich Organization Information & Switcher modal matching the
/// structure and details of Eduvia Web's organization dropdown.
void showOrganizationSwitcherSheet(BuildContext context, User user) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.pallet.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _OrganizationSwitcherSheetBody(
      hostContext: context,
      user: user,
    ),
  );
}

class _OrganizationSwitcherSheetBody extends StatefulWidget {
  const _OrganizationSwitcherSheetBody({
    required this.hostContext,
    required this.user,
  });

  final BuildContext hostContext;
  final User user;

  @override
  State<_OrganizationSwitcherSheetBody> createState() =>
      _OrganizationSwitcherSheetBodyState();
}

class _OrganizationSwitcherSheetBodyState
    extends State<_OrganizationSwitcherSheetBody> {
  _OrgPublicProfile? _profile;
  bool _loadingProfile = false;
  bool _showAllOrgs = false;
  String? _switchingOrgId;
  String? _switchError;

  OrganizationMembership? get _activeOrg {
    final orgs = widget.user.organizations;
    final activeId = widget.user.activeOrganizationId;
    if (activeId != null) {
      for (final org in orgs) {
        if (org.id == activeId) return org;
      }
    }
    return orgs.isNotEmpty ? orgs.first : null;
  }

  List<OrganizationMembership> get _orderedOrganizations {
    final orgs = widget.user.organizations;
    final active = _activeOrg;
    if (active == null) return orgs;
    final activeIndex = orgs.indexWhere((org) => org.id == active.id);
    if (activeIndex <= 0) return orgs;
    return [
      orgs[activeIndex],
      ...orgs.sublist(0, activeIndex),
      ...orgs.sublist(activeIndex + 1),
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadPublicProfile();
  }

  Future<void> _loadPublicProfile() async {
    final slug = widget.user.activeOrganizationSlug ?? _activeOrg?.slug;
    if (slug == null || slug.trim().isEmpty || !sl.isRegistered<ApiClient>()) {
      return;
    }
    setState(() => _loadingProfile = true);
    try {
      final response = await sl<ApiClient>()
          .dio
          .get<Map<String, dynamic>>('/organizations/${Uri.encodeComponent(slug)}');
      final data = response.data;
      if (mounted && data != null) {
        setState(() {
          _profile = _OrgPublicProfile.fromJson(data);
          _loadingProfile = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _loadingProfile = false);
      }
    }
  }

  Future<void> _selectOrg(String organizationId) async {
    if (organizationId == widget.user.activeOrganizationId) {
      Navigator.of(context).pop();
      return;
    }
    if (!sl.isRegistered<SelectActiveOrganization>()) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _switchingOrgId = organizationId;
      _switchError = null;
    });

    final result = await sl<SelectActiveOrganization>()(organizationId);
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _switchingOrgId = null;
          _switchError = failure.message;
        });
      },
      (updatedUser) {
        // Sync both AuthBloc and AppUserCubit so router redirects, RBAC,
        // workspace mode, and org-scoped views immediately refresh.
        final host = widget.hostContext;
        if (host.mounted) {
          try {
            host.read<AuthBloc>().add(AuthUserUpdated(updatedUser));
          } on Object {
            host.read<AppUserCubit>().setUser(updatedUser);
          }
          try {
            host.read<UserSettingsCubit>().load(force: true);
          } on Object {
            // Non-fatal if UserSettingsCubit isn't provided in tests.
          }
        } else {
          sl<AppUserCubit>().setUser(updatedUser);
        }

        Navigator.of(context).pop();
        if (host.mounted) {
          ScaffoldMessenger.of(host).showSnackBar(
            SnackBar(
              content: Text(
                'Switched to ${updatedUser.activeOrganizationName ?? 'workspace'}',
              ),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final user = widget.user;
    final activeOrg = _activeOrg;
    final orderedOrgs = _orderedOrganizations;
    final hasOverflow = orderedOrgs.length > _kMaxVisibleOrganizations;
    final visibleOrgs = _showAllOrgs
        ? orderedOrgs
        : orderedOrgs.take(_kMaxVisibleOrganizations).toList();
    final hiddenCount = orderedOrgs.length - _kMaxVisibleOrganizations;

    final orgName = user.activeOrganizationName ?? activeOrg?.name ?? 'Workspace';
    final orgSlug = user.activeOrganizationSlug ?? activeOrg?.slug ?? '';
    final roleLabel = _formatRoleLabel(
      user.activeOrganizationRoleName ?? user.activeOrganizationRole ?? activeOrg?.role,
    );
    final memberCount = activeOrg?.memberCount ?? 0;
    final planName = user.activePlanName;
    final profile = _profile;
    final description = _stripHtmlTags(profile?.description);
    final country = _findCountry(profile?.country);
    final timezoneLabel = (profile?.timezone?.isNotEmpty == true)
        ? profile!.timezone!
        : user.timezone;
    final contactEmail = (profile?.publicContactEmail?.isNotEmpty == true)
        ? profile!.publicContactEmail!
        : (profile?.contactEmail?.isNotEmpty == true)
            ? profile!.contactEmail!
            : user.email;
    final rawStatus = profile?.status;
    final statusLabel = (rawStatus != null && rawStatus.isNotEmpty)
        ? rawStatus[0].toUpperCase() + rawStatus.substring(1).replaceAll('_', ' ')
        : 'Active';

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section 1: Active Organization Information Card
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.42),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: pallet.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _OrgLogoAvatar(
                      name: orgName,
                      logoUrl: profile?.logoUrl,
                      size: 48,
                      borderRadius: 12,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            orgName,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (orgSlug.isNotEmpty) ...[
                            const SizedBox(height: 1),
                            Text(
                              '@$orgSlug',
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              EduviaBadge(
                                label: roleLabel,
                                variant: EduviaBadgeVariant.secondary,
                                compact: true,
                              ),
                              if (planName != null && planName.isNotEmpty)
                                EduviaBadge(
                                  label: '$planName plan',
                                  variant: EduviaBadgeVariant.outline,
                                  compact: true,
                                ),
                              if (profile != null)
                                _ListingStatusPill(
                                  isLive: profile.marketplaceListed,
                                )
                              else if (_loadingProfile)
                                const EduviaBadge(
                                  label: 'Loading details…',
                                  variant: EduviaBadgeVariant.outline,
                                  compact: true,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: 0.8,
                  color: pallet.border.withValues(alpha: 0.75),
                ),
                const SizedBox(height: 12),
                // 2-column metadata grid (matches web OrganizationSwitcher)
                Row(
                  children: [
                    Expanded(
                      child: _OrgMetaItem(
                        icon: Icons.people_outline_rounded,
                        text: '$memberCount ${memberCount == 1 ? 'member' : 'members'}',
                        emphasize: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: country != null
                          ? _OrgMetaItem(
                              leadingText: country.flagEmoji,
                              text: country.name,
                              emphasize: true,
                            )
                          : _OrgMetaItem(
                              icon: Icons.verified_outlined,
                              text: statusLabel,
                              emphasize: true,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _OrgMetaItem(
                        icon: Icons.public_rounded,
                        text: timezoneLabel,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OrgMetaItem(
                        icon: Icons.mail_outline_rounded,
                        text: contactEmail,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Separator between organization info and switcher list
          Divider(
            height: 1,
            thickness: 0.8,
            color: pallet.border,
          ),

          // Section 2: Available Organizations List
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_switchError != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pallet.destructiveSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _switchError!,
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.destructiveForeground,
                      ),
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Switch organization',
                          style: textTheme.labelMedium?.copyWith(
                            color: pallet.mutedForeground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (hasOverflow)
                        InkWell(
                          onTap: () => setState(() => _showAllOrgs = !_showAllOrgs),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              _showAllOrgs ? 'Show less' : '+$hiddenCount more',
                              style: textTheme.labelSmall?.copyWith(
                                color: pallet.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                if (visibleOrgs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    child: Text(
                      'No organizations joined yet.',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: visibleOrgs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (_, index) {
                        final org = visibleOrgs[index];
                        final isActive = org.id == user.activeOrganizationId;
                        final isBusy = _switchingOrgId == org.id;

                        return Material(
                          color: isActive
                              ? pallet.accent.withValues(alpha: 0.75)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _switchingOrgId != null
                                ? null
                                : () => _selectOrg(org.id),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? pallet.primary
                                          : pallet.muted,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      org.name.trim().isNotEmpty
                                          ? org.name.trim()[0].toUpperCase()
                                          : 'E',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: isActive
                                            ? pallet.primaryForeground
                                            : pallet.mutedForeground,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          org.name,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight: isActive
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${_formatRoleLabel(org.role)}${org.memberCount > 0 ? ' · ${org.memberCount} members' : ''}',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: pallet.mutedForeground,
                                            fontSize: 11.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isBusy)
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: pallet.primary,
                                      ),
                                    )
                                  else if (isActive)
                                    Icon(
                                      Icons.check_rounded,
                                      size: 20,
                                      color: pallet.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                // Section 3: Create new organization (non-parent accounts)
                if (!user.isParent) ...[
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    thickness: 0.8,
                    color: pallet.border.withValues(alpha: 0.75),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _switchingOrgId != null
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            if (widget.hostContext.mounted) {
                              widget.hostContext
                                  .push(OnboardingPaths.createOrganization);
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      side: BorderSide(color: pallet.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create new organization'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrgLogoAvatar extends StatelessWidget {
  const _OrgLogoAvatar({
    required this.name,
    this.logoUrl,
    required this.size,
    required this.borderRadius,
  });

  final String name;
  final String? logoUrl;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final hasLogo = logoUrl != null && logoUrl!.trim().isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: pallet.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: pallet.border.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasLogo
          ? Image.network(
              logoUrl!.trim(),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Text(
                _orgInitials(name),
                style: textTheme.labelLarge?.copyWith(
                  color: pallet.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : Text(
              _orgInitials(name),
              style: textTheme.labelLarge?.copyWith(
                color: pallet.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

class _ListingStatusPill extends StatelessWidget {
  const _ListingStatusPill({required this.isLive});

  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final fg = isLive ? const Color(0xFF047857) : pallet.mutedForeground;
    final bg = isLive ? const Color(0x1A10B981) : Colors.transparent;
    final border = isLive ? const Color(0x6610B981) : pallet.border;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storefront_outlined, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            isLive ? 'Marketplace live' : 'Private workspace',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrgMetaItem extends StatelessWidget {
  const _OrgMetaItem({
    this.icon,
    this.leadingText,
    required this.text,
    this.emphasize = false,
  });

  final IconData? icon;
  final String? leadingText;
  final String text;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        if (leadingText != null && leadingText!.isNotEmpty) ...[
          Text(leadingText!, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 6),
        ] else if (icon != null) ...[
          Icon(icon, size: 15, color: pallet.mutedForeground),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            text,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: emphasize ? pallet.foreground : pallet.mutedForeground,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
