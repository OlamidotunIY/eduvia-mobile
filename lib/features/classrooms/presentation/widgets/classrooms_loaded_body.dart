import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_card.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum ClassroomListFilter { all, active, paused }

/// Loaded body for [ClassroomsPage] with KPI summary, search & status filters,
/// and responsive single-column or multi-column classroom grid.
class ClassroomsLoadedBody extends StatelessWidget {
  const ClassroomsLoadedBody({
    super.key,
    required this.user,
    required this.classrooms,
    required this.searchController,
    required this.filter,
    required this.query,
    required this.onQueryChanged,
    required this.onFilterChanged,
    required this.onResetFilters,
  });

  final User user;
  final List<Classroom> classrooms;
  final TextEditingController searchController;
  final ClassroomListFilter filter;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<ClassroomListFilter> onFilterChanged;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    if (classrooms.isEmpty) {
      return ListView(
        key: const ValueKey('classrooms-empty'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          if (user.isParent) ...[
            const EduviaInfoBanner(
              message:
                  'Read-only summary of your children\'s classrooms and schedules.',
            ),
            const SizedBox(height: 16),
          ],
          EduviaEmptyState(
            icon: Icons.school_outlined,
            title: user.isTeacher
                ? 'No classrooms yet'
                : 'No classrooms assigned',
            description: user.isTeacher
                ? 'Create your first classroom on Eduvia Web to start scheduling lessons.'
                : 'Your enrolled classrooms and lessons will appear here once assigned.',
          ),
        ],
      );
    }

    final normalizedQuery = query.trim().toLowerCase();
    final filtered = classrooms.where((c) {
      final matchesFilter = switch (filter) {
        ClassroomListFilter.all => true,
        ClassroomListFilter.active => c.isActive,
        ClassroomListFilter.paused => c.isPaused,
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
                  if (user.isParent) ...[
                    const EduviaInfoBanner(
                      message:
                          'Read-only summary of your children\'s classrooms and schedules.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (user.isTeacher) ...[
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
                      controller: searchController,
                      onChanged: onQueryChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search classrooms...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: query.isNotEmpty
                            ? Semantics(
                                button: true,
                                label: 'Clear search',
                                child: IconButton(
                                  onPressed: () {
                                    searchController.clear();
                                    onQueryChanged('');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (pausedCount > 0 || showSearchControls)
                    EduviaChipGroup<ClassroomListFilter>(
                      padding: const EdgeInsets.only(bottom: 12),
                      selectedValue: filter,
                      onSelected: onFilterChanged,
                      options: [
                        EduviaChipOption(
                          value: ClassroomListFilter.all,
                          label: 'All (${classrooms.length})',
                        ),
                        EduviaChipOption(
                          value: ClassroomListFilter.active,
                          label: 'Active ($activeCount)',
                        ),
                        if (pausedCount > 0)
                          EduviaChipOption(
                            value: ClassroomListFilter.paused,
                            label: 'Paused ($pausedCount)',
                          ),
                      ],
                    ),
                  if (filtered.isEmpty)
                    EduviaEmptyState(
                      compact: true,
                      icon: Icons.search_off_rounded,
                      title: 'No matching classrooms',
                      description:
                          'Adjust your search or status filter to view other classrooms.',
                      actionLabel: 'Reset filters',
                      onAction: onResetFilters,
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
