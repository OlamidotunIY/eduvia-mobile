import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/router/paths/calendar_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Account & Profile page managing identity details, workspace/mode switching,
/// academy creation, and sign-out.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.bloc});

  final ProfileBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final provided = bloc;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: const _ProfileView(),
      );
    }
    return BlocProvider(
      create: (_) => sl<ProfileBloc>(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  String _roleLabel(UserRole role) {
    return switch (role) {
      UserRole.teacher => 'Teacher',
      UserRole.student => 'Student',
      UserRole.parent => 'Parent',
      UserRole.admin => 'Admin',
      UserRole.pending => 'Member',
    };
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    return Column(
      children: [
        const EduviaHeader(
          title: 'Account',
          subtitle: 'Profile, workspace mode & preferences',
        ),
        Expanded(
          child: user == null
              ? const Center(
                  child: EduviaEmptyState(
                    icon: Icons.person_outline_rounded,
                    title: 'Signed out',
                    description:
                        'Sign in to manage your Eduvia account and preferences.',
                  ),
                )
              : BlocConsumer<ProfileBloc, ProfileState>(
                  listener: (context, state) {
                    if (state is ProfileUpdated) {
                      context.read<AuthBloc>().add(AuthUserUpdated(state.user));
                      showSnackBar(context, state.message);
                    } else if (state is ProfileError) {
                      showSnackBar(context, state.message);
                    }
                  },
                  builder: (context, state) => _buildContent(
                    context,
                    user: user,
                    switchingOrgId: state is ProfileUpdating
                        ? state.switchingOrgId
                        : null,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required User user,
    required String? switchingOrgId,
  }) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final roleLabel = _roleLabel(user.role);
    final hasActiveOrg = AppWorkspaceModeCubit.hasActiveOrganization(user);
    final canMarketplace = AppWorkspaceModeCubit.canAccessMarketplace(user);

    AppWorkspaceModeCubit? modeCubit;
    try {
      modeCubit = context.watch<AppWorkspaceModeCubit>();
    } on Object {
      modeCubit = null;
    }

    final activeMode =
        modeCubit?.effectiveModeFor(user) ??
        (hasActiveOrg || user.isStudent || user.isAdmin
            ? AppWorkspaceMode.dashboard
            : AppWorkspaceMode.marketplace);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            ProfileHeroCard(
              user: user,
              roleLabel: roleLabel,
              onEditTap: () => _openEditSheet(
                context,
                user: user,
                profileBloc: context.read<ProfileBloc>(),
              ),
            ),
            if (canMarketplace) ...[
              const SizedBox(height: 24),
              const EduviaSectionHeader(title: 'Workspace & Mode'),
              const SizedBox(height: 10),
              if (hasActiveOrg && modeCubit != null) ...[
                ProfileModeSwitcher(
                  activeMode: activeMode,
                  onSelected: (nextMode) {
                    if (nextMode == AppWorkspaceMode.marketplace) {
                      modeCubit!.switchToMarketplace();
                      context.go(HomePaths.home);
                    } else if (modeCubit!.switchToDashboard(user)) {
                      context.go(HomePaths.home);
                    }
                  },
                ),
                const SizedBox(height: 14),
              ] else ...[
                EduviaCard(
                  borderless: true,
                  tonal: true,
                  highlighted: true,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 18,
                            color: pallet.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Marketplace Mode',
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const EduviaBadge(
                            label: 'No workspace yet',
                            variant: EduviaBadgeVariant.secondary,
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Dashboard Mode unlocks once you belong to an active organization.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              EduviaGroupedCard(
                children: [
                  for (final org in user.organizations)
                    ProfileActionRow(
                      icon: Icons.apartment_rounded,
                      title: org.name,
                      subtitle: '${org.role} · ${org.memberCount} members',
                      accent: org.id == user.activeOrganizationId,
                      trailing: switchingOrgId == org.id
                          ? RepaintBoundary(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: pallet.primary,
                                ),
                              ),
                            )
                          : org.id == user.activeOrganizationId
                          ? Icon(
                              Icons.check_circle_rounded,
                              size: 20,
                              color: pallet.primary,
                            )
                          : null,
                      onTap: switchingOrgId != null ||
                              org.id == user.activeOrganizationId
                          ? null
                          : () => context.read<ProfileBloc>().add(
                              ProfileOrganizationSelected(org.id),
                            ),
                    ),
                  if (user.isTeacher)
                    ProfileActionRow(
                      icon: Icons.add_business_outlined,
                      title: 'Create an Academy',
                      subtitle: 'Launch your own tutoring organization',
                      accent: true,
                      onTap: () =>
                          context.push(OnboardingPaths.createOrganization),
                    ),
                  if (user.isTeacher &&
                      activeMode == AppWorkspaceMode.marketplace)
                    ProfileActionRow(
                      icon: Icons.assignment_turned_in_outlined,
                      title: 'My Applications',
                      subtitle: 'Review your submitted educator applications',
                      onTap: () => context.go(ClassroomsPaths.classrooms),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            const EduviaSectionHeader(title: 'Preferences & Session'),
            const SizedBox(height: 10),
            EduviaGroupedCard(
              children: [
                ProfileActionRow(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'View recent alerts & updates',
                  onTap: () => context.go(CalendarPaths.calendar),
                ),
                ProfileActionRow(
                  icon: Icons.schedule_rounded,
                  title: 'Time zone',
                  subtitle: user.timezone.isNotEmpty ? user.timezone : 'UTC',
                ),
                ProfileActionRow(
                  icon: Icons.logout_rounded,
                  title: 'Sign out',
                  subtitle: 'End your current session on this device',
                  destructive: true,
                  onTap: () => _confirmSignOut(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditSheet(
    BuildContext context, {
    required User user,
    required ProfileBloc profileBloc,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditNameSheet(user: user, profileBloc: profileBloc),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will need to sign back in to access your Eduvia workspace.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const LogoutRequested());
    }
  }
}

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet({required this.user, required this.profileBloc});

  final User user;
  final ProfileBloc profileBloc;

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstController;
  late final TextEditingController _lastController;

  @override
  void initState() {
    super.initState();
    _firstController = TextEditingController(text: widget.user.firstName);
    _lastController = TextEditingController(text: widget.user.lastName);
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final pallet = context.pallet;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit profile', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('First name', style: textTheme.labelLarge),
            const SizedBox(height: 6),
            TextFormField(
              controller: _firstController,
              style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Enter your first name.' : null,
              decoration: const InputDecoration(
                hintText: 'First name',
              ).applyDefaults(context.inputStyles.outlined),
            ),
            const SizedBox(height: 14),
            Text('Last name', style: textTheme.labelLarge),
            const SizedBox(height: 6),
            TextFormField(
              controller: _lastController,
              style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Enter your last name.' : null,
              decoration: const InputDecoration(
                hintText: 'Last name',
              ).applyDefaults(context.inputStyles.outlined),
            ),
            const SizedBox(height: 20),
            EduviaButton(
              label: 'Save changes',
              onPressed: () {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                widget.profileBloc.add(
                  ProfileNameUpdated(
                    firstName: _firstController.text.trim(),
                    lastName: _lastController.text.trim(),
                  ),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
