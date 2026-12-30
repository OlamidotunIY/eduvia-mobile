import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Student curriculum level & linked guardian details page.
class StudentAcademicsPage extends StatelessWidget {
  const StudentAcademicsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgName = user?.activeOrganizationName;

    return ProfileSubPageScaffold(
      title: 'Learning & guardians',
      subtitle: 'Curriculum profile, enrollments & linked parent',
      embedded: embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EduviaGroupedCard(
            children: [
              if (orgName != null && orgName.isNotEmpty)
                ProfileActionRow(
                  icon: Icons.apartment_rounded,
                  title: 'Current academy',
                  subtitle: orgName,
                ),
              ProfileActionRow(
                icon: Icons.auto_graph_rounded,
                title: 'Curriculum mastery graph',
                subtitle: 'Inspect your winding topic path & mastery scores',
                onTap: () => context.push(ProgressPaths.progress),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
