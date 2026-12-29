import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classrooms_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classrooms_loaded_body.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Top-level Classrooms directory page coordinating auth/org context and
/// rendering [EduviaHeader] + [ClassroomsLoadedBody].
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
      key: ValueKey('classrooms-org-$orgId'),
      create: (_) => sl<ClassroomsBloc>()
        ..add(ClassroomsLoadRequested(organizationId: orgId)),
      child: _ClassroomsView(user: user, organizationId: orgId),
    );
  }
}

class _ClassroomsView extends StatefulWidget {
  const _ClassroomsView({
    required this.user,
    required this.organizationId,
  });

  final User user;
  final String organizationId;

  @override
  State<_ClassroomsView> createState() => _ClassroomsViewState();
}

class _ClassroomsViewState extends State<_ClassroomsView> {
  final TextEditingController _searchController = TextEditingController();
  ClassroomListFilter _filter = ClassroomListFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _filter = ClassroomListFilter.all;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, roleLabel) = switch (widget.user.role) {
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
          showBottomBorder: true,
          actions: [
            EduviaHeaderIconAction(
              icon: Icons.refresh_rounded,
              tooltip: 'Refresh classrooms',
              transparentBackground: true,
              onPressed: () => context.read<ClassroomsBloc>().add(
                ClassroomsLoadRequested(organizationId: widget.organizationId),
              ),
            ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<ClassroomsBloc>().add(
                ClassroomsLoadRequested(organizationId: widget.organizationId),
              );
            },
            child: BlocBuilder<ClassroomsBloc, ClassroomsState>(
              builder: (context, state) {
                return EduviaStateTransition(
                  child: switch (state) {
                    ClassroomsInitial() || ClassroomsLoading() => ListView(
                      key: const ValueKey('classrooms-loading'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        if (widget.user.isParent) ...[
                          const EduviaInfoBanner(
                            message:
                                'Read-only summary of your children\'s classrooms and schedules.',
                          ),
                          const SizedBox(height: 16),
                        ],
                        const ClassroomsSkeletonView(),
                      ],
                    ),
                    ClassroomsFailure(:final message) => ListView(
                      key: const ValueKey('classrooms-error'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                      children: [
                        EduviaErrorState(
                          message: message,
                          onRetry: () => context.read<ClassroomsBloc>().add(
                            ClassroomsLoadRequested(
                              organizationId: widget.organizationId,
                            ),
                          ),
                          secondaryLabel: 'Account overview',
                          onSecondaryAction: () => context.go(MorePaths.more),
                        ),
                      ],
                    ),
                    ClassroomsLoaded(:final classrooms) => ClassroomsLoadedBody(
                      user: widget.user,
                      classrooms: classrooms,
                      searchController: _searchController,
                      filter: _filter,
                      query: _query,
                      onQueryChanged: (v) => setState(() => _query = v),
                      onFilterChanged: (v) => setState(() => _filter = v),
                      onResetFilters: _resetFilters,
                      onRefresh: () => context.read<ClassroomsBloc>().add(
                        ClassroomsLoadRequested(
                          organizationId: widget.organizationId,
                        ),
                      ),
                    ),
                  },
                );
              },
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
    return Column(
      children: [
        const EduviaHeader(title: 'Classrooms'),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: EduviaEmptyState(
                icon: Icons.apartment_outlined,
                title: 'No active workspace',
                description:
                    'Select or complete your organization setup on Eduvia Web to view classrooms and lessons.',
                actionLabel: 'Account overview',
                onAction: () => context.go(MorePaths.more),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
