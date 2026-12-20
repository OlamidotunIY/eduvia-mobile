import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_org_section_views.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Organization Team, RBAC Roles, Applications & Parent Admissions page.
class OrgTeamAdmissionsPage extends StatelessWidget {
  const OrgTeamAdmissionsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    return ProfileSubPageScaffold(
      title: 'Team & admissions',
      subtitle: 'Members, RBAC roles, applications & parents',
      embedded: embedded,
      child: user == null
          ? const EduviaEmptyState(
              icon: Icons.groups_outlined,
              title: 'No organization selected',
              description: 'Sign in with an academy account to manage your team.',
            )
          : ProfileOrganizationSectionView(
              sectionId: ProfileSectionId.orgTeamAdmissions,
              user: user,
            ),
    );
  }
}
