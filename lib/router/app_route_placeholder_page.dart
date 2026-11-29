import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_key_value_row.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum AppShellPlaceholderKind { assessments, progress, more }

/// Role-aware shell tab destination providing clean borderless account controls
/// on [AppShellPlaceholderKind.more] and structured guidance for upcoming hubs.
class AppRoutePlaceholderPage extends StatelessWidget {
  const AppRoutePlaceholderPage({
    super.key,
    required this.title,
    this.kind = AppShellPlaceholderKind.assessments,
  });

  final String title;
  final AppShellPlaceholderKind kind;

  AuthBloc? _maybeAuthBloc(BuildContext context) {
    try {
      return context.read<AuthBloc>();
    } on Object {
      return null;
    }
  }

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
    final role = user?.role ?? UserRole.pending;

    if (kind == AppShellPlaceholderKind.more && user != null) {
      return _buildMoreAccountView(context, user, role);
    }

    final (headerTitle, subtitle, icon, badgeLabel, description) =
        switch (kind) {
          AppShellPlaceholderKind.assessments => switch (role) {
            UserRole.parent => (
              'Reports',
              'Published lesson & term feedback',
              Icons.assignment_turned_in_outlined,
              'Read-only',
              'Term and lesson reports published by your teachers will appear here as soon as mobile reporting goes live.',
            ),
            UserRole.student => (
              'Assessments',
              'Assigned quizzes & feedback',
              Icons.assignment_outlined,
              'Student',
              'Quizzes and homework attached during lessons stay available inside each Classroom lesson board right now.',
            ),
            _ => (
              'Assessments',
              'Submissions & review queue',
              Icons.grading_outlined,
              'Teacher',
              'Attach classwork and mark student board submissions live from any Classroom lesson board.',
            ),
          },
          AppShellPlaceholderKind.progress => (
            'Progress',
            role == UserRole.parent
                ? 'Child mastery & attendance trends'
                : role == UserRole.student
                ? 'Streaks, completion & scores'
                : 'Classroom activity & attendance',
            Icons.insights_rounded,
            'Insights',
            'Lesson attendance and activity analytics are on our roadmap. You can track live classroom status on Home and Classrooms.',
          ),
          AppShellPlaceholderKind.more => (
            'More',
            'Account & organization settings',
            Icons.grid_view_outlined,
            'Account',
            'Sign in to manage your Eduvia account and preferences.',
          ),
        };

    return Column(
      children: [
        EduviaHeader(
          title: headerTitle,
          subtitle: subtitle,
          actions: [
            EduviaBadge(
              label: badgeLabel,
              variant: EduviaBadgeVariant.primarySoft,
              compact: true,
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: EduviaEmptyState(
                icon: icon,
                title: '$headerTitle hub coming next',
                description: description,
                actionLabel: 'Open Classrooms',
                onAction: () => context.go(ClassroomsPaths.classrooms),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMoreAccountView(
    BuildContext context,
    User user,
    UserRole role,
  ) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final authBloc = _maybeAuthBloc(context);
    final roleLabel = _roleLabel(role);

    return Column(
      children: [
        EduviaHeader(
          title: 'Account',
          subtitle: user.activeOrganizationName ?? 'Personal profile',
          actions: [
            EduviaBadge(
              label: roleLabel,
              variant: EduviaBadgeVariant.primarySoft,
              compact: true,
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  EduviaGroupedCard(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            EduviaAvatar(
                              name: user.displayName.isEmpty
                                  ? user.email
                                  : user.displayName,
                              size: EduviaAvatarSize.lg,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName.isEmpty
                                        ? user.email
                                        : user.displayName,
                                    style: textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: pallet.mutedForeground,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: EduviaKeyValueRow(
                          label: 'Role',
                          value: user.activeOrganizationRoleName ?? roleLabel,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: EduviaKeyValueRow(
                          label: 'Workspace',
                          value: user.activeOrganizationName ?? 'Not selected',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: EduviaKeyValueRow(
                          label: 'Organizations',
                          value: '${user.organizations.length}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const EduviaInfoBanner(
                    title: 'Web & Mobile Scope',
                    message:
                        'Organization settings, classroom creation, and billing are managed on Eduvia Web. Switch active organizations anytime from the Home header.',
                  ),
                  const SizedBox(height: 20),
                  EduviaButton(
                    label: 'Go to Today\'s Schedule',
                    icon: Icons.home_outlined,
                    variant: EduviaButtonVariant.secondary,
                    onPressed: () => context.go(HomePaths.home),
                  ),
                  if (authBloc != null) ...[
                    const SizedBox(height: 10),
                    EduviaButton(
                      label: 'Sign out',
                      icon: Icons.logout_rounded,
                      variant: EduviaButtonVariant.destructive,
                      onPressed: () => authBloc.add(const LogoutRequested()),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
