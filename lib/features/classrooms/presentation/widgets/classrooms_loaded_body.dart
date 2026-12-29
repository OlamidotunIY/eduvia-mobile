/// Purpose: Web-parity Classrooms directory body backed by EduviaDataTable and rectangular ClassroomCard grid.
/// Responsibilities: Coordinates status filtering, search query forwarding, view mode switching (Table vs Card), and pagination.
/// Non-responsibilities: Does not load classrooms from network or perform RBAC checks.
/// Collaborators: EduviaDataTable, EduviaDataViewToggle, ClassroomCard, ClassroomsPage.
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/index.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_view_toggle.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_card.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ClassroomListFilter { all, active, paused, closed }

class ClassroomsLoadedBody extends StatefulWidget {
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
    this.onRefresh,
  });

  final User user;
  final List<Classroom> classrooms;
  final TextEditingController searchController;
  final ClassroomListFilter filter;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<ClassroomListFilter> onFilterChanged;
  final VoidCallback onResetFilters;
  final VoidCallback? onRefresh;

  @override
  State<ClassroomsLoadedBody> createState() => _ClassroomsLoadedBodyState();
}

class _ClassroomsLoadedBodyState extends State<ClassroomsLoadedBody> {
  EduviaDataViewMode _viewMode = EduviaDataViewMode.table;

