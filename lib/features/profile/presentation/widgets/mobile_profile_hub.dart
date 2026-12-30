import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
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
    final density = context.visualDensity;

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
                padding: density.pagePadding(embedded: false),
                children: [
                  ProfileHeroCard(
                    user: user,
                    roleLabel: roleLabel,
                    onEditTap: () => context.push(MorePaths.generalProfile),
                  ),
                  if ((user.isTeacher || user.isAdmin || user.isParent) &&
                      AppWorkspaceModeCubit.hasActiveOrganization(user) &&
                      AppWorkspaceModeCubit.canAccessMarketplace(user)) ...[
                    const SizedBox(height: 12),
                    ProfileContextCard(
                      user: user,
                      activeMode: activeMode,
                      switchingOrgId: switchingOrgId,
                    ),
                  ],
                  for (final group in groups) ...[
                    SizedBox(height: density.sectionGap),
                    EduviaSectionHeader(title: group.title),
                    SizedBox(height: density.compactMode ? 7 : 10),
                    EduviaGroupedCard(
                      borderless: true,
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
                  SizedBox(height: density.sectionGap),
                  EduviaGroupedCard(
                    borderless: true,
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
