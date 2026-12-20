import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_context_card.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Mobile root view for Account & Profile that pushes individual section routes.
class MobileProfileHub extends StatelessWidget {
  const MobileProfileHub({
    super.key,
    required this.user,
    required this.activeMode,
    required this.groups,
    required this.switchingOrgId,
  });

  final User user;
  final AppWorkspaceMode activeMode;
  final List<ProfileNavGroup> groups;
  final String? switchingOrgId;

  @override
  Widget build(BuildContext context) {
    final roleLabel = profileRoleLabel(user.role);

    return Column(
      children: [
        EduviaHeader(
          title: 'Account',
          subtitle: user.isParent
              ? 'Family, marketplace & preferences'
              : user.isStudent
              ? 'Learning profile & preferences'
              : AppWorkspaceModeCubit.hasActiveOrganization(user)
              ? 'Profile, workspace & organization settings'
              : 'Educator profile & marketplace settings',
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                children: [
                  ProfileHeroCard(
                    user: user,
                    roleLabel: roleLabel,
                    onEditTap: () => context.push(MorePaths.generalProfile),
                  ),
                  if (((user.isTeacher || user.isAdmin) &&
                          AppWorkspaceModeCubit.hasActiveOrganization(user)) ||
                      user.organizations.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    ProfileContextCard(
                      user: user,
                      activeMode: activeMode,
                      switchingOrgId: switchingOrgId,
                    ),
                  ],
                  for (final group in groups) ...[
                    const SizedBox(height: 24),
                    EduviaSectionHeader(title: group.title),
                    const SizedBox(height: 10),
                    EduviaGroupedCard(
                      children: [
                        for (final item in group.items)
                          ProfileActionRow(
                            icon: item.icon,
                            title: item.title,
                            subtitle: item.subtitle,
                            onTap: () => context.push(item.routePath),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  EduviaGroupedCard(
                    children: [
                      ProfileActionRow(
                        icon: Icons.logout_rounded,
                        title: 'Sign out',
                        subtitle: 'End your current session on this device',
                        destructive: true,
                        onTap: () => confirmProfileSignOut(
                          context,
                          onConfirm: () => context.read<AuthBloc>().add(
                            const LogoutRequested(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
