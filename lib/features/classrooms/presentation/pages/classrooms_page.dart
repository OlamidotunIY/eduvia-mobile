import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classrooms_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_card.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ClassroomsPage extends StatelessWidget {
  const ClassroomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;

    if (user == null || orgId == null || orgId.isEmpty) {
      return const _MissingOrganizationView();
    }

    return BlocProvider(
      create: (_) => sl<ClassroomsBloc>()
        ..add(ClassroomsLoadRequested(organizationId: orgId)),
      child: _ClassroomsView(user: user, organizationId: orgId),
    );
  }
}

class _ClassroomsView extends StatelessWidget {
  const _ClassroomsView({
    required this.user,
    required this.organizationId,
  });

  final User user;
  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, roleLabel) = switch (user.role) {
      UserRole.student => (
        'My Learning',
        'Enrolled classrooms & boards',
        'Student',
      ),
      UserRole.parent => (
        'Children',
        'Read-only classroom schedules',
        'Parent',
      ),
      _ => (
        'Classrooms',
        'Schedule & run live lessons',
        'Teacher',
      ),
    };

    return Column(
      children: [
        EduviaHeader(
          title: title,
          subtitle: subtitle,
          actions: [
            EduviaBadge(
              label: roleLabel,
              variant: EduviaBadgeVariant.primarySoft,
              compact: true,
            ),
            EduviaHeaderIconAction(
              icon: Icons.refresh_rounded,
              tooltip: 'Refresh classrooms',
              onPressed: () => context.read<ClassroomsBloc>().add(
                ClassroomsLoadRequested(organizationId: organizationId),
              ),
            ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<ClassroomsBloc>().add(
                ClassroomsLoadRequested(organizationId: organizationId),
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (user.isParent) ...[
                  const EduviaInfoBanner(
                    message:
                        'Read-only summary of your children\'s classrooms and schedules.',
                  ),
                  const SizedBox(height: 16),
                ],
                BlocBuilder<ClassroomsBloc, ClassroomsState>(
                  builder: (context, state) {
                    return switch (state) {
                      ClassroomsInitial() || ClassroomsLoading() =>
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Loader(),
                        ),
                      ClassroomsFailure(:final message) => EduviaErrorBanner(
                        message: message,
                        onRetry: () => context.read<ClassroomsBloc>().add(
                          ClassroomsLoadRequested(organizationId: organizationId),
                        ),
                      ),
                      ClassroomsLoaded(:final classrooms) =>
                        classrooms.isEmpty
                            ? EduviaEmptyState(
                                icon: Icons.school_outlined,
                                title: user.isTeacher
                                    ? 'No classrooms yet'
                                    : 'No classrooms assigned',
                                description: user.isTeacher
                                    ? 'Create your first classroom on Eduvia Web to start scheduling lessons.'
                                    : 'Your enrolled classrooms and lessons will appear here once assigned.',
                              )
                            : Column(
                                children: [
                                  if (user.isTeacher) ...[
                                    Row(
                                      children: [
                                        Expanded(
                                          child: EduviaStatTile(
                                            icon: Icons.layers_outlined,
                                            label: 'Total',
                                            value: '${classrooms.length}',
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: EduviaStatTile(
                                            icon: Icons.play_circle_outline,
                                            label: 'Active',
                                            value:
                                                '${classrooms.where((c) => c.isActive).length}',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  ...classrooms.map(
                                    (classroom) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: ClassroomCard(
                                        classroom: classroom,
                                        onTap: () => context.push(
                                          ClassroomsPaths.detail(classroom.id),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                    };
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MissingOrganizationView extends StatelessWidget {
  const _MissingOrganizationView();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        EduviaHeader(title: 'Classrooms'),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: EduviaEmptyState(
                icon: Icons.apartment_outlined,
                title: 'No active organization',
                description:
                    'Select or complete your organization setup on Eduvia Web to view classrooms and lessons.',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
