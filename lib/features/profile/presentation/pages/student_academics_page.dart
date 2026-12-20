import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
          if (orgName != null && orgName.isNotEmpty) ...[
            EduviaGroupedCard(
              children: [
                ProfileActionRow(
                  icon: Icons.apartment_rounded,
                  title: 'Current academy',
                  subtitle: orgName,
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          const EduviaEmptyState(
            compact: true,
            icon: Icons.menu_book_outlined,
            title: 'Curriculum & guardians not loaded',
            description:
                'Resolved curriculum region and linked guardian details will appear here once synced.',
          ),
        ],
      ),
    );
  }
}
