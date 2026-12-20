import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Teacher applications tracker entrypoint inside Profile & Settings.
class TeacherApplicationsSectionPage extends StatelessWidget {
  const TeacherApplicationsSectionPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'My applications',
      subtitle: 'Review submitted academy teaching requests',
      embedded: embedded,
      child: EduviaEmptyState(
        icon: Icons.assignment_turned_in_outlined,
        title: 'Academy applications',
        description:
            'Review submitted applications, pending academy reviews, and reviewer feedback in Marketplace Mode.',
        actionLabel: 'Open My Applications',
        onAction: () {
          try {
            context.read<AppWorkspaceModeCubit>().switchToMarketplace();
          } on Object {
            // Ignore in isolated previews.
          }
          context.go(ClassroomsPaths.classrooms);
        },
      ),
    );
  }
}
