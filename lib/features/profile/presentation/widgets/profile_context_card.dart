import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Direct mode switcher button shown right under the profile identity section
/// when the user belongs to at least one active organization.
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

    if (!showModeToggle) {
      return const SizedBox.shrink();
    }

    final isMarketplace = activeMode == AppWorkspaceMode.marketplace;

    return EduviaButton(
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
    );
  }
}
