import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Help, support & workspace runtime diagnostics page.
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    AppWorkspaceModeCubit? modeCubit;
    try {
      modeCubit = context.watch<AppWorkspaceModeCubit>();
    } on Object {
      modeCubit = null;
    }

    final activeMode =
        modeCubit?.effectiveModeFor(user) ?? AppWorkspaceMode.marketplace;

    return ProfileSubPageScaffold(
      title: 'Help & support',
      subtitle: 'Diagnostics & platform information',
      embedded: embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (user != null) ...[
            const EduviaSectionHeader(title: 'Workspace diagnostics'),
            const SizedBox(height: 10),
            EduviaGroupedCard(
              children: [
                ProfileActionRow(
                  icon: Icons.person_pin_outlined,
                  title: 'Active role',
                  subtitle: profileRoleLabel(user.role),
                ),
                ProfileActionRow(
                  icon: Icons.layers_outlined,
                  title: 'Current mode',
                  subtitle: activeMode == AppWorkspaceMode.dashboard
                      ? 'Dashboard'
                      : 'Marketplace',
                ),
                ProfileActionRow(
                  icon: Icons.apartment_rounded,
                  title: 'Organizations joined',
                  subtitle: '${user.organizations.length}',
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          const EduviaEmptyState(
            compact: true,
            icon: Icons.support_agent_outlined,
            title: 'Support resources',
            description:
                'Help articles and direct support links will appear here in a future update.',
          ),
        ],
      ),
    );
  }
}
