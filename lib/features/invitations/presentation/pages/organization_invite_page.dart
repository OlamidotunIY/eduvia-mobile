import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/invitations/data/datasources/invitations_remote_data_source.dart';
import 'package:eduvia_mobile/features/invitations/domain/entities/invitation_entities.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OrganizationInvitePage extends StatefulWidget {
  const OrganizationInvitePage({super.key, required this.token});

  final String token;

  @override
  State<OrganizationInvitePage> createState() => _OrganizationInvitePageState();
}

class _OrganizationInvitePageState extends State<OrganizationInvitePage> {
  final _remote = sl<InvitationsRemoteDataSource>();
  OrganizationInvitePreview? _preview;
  bool _loading = true;
  bool _submitting = false;
  bool _declined = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final preview = await _remote.getOrganizationInvitePreview(widget.token);
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _declined = preview.status == 'declined';
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err.toString();
        _loading = false;
      });
    }
  }

  String get _selfRoute =>
      '/invite/organization/${Uri.encodeComponent(widget.token)}';

  Future<void> _markInviteHandled() async {
    await sl<PendingDeepLinkCoordinator>().markHandledAndClear(_selfRoute);
  }

  Future<void> _exitToHome() async {
    await _markInviteHandled();
    if (!mounted) return;
    context.go(HomePaths.home);
  }

  Future<void> _accept() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final orgId = await _remote.acceptOrganizationInvite(widget.token);
      await _markInviteHandled();
      final profileRepo = sl<ProfileRepository>();
      if (orgId.isNotEmpty) {
        await profileRepo.selectActiveOrganization(orgId);
      } else {
        await profileRepo.getCurrentUser();
      }
      final refreshed = await profileRepo.getCurrentUser();
      if (!mounted) return;
      refreshed.fold(
        (_) {},
        (user) {
          context.read<AppWorkspaceModeCubit>().switchToDashboard(user);
          context.read<AppUserCubit>().setUser(user);
          context.read<AuthBloc>().add(AuthUserUpdated(user));
        },
      );
      showSnackBar(
        context,
        'Welcome to ${_preview?.orgName ?? 'the organization'}!',
      );
      context.go(HomePaths.home);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err.toString();
        _submitting = false;
      });
    }
  }

  Future<void> _decline() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline invitation?'),
        content: Text(
          'Turn down this invitation from ${_preview?.orgName ?? 'this organization'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await _remote.declineOrganizationInvite(widget.token);
      await _markInviteHandled();
      if (!mounted) return;
      showSnackBar(context, 'Invitation declined.');
      context.go(HomePaths.home);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final preview = _preview;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            EduviaHeader(
              title: 'Academy invitation',
              subtitle: preview?.orgName,
              showBackButton: true,
              onBackPressed: _exitToHome,
            ),
            Expanded(
              child: _loading
                  ? const Loader(message: 'Loading invitation…')
                  : _error != null && preview == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: EduviaErrorState(
                          message: _error!,
                          onRetry: _load,
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - 48).clamp(
                              0,
                              double.infinity,
                            ),
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: _buildBody(
                                context,
                                pallet,
                                textTheme,
                                preview!,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppPallet pallet,
    TextTheme textTheme,
    OrganizationInvitePreview preview,
  ) {
    if (_declined) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cancel_outlined, size: 48, color: pallet.mutedForeground),
          const SizedBox(height: 14),
          Text(
            'Invitation declined',
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'You turned down the invitation from ${preview.orgName}. Contact them if you want a new link.',
            style: textTheme.bodyMedium?.copyWith(color: pallet.mutedForeground),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          EduviaButton(
            label: 'Return home',
            onPressed: _exitToHome,
          ),
        ],
      );
    }

    if (preview.status != 'pending') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline_rounded, size: 48, color: pallet.primary),
          const SizedBox(height: 14),
          Text(
            'Invitation ${preview.status}',
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'This invitation is ${preview.status} and cannot be accepted.',
            style: textTheme.bodyMedium?.copyWith(color: pallet.mutedForeground),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          EduviaButton(
            label: 'Return home',
            onPressed: _exitToHome,
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            EduviaAvatar(
              name: preview.orgName,
              size: EduviaAvatarSize.xl,
            ),
            const SizedBox(height: 14),
            const EduviaBadge(
              label: 'Team Invitation',
              variant: EduviaBadgeVariant.primarySoft,
              compact: true,
            ),
            const SizedBox(height: 10),
            Text(
              preview.orgName,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _MetaRow(label: 'Invited role', value: preview.role),
        _MetaRow(label: 'Invited email', value: preview.inviteeEmailMasked),
        if (preview.inviterName != null)
          _MetaRow(label: 'Invited by', value: preview.inviterName!),
        if (preview.subjects.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: preview.subjects
                .map(
                  (s) => EduviaBadge(
                    label: s,
                    variant: EduviaBadgeVariant.outline,
                    compact: true,
                  ),
                )
                .toList(growable: false),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
          ),
        ],
        const SizedBox(height: 28),
        EduviaButton(
          label: 'Accept invitation & join',
          loadingLabel: 'Joining academy…',
          icon: Icons.check_circle_outline_rounded,
          isLoading: _submitting,
          onPressed: _accept,
        ),
        const SizedBox(height: 12),
        EduviaButton(
          label: 'Decline invitation',
          variant: EduviaButtonVariant.outline,
          icon: Icons.close_rounded,
          isLoading: _submitting,
          onPressed: _decline,
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const Spacer(),
          Text(value, style: textTheme.labelLarge),
        ],
      ),
    );
  }
}
