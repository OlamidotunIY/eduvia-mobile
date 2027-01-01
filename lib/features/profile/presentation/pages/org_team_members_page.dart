/// Purpose: Dedicated Team & Members page mirroring Web team-members.page.tsx.
/// Responsibilities: Displays org KPI strip, searchable EduviaDataTable of staff members, and Invite Member sheet (POST /organizations/:orgId/invitations).
/// Non-responsibilities: Does not manage roles matrix, teacher applications, or parents.
/// Collaborators: OrgAdminRemoteDataSource, EduviaDataTable, showEduviaDraggableSheet, ProfileSubPageScaffold.
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/index.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_draggable_sheet.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_page_header_row.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/org_admin_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _invitableRoles = <(String, String)>[
  ('Teacher', 'Teacher'),
  ('AcademicCoordinator', 'Academic Coordinator'),
  ('OrgAdmin', 'Organization Admin'),
];

class OrgTeamMembersPage extends StatefulWidget {
  const OrgTeamMembersPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgTeamMembersPage> createState() => _OrgTeamMembersPageState();
}

class _OrgTeamMembersPageState extends State<OrgTeamMembersPage> {
  final _remote = OrgAdminRemoteDataSource(sl<ApiClient>());
  final _searchCtrl = TextEditingController();
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  String _query = '';
  List<Map<String, dynamic>> _members = const [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userState = context.read<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    if (orgId != null && orgId.isNotEmpty && orgId != _loadedOrgId) {
      _loadedOrgId = orgId;
      _load(orgId);
    }
  }

  Future<void> _load(String orgId) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _remote.listMembers(orgId);
      if (!mounted) return;
      setState(() {
        _members = list;
        _loading = false;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load team members.';
        _loading = false;
      });
    }
  }

  Future<void> _openInviteSheet(String orgId) async {
    final sent = await showEduviaDraggableSheet<bool>(
      context: context,
      initialChildSize: 0.62,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      builder: (_, scrollCtrl) => _InviteMemberSheet(
        orgId: orgId,
        remote: _remote,
        scrollController: scrollCtrl,
      ),
    );
    if (sent == true && mounted) {
      showSnackBar(context, 'Team invitation sent.');
      _load(orgId);
    }
  }

  String _memberName(Map<String, dynamic> m) {
    final full = (m['fullName'] ?? '').toString().trim();
    if (full.isNotEmpty) return full;
    final first = (m['firstName'] ?? '').toString().trim();
    final last = (m['lastName'] ?? '').toString().trim();
    final combined = '$first $last'.trim();
    return combined.isNotEmpty ? combined : (m['email']?.toString() ?? 'Member');
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final canManage = context.watchRbac().canManage(AppFeature.orgMembers);

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _members
        : _members.where((m) {
            return _memberName(m).toLowerCase().contains(q) ||
                (m['email']?.toString().toLowerCase().contains(q) ?? false) ||
                (m['role']?.toString().toLowerCase().contains(q) ?? false);
          }).toList(growable: false);

    final activeCount =
        _members.where((m) => m['status']?.toString() == 'active').length;
    final invitedCount = _members
        .where((m) =>
            m['status']?.toString() == 'invited' ||
            m['status']?.toString() == 'pending')
        .length;

    final columns = <EduviaDataTableColumn<Map<String, dynamic>>>[
      EduviaDataTableColumn<Map<String, dynamic>>(
        id: 'member',
        label: 'Member',
        minWidth: 200,
        flex: 3,
        canHide: false,
        cellBuilder: (_, m) {
          final name = _memberName(m);
          final email = m['email']?.toString() ?? '';
          return Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: pallet.primary.withValues(alpha: 0.14),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'M',
                  style: textTheme.labelSmall?.copyWith(
                    color: pallet.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: pallet.mutedForeground,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      EduviaDataTableColumn<Map<String, dynamic>>(
        id: 'role',
        label: 'Role',
        minWidth: 130,
        flex: 2,
        cellBuilder: (_, m) => EduviaBadge(
          label: (m['roleName'] ?? m['role'] ?? 'Member').toString(),
          variant: EduviaBadgeVariant.secondary,
          compact: true,
        ),
      ),
      EduviaDataTableColumn<Map<String, dynamic>>(
        id: 'status',
        label: 'Status',
        minWidth: 95,
        flex: 1,
        cellBuilder: (_, m) {
          final status = (m['status'] ?? 'active').toString();
          return EduviaBadge(
            label: status,
            variant: status == 'active'
                ? EduviaBadgeVariant.primarySoft
                : EduviaBadgeVariant.outline,
            compact: true,
          );
        },
      ),
    ];

    return ProfileSubPageScaffold(
      title: 'Team & members',
      subtitle: 'Manage active staff and send team invitations',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: LucideIcons.users,
              title: 'No organization selected',
              description: 'Select an organization to manage team members.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load team members',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        EduviaPageHeaderRow(
                          leading: Text(
                            '${_members.length} team ${_members.length == 1 ? 'member' : 'members'}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          trailing: canManage
                              ? FilledButton.icon(
                                  onPressed: () => _openInviteSheet(orgId),
                                  icon: const Icon(LucideIcons.userPlus, size: 15),
                                  label: const Text('Add member'),
                                )
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _TeamKpiTile(
                                label: 'Total',
                                value: '${_members.length}',
                                icon: LucideIcons.users,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TeamKpiTile(
                                label: 'Active',
                                value: '$activeCount',
                                icon: LucideIcons.userCheck,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TeamKpiTile(
                                label: 'Pending',
                                value: '$invitedCount',
                                icon: LucideIcons.mail,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        EduviaDataTable<Map<String, dynamic>>(
                          columns: columns,
                          items: filtered,
                          searchController: _searchCtrl,
                          searchQuery: _query,
                          searchPlaceholder: 'Search members...',
                          onSearchChanged: (v) => setState(() => _query = v),
                          emptyIcon: LucideIcons.users,
                          emptyTitle: 'No team members yet',
                          emptyDescription:
                              'Invite teachers, coordinators, or admins to collaborate.',
                        ),
                      ],
                    ),
    );
  }
}

class _TeamKpiTile extends StatelessWidget {
  const _TeamKpiTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return EduviaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              Icon(icon, size: 14, color: pallet.primary),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _InviteMemberSheet extends StatefulWidget {
  const _InviteMemberSheet({
    required this.orgId,
    required this.remote,
    required this.scrollController,
  });

  final String orgId;
  final OrgAdminRemoteDataSource remote;
  final ScrollController scrollController;

  @override
  State<_InviteMemberSheet> createState() => _InviteMemberSheetState();
}

class _InviteMemberSheetState extends State<_InviteMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  String _role = 'Teacher';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.remote.inviteMember(
        orgId: widget.orgId,
        inviteeEmail: _emailCtrl.text,
        role: _role,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Unable to send invitation right now.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            'Invite team member',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Send an email invitation to join your organization.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email address *',
              hintText: 'teacher@example.com',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            validator: (v) {
              final value = v?.trim() ?? '';
              if (value.isEmpty || !value.contains('@')) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: InputDecoration(
              labelText: 'Role',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            items: _invitableRoles
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item.$1,
                    child: Text(item.$2),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _role = v);
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.send, size: 15),
            label: Text(_submitting ? 'Sending...' : 'Send invitation'),
          ),
        ],
      ),
    );
  }
}
