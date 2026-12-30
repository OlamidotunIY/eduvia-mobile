import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Direct workspace mode switcher (and active academy selector when multiple
/// organizations are linked) shown inside the profile hub.
class ProfileContextCard extends StatelessWidget {
  const ProfileContextCard({
    super.key,
    required this.user,
    required this.activeMode,
    required this.switchingOrgId,
    this.compact = false,
  });

  final User user;
  final AppWorkspaceMode activeMode;
  final String? switchingOrgId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final hasActiveOrg = AppWorkspaceModeCubit.hasActiveOrganization(user);
    final canSwitchWorkspace =
        (user.isTeacher || user.isAdmin || user.isParent) && hasActiveOrg;

    if (!canSwitchWorkspace) {
      return const SizedBox.shrink();
    }

    AppWorkspaceModeCubit? modeCubit;
    try {
      modeCubit = context.watch<AppWorkspaceModeCubit>();
    } on Object {
      modeCubit = null;
    }

    final showModeToggle =
        modeCubit != null && AppWorkspaceModeCubit.canAccessMarketplace(user);

    if (!showModeToggle && user.organizations.length <= 1) {
      return const SizedBox.shrink();
    }

    final isMarketplace = activeMode == AppWorkspaceMode.marketplace;
    final pallet = context.pallet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (user.organizations.length > 1) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: pallet.card,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: pallet.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: user.organizations
                        .any((org) => org.id == user.activeOrganizationId)
                    ? user.activeOrganizationId
                    : user.organizations.first.id,
                icon: switchingOrgId != null
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more_rounded, size: 18),
                items: [
                  for (final org in user.organizations)
                    DropdownMenuItem<String>(
                      value: org.id,
                      child: Text(
                        org.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                ],
                onChanged: switchingOrgId != null
                    ? null
                    : (orgId) {
                        if (orgId != null &&
                            orgId != user.activeOrganizationId) {
                          context
                              .read<ProfileBloc>()
                              .add(ProfileOrganizationSelected(orgId));
                        }
                      },
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (showModeToggle)
          EduviaButton(
            label: isMarketplace ? 'Switch to Dashboard' : 'Switch to Marketplace',
            icon: isMarketplace
                ? Icons.dashboard_outlined
                : Icons.storefront_outlined,
            variant: EduviaButtonVariant.outline,
            size: compact ? EduviaButtonSize.sm : EduviaButtonSize.md,
            onPressed: () {
              if (isMarketplace) {
                if (modeCubit!.switchToDashboard(user) && !compact) {
                  context.go(HomePaths.home);
                }
              } else {
                modeCubit!.switchToMarketplace();
                if (!compact) context.go(HomePaths.home);
              }
            },
          ),
      ],
    );
  }
}
