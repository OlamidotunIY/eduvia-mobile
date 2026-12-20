import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Workspace mode and organization switcher shown only when the user belongs
/// to at least one active organization.
///
/// Academy creation is web-only and intentionally omitted on mobile.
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
        (user.isTeacher || user.isAdmin) && hasActiveOrg;

    if (!canSwitchWorkspace && user.organizations.isEmpty) {
      return const SizedBox.shrink();
    }

    AppWorkspaceModeCubit? modeCubit;
    try {
      modeCubit = context.watch<AppWorkspaceModeCubit>();
    } on Object {
      modeCubit = null;
    }

    final showModeToggle =
        canSwitchWorkspace &&
        modeCubit != null &&
        AppWorkspaceModeCubit.canAccessMarketplace(user);

    if (!showModeToggle && user.organizations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact) ...[
          const EduviaSectionHeader(title: 'Workspace'),
          const SizedBox(height: 10),
        ],
        if (showModeToggle) ...[
          ProfileModeSwitcher(
            activeMode: activeMode,
            onSelected: (nextMode) {
              if (nextMode == AppWorkspaceMode.marketplace) {
                modeCubit!.switchToMarketplace();
                if (!compact) context.go(HomePaths.home);
              } else if (modeCubit!.switchToDashboard(user)) {
                if (!compact) context.go(HomePaths.home);
              }
            },
          ),
          if (!compact && user.organizations.isNotEmpty)
            const SizedBox(height: 12),
        ],
        if (!compact && user.organizations.isNotEmpty)
          _OrganizationsCard(
            user: user,
            switchingOrgId: switchingOrgId,
          ),
      ],
    );
  }
}

class _OrganizationsCard extends StatelessWidget {
  const _OrganizationsCard({
    required this.user,
    required this.switchingOrgId,
  });

  final User user;
  final String? switchingOrgId;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return EduviaGroupedCard(
      children: [
        for (final org in user.organizations)
          ProfileActionRow(
            icon: Icons.apartment_rounded,
            title: org.name,
            subtitle: '${org.role} · ${org.memberCount} members',
            accent: org.id == user.activeOrganizationId,
            trailing: switchingOrgId == org.id
                ? RepaintBoundary(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: pallet.primary,
                      ),
                    ),
                  )
                : org.id == user.activeOrganizationId
                ? Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: pallet.primary,
                  )
                : null,
            onTap: switchingOrgId != null || org.id == user.activeOrganizationId
                ? null
                : () => context.read<ProfileBloc>().add(
                    ProfileOrganizationSelected(org.id),
                  ),
          ),
      ],
    );
  }
}
