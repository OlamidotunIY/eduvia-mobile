import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppShellPlaceholderKind { assessments, progress, more }

/// Role-aware tab placeholder equipped with the shared [EduviaHeader] until the
/// owning feature screens are implemented.
class AppRoutePlaceholderPage extends StatelessWidget {
  const AppRoutePlaceholderPage({
    super.key,
    required this.title,
    this.kind = AppShellPlaceholderKind.assessments,
  });

  final String title;
  final AppShellPlaceholderKind kind;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final role = user?.role ?? UserRole.pending;

    final (headerTitle, subtitle, icon, badgeLabel, actionIcon, actionHint) =
        switch (kind) {
          AppShellPlaceholderKind.assessments => switch (role) {
            UserRole.parent => (
              'Reports',
              'Published lesson & term feedback',
              Icons.assignment_turned_in_outlined,
              'Read-only',
              Icons.notifications_none_rounded,
              'Report notifications coming soon.',
            ),
            UserRole.student => (
              'Assessments',
              'Assigned quizzes & feedback',
              Icons.assignment_outlined,
              'Student',
              Icons.filter_list_rounded,
              'Assessment filters coming soon.',
            ),
            _ => (
              'Assessments',
              'Submissions & review queue',
              Icons.grading_outlined,
              'Teacher',
              Icons.filter_list_rounded,
              'Submission filters coming soon.',
            ),
          },
          AppShellPlaceholderKind.progress => (
            'Progress',
            role == UserRole.parent
                ? 'Child mastery & attendance trends'
                : role == UserRole.student
                ? 'Streaks, completion & scores'
                : 'Classroom activity & attendance',
            Icons.trending_up_rounded,
            'Insights',
            Icons.calendar_today_outlined,
            'Date range selector coming soon.',
          ),
          AppShellPlaceholderKind.more => (
            'More',
            user?.activeOrganizationName ?? 'Account & preferences',
            Icons.grid_view_outlined,
            user?.userType.toUpperCase() ?? 'Account',
            Icons.notifications_none_rounded,
            'Notification preferences coming soon.',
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
            EduviaHeaderIconAction(
              icon: actionIcon,
              tooltip: headerTitle,
              onPressed: () => showSnackBar(context, actionHint),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: EduviaEmptyState(
                icon: icon,
                title: '$headerTitle coming next',
                description:
                    'We are rolling out core mobile flows in steps, starting with Home, Classrooms, Lessons, and Learning Boards.',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
