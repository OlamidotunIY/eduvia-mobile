/// Purpose: Dedicated Roles & Permissions page mirroring Web roles-permissions.page.tsx.
/// Responsibilities: Loads organization roles and permission catalog and presents each role with expandable permission badges.
/// Non-responsibilities: Does not assign members or review teacher applications.
/// Collaborators: OrgAdminRemoteDataSource, EduviaCard, EduviaBadge, ProfileSubPageScaffold.
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/org_admin_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OrgRolesPermissionsPage extends StatefulWidget {
  const OrgRolesPermissionsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgRolesPermissionsPage> createState() =>
      _OrgRolesPermissionsPageState();
}

class _OrgRolesPermissionsPageState extends State<OrgRolesPermissionsPage> {
  final _remote = OrgAdminRemoteDataSource(sl<ApiClient>());
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _roles = const [];
  List<Map<String, dynamic>> _permissions = const [];
  String? _expandedRoleId;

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
        _remote.listRoles(orgId),
        _remote.listPermissions(orgId),
      ]);
      if (!mounted) return;
      final roles = results[0];
      setState(() {
        _roles = roles;
        _permissions = results[1];
        _expandedRoleId = roles.isNotEmpty ? roles.first['id']?.toString() : null;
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
        _error = 'Unable to load roles and permissions.';
        _loading = false;
      });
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

    final permLabelByKey = <String, String>{};
    for (final p in _permissions) {
      final key = (p['key'] ?? p['name'] ?? p['id'] ?? '').toString();
      final label = (p['label'] ?? p['description'] ?? key).toString();
      if (key.isNotEmpty) permLabelByKey[key] = label;
    }

    return ProfileSubPageScaffold(
      title: 'Roles & permissions',
      subtitle: 'Inspect system roles and access scopes across your academy',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: LucideIcons.shieldCheck,
              title: 'No organization selected',
              description: 'Select an organization to inspect roles.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load roles',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : _roles.isEmpty
                      ? const EduviaEmptyState(
                          icon: LucideIcons.shieldCheck,
                          title: 'No roles found',
                          description:
                              'Organization roles will appear here once provisioned.',
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${_roles.length} roles · ${_permissions.length} permissions',
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final role in _roles) ...[
                              _buildRoleCard(
                                context,
                                role,
                                permLabelByKey,
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context,
    Map<String, dynamic> role,
    Map<String, String> permLabelByKey,
  ) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final id = (role['id'] ?? role['name'] ?? '').toString();
    final name = (role['name'] ?? role['key'] ?? 'Role').toString();
    final desc = (role['description'] ?? '').toString();
    final isSystem = role['isSystem'] == true;
    final rawPerms = role['permissions'] as List? ?? const [];
    final perms = rawPerms
        .map((p) => p is Map ? (p['key'] ?? p['name'] ?? '').toString() : p.toString())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    final expanded = _expandedRoleId == id;

    return EduviaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _expandedRoleId = expanded ? null : id),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: pallet.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      LucideIcons.shieldCheck,
                      size: 18,
                      color: pallet.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            EduviaBadge(
                              label: isSystem ? 'System' : 'Custom',
                              variant: isSystem
                                  ? EduviaBadgeVariant.secondary
                                  : EduviaBadgeVariant.primarySoft,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          desc.isNotEmpty
                              ? desc
                              : '${perms.length} granted permissions',
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 18,
                    color: pallet.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(height: 1, color: pallet.border),
            Padding(
              padding: const EdgeInsets.all(16),
              child: perms.isEmpty
                  ? Text(
                      'No explicit permissions attached.',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    )
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: perms
                          .map(
                            (p) => EduviaBadge(
                              label: permLabelByKey[p] ?? p,
                              variant: EduviaBadgeVariant.outline,
                              compact: true,
                            ),
                          )
                          .toList(growable: false),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
