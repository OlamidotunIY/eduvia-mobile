import 'package:eduvia_mobile/core/common/widgets/eduvia_unauth_scaffold.dart';
import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/widgets/onboarding_choice_card.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Teacher organization choice screen mirroring `eduvia-web/src/features/
/// organization/presentation/pages/organization-choice.page.tsx`.
class OrganizationChoicePage extends StatelessWidget {
  const OrganizationChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return EduviaUnauthScaffold(
      maxContentWidth: 680,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const OnboardingHeader(
            eyebrow: 'Teacher onboarding',
            title: 'Choose how you want to begin',
            description:
                'Teachers can run their own organization or join an existing organization.',
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final createCard = OnboardingChoiceCard(
                icon: Icons.apartment_rounded,
                title: 'Create an organization',
                description:
                    'Set up your tutoring organization and become its first administrator.',
                onTap: () => context.go(OnboardingPaths.createOrganization),
              );

              final exploreCard = OnboardingChoiceCard(
                icon: Icons.storefront_outlined,
                title: 'Explore the marketplace',
                description:
                    'Browse academies hiring tutors, explore subjects, and create an academy anytime.',
                onTap: () => context.go(HomePaths.home),
              );

              if (constraints.maxWidth >= 600) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: createCard),
                    const SizedBox(width: 16),
                    Expanded(child: exploreCard),
                  ],
                );
              }

              return Column(
                children: [
                  createCard,
                  const SizedBox(height: 16),
                  exploreCard,
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          TextButton(
            style: context.buttonStyles.ghost,
            onPressed: () =>
                context.read<AuthBloc>().add(const LogoutRequested()),
            child: const Text('Sign out instead'),
          ),
        ],
      ),
    );
  }
}
