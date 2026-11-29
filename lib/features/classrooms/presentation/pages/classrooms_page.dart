import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classrooms_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_card.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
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
      key: ValueKey('classrooms-org-$orgId'),
      create: (_) => sl<ClassroomsBloc>()
        ..add(ClassroomsLoadRequested(organizationId: orgId)),
      child: _ClassroomsView(user: user, organizationId: orgId),
    );
  }
}

enum _ClassroomFilter { all, active, paused }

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
  _ClassroomFilter _filter = _ClassroomFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _filter = _ClassroomFilter.all;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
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
                    ClassroomsLoaded(:final classrooms) =>
                      _buildLoadedList(context, pallet, classrooms),
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadedList(
    BuildContext context,
    AppPallet pallet,
    List<Classroom> classrooms,
  ) {
    if (classrooms.isEmpty) {
      return ListView(
        key: const ValueKey('classrooms-empty'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          if (widget.user.isParent) ...[
            const EduviaInfoBanner(
              message:
                  'Read-only summary of your children\'s classrooms and schedules.',
            ),
            const SizedBox(height: 16),
          ],
          EduviaEmptyState(
            icon: Icons.school_outlined,
            title: widget.user.isTeacher
                ? 'No classrooms yet'
                : 'No classrooms assigned',
            description: widget.user.isTeacher
                ? 'Create your first classroom on Eduvia Web to start scheduling lessons.'
                : 'Your enrolled classrooms and lessons will appear here once assigned.',
          ),
        ],
      );
    }

    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = classrooms.where((c) {
      final matchesFilter = switch (_filter) {
        _ClassroomFilter.all => true,
        _ClassroomFilter.active => c.isActive,
        _ClassroomFilter.paused => c.isPaused,
      };
      if (!matchesFilter) return false;
      if (normalizedQuery.isEmpty) return true;
      return c.name.toLowerCase().contains(normalizedQuery);
    }).toList();

    final activeCount = classrooms.where((c) => c.isActive).length;
    final pausedCount = classrooms.where((c) => c.isPaused).length;
    final showSearchControls = classrooms.length >= 4;

    return LayoutBuilder(
      key: const ValueKey('classrooms-loaded'),
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1040
            ? 3
            : (constraints.maxWidth >= 640 ? 2 : 1);

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            columns > 1 ? 24 : 20,
            18,
            columns > 1 ? 24 : 20,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.user.isParent) ...[
                    const EduviaInfoBanner(
                      message:
                          'Read-only summary of your children\'s classrooms and schedules.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (widget.user.isTeacher) ...[
                    Row(
                      children: [
                        Expanded(
                          child: EduviaStatTile(
                            icon: Icons.layers_outlined,
                            label: 'Total classrooms',
                            value: '${classrooms.length}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: EduviaStatTile(
                            icon: Icons.play_circle_outline_rounded,
                            label: 'Active',
                            value: '$activeCount',
                            highlighted: activeCount > 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (showSearchControls) ...[
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search classrooms...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? Semantics(
                                button: true,
                                label: 'Clear search',
                                child: IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (pausedCount > 0 || showSearchControls) ...[
                    EduviaChipGroup<_ClassroomFilter>(
                      padding: const EdgeInsets.only(bottom: 12),
                      selectedValue: _filter,
                      onSelected: (value) => setState(() => _filter = value),
                      options: [
                        EduviaChipOption(
                          value: _ClassroomFilter.all,
                          label: 'All (${classrooms.length})',
                        ),
                        EduviaChipOption(
                          value: _ClassroomFilter.active,
                          label: 'Active ($activeCount)',
                        ),
                        if (pausedCount > 0)
                          EduviaChipOption(
                            value: _ClassroomFilter.paused,
                            label: 'Paused ($pausedCount)',
                          ),
                      ],
                    ),
                  ],
                  if (filtered.isEmpty)
                    EduviaEmptyState(
                      compact: true,
                      icon: Icons.search_off_rounded,
                      title: 'No matching classrooms',
                      description:
                          'Adjust your search or status filter to view other classrooms.',
                      actionLabel: 'Reset filters',
                      onAction: _resetFilters,
                    )
                  else if (columns == 1)
                    Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 24,
                              thickness: 0.7,
                              color: pallet.border.withValues(alpha: 0.6),
                            ),
                          ClassroomCard(
                            classroom: filtered[i],
                            onTap: () => context.push(
                              ClassroomsPaths.detail(filtered[i].id),
                            ),
                          ),
                        ],
                      ],
                    )
                  else
                    _ClassroomResponsiveGrid(
                      columns: columns,
                      classrooms: filtered,
                      onOpen: (classroom) =>
                          context.push(ClassroomsPaths.detail(classroom.id)),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ClassroomResponsiveGrid extends StatelessWidget {
  const _ClassroomResponsiveGrid({
    required this.columns,
    required this.classrooms,
    required this.onOpen,
  });

  final int columns;
  final List<Classroom> classrooms;
  final ValueChanged<Classroom> onOpen;

  @override
  Widget build(BuildContext context) {
    final rowCount = (classrooms.length / columns).ceil();
    return Column(
      children: [
        for (var r = 0; r < rowCount; r++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 14),
                Expanded(
                  child: (r * columns + c) < classrooms.length
                      ? ClassroomCard(
                          classroom: classrooms[r * columns + c],
                          onTap: () => onOpen(classrooms[r * columns + c]),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
          if (r < rowCount - 1) const SizedBox(height: 14),
        ],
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
