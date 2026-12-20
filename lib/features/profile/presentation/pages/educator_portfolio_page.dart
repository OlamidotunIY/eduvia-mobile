import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Teacher public portfolio editor & career track record page.
class EducatorPortfolioPage extends StatelessWidget {
  const EducatorPortfolioPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    return ProfileSubPageScaffold(
      title: 'Educator portfolio',
      subtitle: 'Headline, subjects, bio & career track record',
      embedded: embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (user != null && user.organizations.isNotEmpty) ...[
            const EduviaSectionHeader(title: 'Academy affiliations'),
            const SizedBox(height: 10),
            EduviaGroupedCard(
              children: [
                for (final org in user.organizations)
                  ProfileActionRow(
                    icon: Icons.apartment_rounded,
                    title: org.name,
                    subtitle: org.role,
                    accent: org.id == user.activeOrganizationId,
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          const EduviaEmptyState(
            compact: true,
            icon: Icons.workspace_premium_outlined,
            title: 'Educator portfolio not loaded',
            description:
                'Your teaching headline, bio, qualification, subjects, certifications, and verified lesson stats will edit here.',
          ),
        ],
      ),
    );
  }
}
