/// Purpose: Dedicated Teacher Applications review page mirroring Web applications.page.tsx.
/// Responsibilities: Shows KPI strip, status filters, application cards, and Approve / Decline actions for reviewers.
/// Non-responsibilities: Does not manage staff members, roles, or parents.
/// Collaborators: OrgAdminRemoteDataSource, EduviaCard, EduviaBadge, ProfileSubPageScaffold.
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/org_admin_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OrgApplicationsPage extends StatefulWidget {
  const OrgApplicationsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgApplicationsPage> createState() => _OrgApplicationsPageState();
}

class _OrgApplicationsPageState extends State<OrgApplicationsPage> {
  final _remote = OrgAdminRemoteDataSource(sl<ApiClient>());
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  String _statusFilter = 'all';
  String? _busyId;
  List<Map<String, dynamic>> _applications = const [];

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
      final list = await _remote.listApplications(orgId);
      if (!mounted) return;
      setState(() {
        _applications = list;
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
        _error = 'Unable to load applications.';
        _loading = false;
      });
    }
  }

  Future<void> _approve(String orgId, String id) async {
    setState(() => _busyId = id);
    try {
      await _remote.approveApplication(
        orgId: orgId,
        applicationId: id,
        role: 'Teacher',
      );
      if (!mounted) return;
      showSnackBar(context, 'Application approved.');
      _load(orgId);
    } on ServerException catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(String orgId, String id) async {
    final reasonCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline application'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _busyId = id);
    try {
      await _remote.rejectApplication(
        orgId: orgId,
        applicationId: id,
        reason: reasonCtrl.text,
      );
      if (!mounted) return;
      showSnackBar(context, 'Application declined.');
      _load(orgId);
    } on ServerException catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message);
    } finally {
      reasonCtrl.dispose();
      if (mounted) setState(() => _busyId = null);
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
    final canManage = context.watchRbac().canManage(AppFeature.orgApplications);

    final pending = _applications
        .where((a) => (a['status'] ?? '').toString().toLowerCase() == 'pending')
        .length;
    final approved = _applications
        .where((a) => (a['status'] ?? '').toString().toLowerCase() == 'approved')
        .length;
    final rejected = _applications
        .where((a) => (a['status'] ?? '').toString().toLowerCase() == 'rejected')
        .length;

    final filtered = _statusFilter == 'all'
        ? _applications
        : _applications
            .where((a) =>
                (a['status'] ?? '').toString().toLowerCase() == _statusFilter)
            .toList(growable: false);

    return ProfileSubPageScaffold(
      title: 'Applications',
      subtitle: 'Review incoming educator applications',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: LucideIcons.fileCheck,
              title: 'No organization selected',
              description: 'Select an organization to review applications.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load applications',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _AppKpi(label: 'Pending', value: '$pending'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child:
                                  _AppKpi(label: 'Approved', value: '$approved'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child:
                                  _AppKpi(label: 'Declined', value: '$rejected'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ['all', 'pending', 'approved', 'rejected']
                              .map(
                                (status) => ChoiceChip(
                                  label: Text(
                                    '${status[0].toUpperCase()}${status.substring(1)}',
                                  ),
                                  selected: _statusFilter == status,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = status),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                        if (filtered.isEmpty)
                          const EduviaEmptyState(
                            icon: LucideIcons.fileCheck,
                            title: 'No applications found',
                            description:
                                'Educator applications matching this filter will appear here.',
                          )
                        else
                          for (final app in filtered) ...[
                            _buildApplicationCard(
                              context,
                              orgId,
                              app,
                              canManage,
                              pallet,
                              textTheme,
                            ),
                            const SizedBox(height: 12),
                          ],
                      ],
                    ),
    );
  }

  Widget _buildApplicationCard(
    BuildContext context,
    String orgId,
    Map<String, dynamic> app,
    bool canManage,
    AppPallet pallet,
    TextTheme textTheme,
  ) {
    final id = (app['id'] ?? '').toString();
    final name = (app['applicantName'] ??
            '${app['firstName'] ?? ''} ${app['lastName'] ?? ''}'.trim())
        .toString();
    final email = (app['applicantEmail'] ?? app['email'] ?? '').toString();
    final status = (app['status'] ?? 'pending').toString().toLowerCase();
    final subjects = (app['subjects'] as List? ?? const [])
        .map((s) => s.toString())
        .toList(growable: false);
    final bio = (app['coverLetter'] ?? app['message'] ?? '').toString();
    final isBusy = _busyId == id;

    return EduviaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: pallet.primary.withValues(alpha: 0.14),
                child: Text(
                  (name.isNotEmpty ? name[0] : email.isNotEmpty ? email[0] : 'A')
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
                label: status,
                variant: status == 'approved'
                    ? EduviaBadgeVariant.primarySoft
                    : status == 'rejected'
                        ? EduviaBadgeVariant.outline
                        : EduviaBadgeVariant.secondary,
                compact: true,
              ),
            ],
          ),
          if (subjects.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: subjects
                  .map(
                    (s) => EduviaBadge(
                      label: s,
                      variant: EduviaBadgeVariant.outline,
                      compact: true,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (bio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              bio,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          ],
          if (canManage && status == 'pending') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isBusy ? null : () => _reject(orgId, id),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: isBusy ? null : () => _approve(orgId, id),
                    child: isBusy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AppKpi extends StatelessWidget {
  const _AppKpi({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return EduviaCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
