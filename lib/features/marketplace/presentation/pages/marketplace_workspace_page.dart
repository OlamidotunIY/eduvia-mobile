import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/domain/usecases/select_active_organization.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Workspace / Dashboard access hub shown inside Marketplace Mode.
/// Enforces that accounts without an active organization remain locked to
/// Marketplace Mode until they create or join an organization.
class MarketplaceWorkspacePage extends StatefulWidget {
  const MarketplaceWorkspacePage({super.key});

  @override
  State<MarketplaceWorkspacePage> createState() =>
      _MarketplaceWorkspacePageState();
}

class _MarketplaceWorkspacePageState extends State<MarketplaceWorkspacePage> {
  String? _switchingOrgId;

  Future<void> _activateOrg(BuildContext context, String orgId) async {
    setState(() => _switchingOrgId = orgId);
    final result = await sl<SelectActiveOrganization>().call(orgId);
    if (!context.mounted) return;
    setState(() => _switchingOrgId = null);

    result.fold(
      (failure) => showSnackBar(context, failure.message),
      (updatedUser) {
        context.read<AuthBloc>().add(AuthUserUpdated(updatedUser));
        context.read<AppWorkspaceModeCubit>().switchToDashboard(updatedUser);
        context.go(HomePaths.home);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final textTheme = Theme.of(context).textTheme;
    final hasActiveOrg = AppWorkspaceModeCubit.hasActiveOrganization(user);

    return Column(
      children: [
        EduviaHeader(
          eyebrow: 'Workspace Access',
          title: 'Academy & Dashboard',
          subtitle: hasActiveOrg
              ? 'Switch into your active academy dashboard or launch another workspace'
              : 'Join or create an organization to unlock Dashboard Mode',
          actions: [
            EduviaBadge(
              label: hasActiveOrg ? 'Unlocked' : 'Marketplace only',
              variant: hasActiveOrg
                  ? EduviaBadgeVariant.primarySoft
                  : EduviaBadgeVariant.outline,
              compact: true,
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  if (!hasActiveOrg) ...[
                    const EduviaInfoBanner(
                      title: 'Dashboard Mode is locked',
                      message:
                          'Accounts without an active organization stay in Marketplace Mode. Create your own academy or apply to join one to unlock Dashboard Mode.',
                    ),
                    const SizedBox(height: 16),
                    if (user != null && user.isTeacher)
                      EduviaButton(
                        label: 'Create an Academy',
                        icon: Icons.add_business_outlined,
                        onPressed: () =>
                            context.push(OnboardingPaths.createOrganization),
                      ),
                    const SizedBox(height: 10),
                    EduviaButton(
                      label: 'Explore Marketplace',
                      icon: Icons.storefront_outlined,
                      variant: EduviaButtonVariant.outline,
                      onPressed: () => context.go(HomePaths.home),
                    ),
                  ],
                  if (user != null && user.organizations.isNotEmpty) ...[
                    Text('Your organizations', style: textTheme.titleMedium),
                    const SizedBox(height: 12),
                    for (final org in user.organizations) ...[
                      _WorkspaceOrgCard(
                        org: org,
                        isActive: org.id == user.activeOrganizationId,
                        isSwitching: _switchingOrgId == org.id,
                        onEnterDashboard: () {
                          if (org.id == user.activeOrganizationId &&
                              hasActiveOrg) {
                            context
                                .read<AppWorkspaceModeCubit>()
                                .switchToDashboard(user);
                            context.go(HomePaths.home);
                          } else {
                            _activateOrg(context, org.id);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkspaceOrgCard extends StatelessWidget {
  const _WorkspaceOrgCard({
    required this.org,
    required this.isActive,
    required this.isSwitching,
    required this.onEnterDashboard,
  });

  final OrganizationMembership org;
  final bool isActive;
  final bool isSwitching;
  final VoidCallback onEnterDashboard;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      highlighted: isActive,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(org.name, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${org.role} · ${org.memberCount} members',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isActive)
                const EduviaBadge(
                  label: 'Active',
                  variant: EduviaBadgeVariant.primarySoft,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 14),
          EduviaButton(
            label: isActive
                ? 'Switch to Dashboard Mode'
                : 'Select & Open Dashboard',
            icon: Icons.dashboard_outlined,
            isLoading: isSwitching,
            onPressed: isSwitching ? null : onEnterDashboard,
          ),
        ],
      ),
    );
  }
}
