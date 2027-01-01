/// Purpose: Dedicated Parents & Invites page mirroring Web org-parents.page.tsx.
/// Responsibilities: Shows linked parents & children directory, pending/sent invitations with resend/revoke actions, and Invite Parent button with classroom picker.
/// Non-responsibilities: Does not manage staff members, roles, or teacher applications.
/// Collaborators: OrgAdminRemoteDataSource, ClassroomsRemoteDataSource, showInviteParentSheet, ProfileSubPageScaffold.
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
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
import 'package:eduvia_mobile/features/classrooms/data/datasources/classrooms_remote_data_source.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_detail/classroom_learner_sheets.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/org_admin_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OrgParentsInvitesPage extends StatefulWidget {
  const OrgParentsInvitesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgParentsInvitesPage> createState() => _OrgParentsInvitesPageState();
}

class _OrgParentsInvitesPageState extends State<OrgParentsInvitesPage> {
  final _remote = OrgAdminRemoteDataSource(sl<ApiClient>());
  final _classroomsRemote = sl<ClassroomsRemoteDataSource>();
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  int _tabIndex = 0;
  String? _busyInviteId;
  List<Map<String, dynamic>> _parents = const [];
  List<Map<String, dynamic>> _invitations = const [];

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
      final results = await Future.wait([
        _remote.listParents(orgId),
        _remote.listParentInvitations(orgId),
      ]);
      if (!mounted) return;
      setState(() {
        _parents = results[0];
        _invitations = results[1];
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
        _error = 'Unable to load parents and invitations.';
        _loading = false;
      });
    }
  }

  Future<void> _openInviteParentFlow(String orgId) async {
    try {
      final classrooms = await _classroomsRemote.listClassrooms(
        organizationId: orgId,
      );
      if (!mounted) return;
      if (classrooms.isEmpty) {
        showSnackBar(
          context,
          'Create a classroom first before inviting a parent.',
        );
        return;
      }
      final selected = classrooms.length == 1
          ? classrooms.first
          : await showModalBottomSheet(
              context: context,
              showDragHandle: true,
              builder: (ctx) => ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Select classroom for invitation',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  for (final c in classrooms)
                    ListTile(
                      leading: const Icon(LucideIcons.school, size: 18),
                      title: Text(c.name),
                      onTap: () => Navigator.of(ctx).pop(c),
                    ),
                ],
              ),
            );
      if (selected == null || !mounted) return;
      final sent = await showInviteParentSheet(
        context: context,
        organizationId: orgId,
        classroomId: selected.id,
        classroomName: selected.name,
      );
      if (sent && mounted) {
        showSnackBar(context, 'Parent invitation sent.');
        _load(orgId);
      }
    } on ServerException catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message);
    }
  }

  Future<void> _resend(String orgId, String inviteId) async {
    setState(() => _busyInviteId = inviteId);
    try {
      await _remote.resendParentInvitation(
        orgId: orgId,
        invitationId: inviteId,
      );
      if (!mounted) return;
      showSnackBar(context, 'Invitation resent.');
      _load(orgId);
    } on ServerException catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message);
    } finally {
      if (mounted) setState(() => _busyInviteId = null);
    }
  }

  Future<void> _revoke(String orgId, String inviteId) async {
    setState(() => _busyInviteId = inviteId);
    try {
      await _remote.revokeParentInvitation(
        orgId: orgId,
        invitationId: inviteId,
      );
      if (!mounted) return;
      showSnackBar(context, 'Invitation revoked.');
      _load(orgId);
    } on ServerException catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message);
    } finally {
      if (mounted) setState(() => _busyInviteId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final canManage = context.watchRbac().canManage(AppFeature.orgParents);

    return ProfileSubPageScaffold(
      title: 'Parents & invites',
      subtitle: 'Enrolled families and direct parent enrollment links',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: LucideIcons.heartHandshake,
              title: 'No organization selected',
              description: 'Select an organization to manage parents.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load parents',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        EduviaPageHeaderRow(
                          leading: Text(
                            '${_parents.length} families · ${_invitations.length} invites',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                          trailing: canManage
                              ? FilledButton.icon(
                                  onPressed: () => _openInviteParentFlow(orgId),
                                  icon: const Icon(LucideIcons.mailPlus, size: 15),
                                  label: const Text('Invite parent'),
                                )
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: Center(
                                  child: Text('Parents (${_parents.length})'),
                                ),
                                selected: _tabIndex == 0,
                                onSelected: (_) => setState(() => _tabIndex = 0),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: Center(
                                  child: Text(
                                    'Invitations (${_invitations.length})',
                                  ),
                                ),
                                selected: _tabIndex == 1,
                                onSelected: (_) => setState(() => _tabIndex = 1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_tabIndex == 0)
                          _buildParentsList(pallet, textTheme)
                        else
                          _buildInvitationsList(
                            orgId,
                            canManage,
                            pallet,
                            textTheme,
                          ),
                      ],
                    ),
    );
  }

  Widget _buildParentsList(AppPallet pallet, TextTheme textTheme) {
    if (_parents.isEmpty) {
      return const EduviaEmptyState(
        icon: LucideIcons.heartHandshake,
        title: 'No families enrolled yet',
        description:
            'Send a parent invitation to enroll learners into your classrooms.',
      );
    }
    return Column(
      children: [
        for (final p in _parents) ...[
          EduviaCard(
            padding: const EdgeInsets.all(16),
            child: Builder(
              builder: (_) {
                final name = (p['fullName'] ??
                        '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim())
                    .toString();
                final email = (p['email'] ?? '').toString();
                final children = (p['children'] as List? ?? const [])
                    .whereType<Map>()
                    .toList(growable: false);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              pallet.primary.withValues(alpha: 0.14),
                          child: Text(
                            (name.isNotEmpty
                                    ? name[0]
                                    : email.isNotEmpty
                                        ? email[0]
                                        : 'P')
                                .toUpperCase(),
                            style: textTheme.labelMedium?.copyWith(
                              color: pallet.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isNotEmpty ? name : email,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (email.isNotEmpty)
                                Text(
                                  email,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        EduviaBadge(
                          label: children.isEmpty
                              ? 'No children linked'
                              : '${children.length} ${children.length == 1 ? 'child' : 'children'}',
                          variant: children.isEmpty
                              ? EduviaBadgeVariant.outline
                              : EduviaBadgeVariant.primarySoft,
                          compact: true,
                        ),
                      ],
                    ),
                    if (children.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: children.map((c) {
                          final childName = (c['fullName'] ??
                                  '${c['firstName'] ?? ''} ${c['lastName'] ?? ''}'
                                      .trim())
                              .toString();
                          return EduviaBadge(
                            label: childName.isNotEmpty ? childName : 'Child',
                            variant: EduviaBadgeVariant.secondary,
                            compact: true,
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildInvitationsList(
    String orgId,
    bool canManage,
    AppPallet pallet,
    TextTheme textTheme,
  ) {
    if (_invitations.isEmpty) {
      return const EduviaEmptyState(
        icon: LucideIcons.mail,
        title: 'No parent invitations sent',
        description: 'Tap Invite parent above to send a tuition enrollment link.',
      );
    }
    return Column(
      children: [
        for (final inv in _invitations) ...[
          EduviaCard(
            padding: const EdgeInsets.all(16),
            child: Builder(
              builder: (_) {
                final id = (inv['id'] ?? '').toString();
                final email = (inv['inviteeEmail'] ?? '').toString();
                final hint = (inv['studentNameHint'] ?? '').toString();
                final status =
                    (inv['status'] ?? 'pending').toString().toLowerCase();
                final isPending = status == 'pending';
                final isBusy = _busyInviteId == id;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                email,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (hint.isNotEmpty)
                                Text(
                                  'Student: $hint',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        EduviaBadge(
                          label: status,
                          variant: status == 'accepted'
                              ? EduviaBadgeVariant.primarySoft
                              : isPending
                                  ? EduviaBadgeVariant.secondary
                                  : EduviaBadgeVariant.outline,
                          compact: true,
                        ),
                      ],
                    ),
                    if (canManage && isPending) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed:
                                  isBusy ? null : () => _revoke(orgId, id),
                              child: const Text('Revoke'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed:
                                  isBusy ? null : () => _resend(orgId, id),
                              child: const Text('Resend'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
