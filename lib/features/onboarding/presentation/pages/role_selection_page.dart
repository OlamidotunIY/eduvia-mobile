import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_step_progress_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_unauth_scaffold.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/invitations/data/datasources/invitations_remote_data_source.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/widgets/onboarding_choice_card.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Role selection screen mirroring `eduvia-web/src/features/onboarding/
/// presentation/pages/role-selection.page.tsx`.
class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key, this.onboardingBloc});

  final OnboardingBloc? onboardingBloc;

  @override
  Widget build(BuildContext context) {
    final child = const _RoleSelectionView();
    final providedBloc = onboardingBloc;
    if (providedBloc != null) {
      return BlocProvider.value(value: providedBloc, child: child);
    }
    return BlocProvider(
      create: (_) => sl<OnboardingBloc>()..add(const OnboardingContextLoaded()),
      child: child,
    );
  }
}

class _RoleSelectionView extends StatefulWidget {
  const _RoleSelectionView();

  @override
  State<_RoleSelectionView> createState() => _RoleSelectionViewState();
}

class _RoleSelectionViewState extends State<_RoleSelectionView> {
  bool _autoCompletingInvite = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoCompleteInvite());
  }

  Future<void> _maybeAutoCompleteInvite() async {
    if (_autoCompletingInvite || !mounted) return;
    if (!sl.isRegistered<PendingDeepLinkCoordinator>()) return;
    final pendingRoute = sl<PendingDeepLinkCoordinator>().pendingRoute;
    final parsed = PendingDeepLinkCoordinator.parseInviteRoute(pendingRoute);
    if (parsed == null) return;

    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    if (user == null || user.isOnboardingCompleted) return;

    setState(() => _autoCompletingInvite = true);
    var resolvedRole = parsed.kind == 'parent' ? 'parent' : 'teacher';
    try {
      if (parsed.kind == 'organization' &&
          sl.isRegistered<InvitationsRemoteDataSource>()) {
        final preview = await sl<InvitationsRemoteDataSource>()
            .getOrganizationInvitePreview(parsed.token);
        if (preview.role.toLowerCase() == 'parent') {
          resolvedRole = 'parent';
        }
      }
    } on Object {
      // Fallback to route kind if preview lookup fails.
    }

    if (!mounted) return;
    _complete(context, user, resolvedRole);
  }

  void _complete(BuildContext context, User user, String userType) {
    final timezone = user.timezone.isNotEmpty
        ? user.timezone
        : DateTime.now().timeZoneName;
    context.read<OnboardingBloc>().add(
      OnboardingRoleSelected(
        userType: userType,
        firstName: user.firstName,
        lastName: user.lastName,
        timezone: timezone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaUnauthScaffold(
      maxContentWidth: 680,
      child: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state is OnboardingRoleCompleted) {
            context.read<AuthBloc>().add(AuthUserUpdated(state.user));
          }
        },
        builder: (context, state) {
          final isSubmitting = state is OnboardingRoleSubmitting;
          final activeRole = isSubmitting ? state.userType : null;
          final preferredRole = switch (state) {
            OnboardingInitial(:final preferredRole) => preferredRole,
            OnboardingFailure(:final preferredRole) => preferredRole,
            _ => null,
          };
          final errorMessage = state is OnboardingFailure ? state.message : null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnboardingHeader(
                eyebrow: 'Welcome to Eduvia',
                title: 'How will you use Eduvia?',
                description:
                    'Choose your role to configure the right workspace. You can complete your profile later.',
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final teacherCard = OnboardingChoiceCard(
                    icon: Icons.school_outlined,
                    title: "I'm a teacher",
                    description:
                        'Create your tutoring organization or apply to an organization that is hiring.',
                    isHighlighted:
                        activeRole == 'teacher' || preferredRole == 'teacher',
                    isLoading: activeRole == 'teacher',
                    enabled: !isSubmitting && user != null,
                    onTap: user == null
                        ? null
                        : () => _complete(context, user, 'teacher'),
                  );

                  final parentCard = OnboardingChoiceCard(
                    icon: Icons.family_restroom_outlined,
                    title: "I'm a parent",
                    description:
                        "Manage your children's learning, schedules, and progress in one place.",
                    isHighlighted:
                        activeRole == 'parent' || preferredRole == 'parent',
                    isLoading: activeRole == 'parent',
                    enabled: !isSubmitting && user != null,
                    onTap: user == null
                        ? null
                        : () => _complete(context, user, 'parent'),
                  );

                  if (constraints.maxWidth >= 600) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: teacherCard),
                        const SizedBox(width: 16),
                        Expanded(child: parentCard),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      teacherCard,
                      const SizedBox(height: 16),
                      parentCard,
                    ],
                  );
                },
              ),
              if (state is OnboardingRoleSubmitting) ...[
                const SizedBox(height: 24),
                EduviaStepProgressCard(
                  title: 'Setting up your ${state.userType} workspace',
                  subtitle: state.stepIndex == 1
                      ? 'Saving your role and updating your access credentials…'
                      : state.stepIndex == 2
                      ? 'Updating your session permissions…'
                      : 'Loading your updated Eduvia profile…',
                  steps: [
                    EduviaProgressStep(
                      label: 'Saving ${state.userType} role',
                      status: state.stepIndex > 1
                          ? EduviaProgressStepStatus.done
                          : EduviaProgressStepStatus.active,
                    ),
                    EduviaProgressStep(
                      label: 'Refreshing access credentials',
                      status: state.stepIndex > 2
                          ? EduviaProgressStepStatus.done
                          : state.stepIndex == 2
                          ? EduviaProgressStepStatus.active
                          : EduviaProgressStepStatus.pending,
                    ),
                    EduviaProgressStep(
                      label: 'Loading your profile',
                      status: state.stepIndex == 3
                          ? EduviaProgressStepStatus.active
                          : EduviaProgressStepStatus.pending,
                    ),
                  ],
                ),
              ],
              if (errorMessage != null) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: pallet.destructiveSoft,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Text(
                    errorMessage,
                    style: textTheme.bodyMedium?.copyWith(
                      color: pallet.destructiveForeground,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              TextButton(
                style: context.buttonStyles.ghost,
                onPressed: isSubmitting
                    ? null
                    : () => context.read<AuthBloc>().add(
                        const LogoutRequested(),
                      ),
                child: const Text('Sign out instead'),
              ),
            ],
          );
        },
      ),
    );
  }
}