  String _filterLabel(ClassroomListFilter f) => switch (f) {
        ClassroomListFilter.all => 'All statuses',
        ClassroomListFilter.active => 'Active',
        ClassroomListFilter.paused => 'Paused',
        ClassroomListFilter.closed => 'Closed',
      };

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    if (widget.classrooms.isEmpty) {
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
            icon: LucideIcons.graduationCap,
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

    final normalizedQuery = widget.query.trim().toLowerCase();
    final filtered = widget.classrooms.where((c) {
      final statusLower = c.status.toLowerCase();
      final matchesFilter = switch (widget.filter) {
        ClassroomListFilter.all => true,
        ClassroomListFilter.active => statusLower == 'active',
        ClassroomListFilter.paused => statusLower == 'paused',
        ClassroomListFilter.closed => statusLower == 'closed',
      };
      if (!matchesFilter) return false;
      if (normalizedQuery.isEmpty) return true;
      return c.name.toLowerCase().contains(normalizedQuery);
    }).toList(growable: false);

    final filterMenu = PopupMenuButton<ClassroomListFilter>(
      tooltip: 'Filter status',
      initialValue: widget.filter,
      onSelected: widget.onFilterChanged,
      itemBuilder: (_) => ClassroomListFilter.values
          .map(
            (f) => CheckedPopupMenuItem<ClassroomListFilter>(
              value: f,
              checked: widget.filter == f,
              child: Text(_filterLabel(f)),
            ),
          )
          .toList(),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: widget.filter != ClassroomListFilter.all
              ? pallet.primary.withValues(alpha: 0.1)
              : pallet.background,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: widget.filter != ClassroomListFilter.all
                ? pallet.primary
                : pallet.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.listFilter,
              size: 14,
              color: widget.filter != ClassroomListFilter.all
                  ? pallet.primary
                  : pallet.mutedForeground,
            ),
            const SizedBox(width: 6),
            Text(
              _filterLabel(widget.filter),
              style: textTheme.labelMedium?.copyWith(color: pallet.foreground),
            ),
          ],
        ),
      ),
    );

    final viewToggle = EduviaDataViewToggle(
      mode: _viewMode,
      onChanged: (next) => setState(() => _viewMode = next),
    );

    final columns = <EduviaDataTableColumn<Classroom>>[
      EduviaDataTableColumn<Classroom>(
        id: 'name',
        label: 'Classroom',
        minWidth: 200,
        flex: 3,
        canHide: false,
        cellBuilder: (ctx, c) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              c.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: pallet.foreground,
              ),
            ),
            Text(
              c.primaryTeacherId.isEmpty
                  ? 'No teacher assigned'
                  : 'Teacher-led classroom',
              style: textTheme.labelSmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          ],
        ),
      ),
      EduviaDataTableColumn<Classroom>(
        id: 'schedule',
        label: 'Schedule',
        minWidth: 165,
        flex: 2,
        cellBuilder: (ctx, c) {
          final days = LessonDateFormatter.formatDaysOfWeek(
            c.recurrence.daysOfWeek,
          );
          final time = LessonDateFormatter.formatClockTime(
            c.recurrence.startTime,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$days · $time',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: pallet.foreground,
                ),
              ),
              Text(
                c.recurrence.timezone,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
            ],
          );
        },
      ),
      EduviaDataTableColumn<Classroom>(
        id: 'duration',
        label: 'Duration',
        minWidth: 85,
        flex: 1,
        cellBuilder: (ctx, c) => Text(
          '${c.lessonDurationMins} min',
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<Classroom>(
        id: 'capacity',
        label: 'Capacity',
        minWidth: 95,
        flex: 1,
        cellBuilder: (ctx, c) => Text(
          c.maxStudents != null ? '${c.maxStudents} learners' : 'Open',
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<Classroom>(
        id: 'status',
        label: 'Status',
        minWidth: 95,
        flex: 1,
        cellBuilder: (ctx, c) {
          final statusLabel = c.status.isNotEmpty
              ? '${c.status[0].toUpperCase()}${c.status.substring(1)}'
              : 'Active';
          return EduviaBadge(
            label: statusLabel,
            variant: c.isActive
                ? EduviaBadgeVariant.primarySoft
                : (c.isPaused
                      ? EduviaBadgeVariant.outline
                      : EduviaBadgeVariant.secondary),
            compact: true,
          );
        },
      ),
      EduviaDataTableColumn<Classroom>(
        id: 'actions',
        label: '',
        minWidth: 44,
        flex: 0,
        canHide: false,
        alignment: Alignment.centerRight,
        cellBuilder: (ctx, c) => Icon(
          LucideIcons.chevronRight,
          size: 16,
          color: pallet.mutedForeground,
        ),
      ),
    ];

    return LayoutBuilder(
      key: const ValueKey('classrooms-loaded'),
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        final cardColumns = constraints.maxWidth >= 1040
            ? 3
            : (constraints.maxWidth >= 640 ? 2 : 1);

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            isWide ? 24 : 16,
            16,
            isWide ? 24 : 16,
            32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.user.isParent) ...[
                const EduviaInfoBanner(
                  message:
                      'Read-only summary of your children\'s classrooms and schedules.',
                ),
                const SizedBox(height: 14),
              ],
              if (_viewMode == EduviaDataViewMode.table)
                EduviaDataTable<Classroom>(
                  columns: columns,
                  items: filtered,
                  searchController: widget.searchController,
                  searchQuery: widget.query,
                  searchPlaceholder: 'Search classrooms...',
                  onSearchChanged: widget.onQueryChanged,
                  filterSlot: filterMenu,
                  onReload: widget.onRefresh,
                  viewToggle: viewToggle,
                  onRowTap: (c) => context.push(ClassroomsPaths.detail(c.id)),
                  emptyIcon: LucideIcons.searchX,
                  emptyTitle: 'No matching classrooms',
                  emptyDescription:
                      'Adjust your search or status filter to view other classrooms.',
                  emptyActionLabel: 'Reset filters',
                  onEmptyAction: widget.onResetFilters,
                )
              else ...[
                EduviaDataTableToolbar(
                  searchController: widget.searchController,
                  searchQuery: widget.query,
                  searchPlaceholder: 'Search classrooms...',
                  onSearchChanged: widget.onQueryChanged,
                  filterSlot: filterMenu,
                  onReload: widget.onRefresh,
                  viewToggle: viewToggle,
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  EduviaEmptyState(
                    compact: true,
                    icon: LucideIcons.searchX,
                    title: 'No matching classrooms',
                    description:
                        'Adjust your search or status filter to view other classrooms.',
                    actionLabel: 'Reset filters',
                    onAction: widget.onResetFilters,
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cardColumns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 222,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, index) {
                      final classroom = filtered[index];
                      return ClassroomCard(
                        classroom: classroom,
                        onTap: () =>
                            context.push(ClassroomsPaths.detail(classroom.id)),
                      );
                    },
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
