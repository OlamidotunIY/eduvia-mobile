import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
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

enum ClassroomViewMode { table, card }

/// Web-aligned Classrooms directory body featuring DataToolbar (Filter, Search,
/// Refresh, Column Settings, Table/Card view toggle) + DataTable and Card Grid.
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
  ClassroomViewMode _viewMode = ClassroomViewMode.table;
  final Set<String> _hiddenColumns = <String>{};

  bool _colVisible(String id) => !_hiddenColumns.contains(id);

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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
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

                  // Web-aligned DataToolbar
                  _buildToolbar(context, pallet, isWide),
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
                  else if (_viewMode == ClassroomViewMode.table)
                    _buildDataTable(context, pallet, textTheme, filtered)
                  else
                    _ClassroomResponsiveGrid(
                      columns: cardColumns,
                      classrooms: filtered,
                      onOpen: (classroom) =>
                          context.push(ClassroomsPaths.detail(classroom.id)),
                    ),

                  if (filtered.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${filtered.length} total classroom${filtered.length == 1 ? '' : 's'}',
                      style: textTheme.labelSmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildToolbar(BuildContext context, AppPallet pallet, bool isWide) {
    final searchField = SizedBox(
      height: 38,
      child: TextField(
        controller: widget.searchController,
        onChanged: widget.onQueryChanged,
        textInputAction: TextInputAction.search,
        style: Theme.of(context).textTheme.bodySmall,
        decoration: InputDecoration(
          hintText: 'Search classrooms...',
          prefixIcon: const Icon(LucideIcons.search, size: 15),
          prefixIconConstraints: const BoxConstraints(minWidth: 34),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          filled: true,
          fillColor: pallet.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(color: pallet.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(color: pallet.border),
          ),
          suffixIcon: widget.query.isNotEmpty
              ? IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                  onPressed: () {
                    widget.searchController.clear();
                    widget.onQueryChanged('');
                  },
                  icon: const Icon(LucideIcons.x, size: 14),
                )
              : null,
        ),
      ),
    );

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
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: widget.filter != ClassroomListFilter.all
              ? pallet.primary.withValues(alpha: 0.1)
              : pallet.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: widget.filter != ClassroomListFilter.all
                ? pallet.primary.withValues(alpha: 0.4)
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
              widget.filter == ClassroomListFilter.all
                  ? 'Filter'
                  : _filterLabel(widget.filter),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: widget.filter != ClassroomListFilter.all
                        ? pallet.primary
                        : pallet.foreground,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronDown,
              size: 13,
              color: pallet.mutedForeground,
            ),
          ],
        ),
      ),
    );

    final refreshBtn = _ToolbarIconBtn(
      icon: LucideIcons.refreshCw,
      tooltip: 'Refresh',
      onTap: widget.onRefresh,
    );

    final columnSettingsBtn = _viewMode == ClassroomViewMode.table
        ? PopupMenuButton<String>(
            tooltip: 'Toggle columns',
            onSelected: (col) => setState(() {
              if (_hiddenColumns.contains(col)) {
                _hiddenColumns.remove(col);
              } else {
                _hiddenColumns.add(col);
              }
            }),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'schedule',
                checked: _colVisible('schedule'),
                child: const Text('Schedule'),
              ),
              CheckedPopupMenuItem(
                value: 'duration',
                checked: _colVisible('duration'),
                child: const Text('Duration'),
              ),
              CheckedPopupMenuItem(
                value: 'capacity',
                checked: _colVisible('capacity'),
                child: const Text('Capacity'),
              ),
              CheckedPopupMenuItem(
                value: 'status',
                checked: _colVisible('status'),
                child: const Text('Status'),
              ),
            ],
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: pallet.card,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: pallet.border),
              ),
              child: Icon(
                LucideIcons.settings2,
                size: 15,
                color: pallet.foreground,
              ),
            ),
          )
        : null;

    final viewToggle = Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: pallet.muted,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: pallet.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewToggleBtn(
            icon: LucideIcons.table2,
            tooltip: 'Table view',
            selected: _viewMode == ClassroomViewMode.table,
            onTap: () => setState(() => _viewMode = ClassroomViewMode.table),
          ),
          _ViewToggleBtn(
            icon: LucideIcons.layoutGrid,
            tooltip: 'Card view',
            selected: _viewMode == ClassroomViewMode.card,
            onTap: () => setState(() => _viewMode = ClassroomViewMode.card),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        children: [
          filterMenu,
          const SizedBox(width: 8),
          SizedBox(width: 240, child: searchField),
          const Spacer(),
          refreshBtn,
          if (columnSettingsBtn != null) ...[
            const SizedBox(width: 6),
            columnSettingsBtn,
          ],
          const SizedBox(width: 6),
          viewToggle,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: searchField),
            const SizedBox(width: 6),
            refreshBtn,
            if (columnSettingsBtn != null) ...[
              const SizedBox(width: 6),
              columnSettingsBtn,
            ],
            const SizedBox(width: 6),
            viewToggle,
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              filterMenu,
              if (widget.filter != ClassroomListFilter.all) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: pallet.destructive,
                  ),
                  onPressed: widget.onResetFilters,
                  icon: const Icon(LucideIcons.x, size: 13),
                  label: const Text('Clear filter', style: TextStyle(fontSize: 12)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDataTable(
    BuildContext context,
    AppPallet pallet,
    TextTheme textTheme,
    List<Classroom> rows,
  ) {
    final columns = <DataColumn>[
      const DataColumn(label: Text('Classroom')),
      if (_colVisible('schedule')) const DataColumn(label: Text('Schedule')),
      if (_colVisible('duration')) const DataColumn(label: Text('Duration')),
      if (_colVisible('capacity')) const DataColumn(label: Text('Capacity')),
      if (_colVisible('status')) const DataColumn(label: Text('Status')),
      const DataColumn(label: Text('')),
    ];

    return Container(
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: pallet.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 42,
          dataRowMinHeight: 54,
          dataRowMaxHeight: 62,
          horizontalMargin: 14,
          columnSpacing: 18,
          headingRowColor: WidgetStatePropertyAll(
            pallet.muted.withValues(alpha: 0.65),
          ),
          headingTextStyle: textTheme.labelMedium?.copyWith(
            color: pallet.mutedForeground,
            fontWeight: FontWeight.w600,
          ),
          columns: columns,
          rows: rows.map((c) {
            final days = LessonDateFormatter.formatDaysOfWeek(
              c.recurrence.daysOfWeek,
            );
            final time = LessonDateFormatter.formatClockTime(
              c.recurrence.startTime,
            );
            final statusLabel = c.status.isNotEmpty
                ? '${c.status[0].toUpperCase()}${c.status.substring(1)}'
                : 'Active';

            return DataRow(
              onSelectChanged: (_) =>
                  context.push(ClassroomsPaths.detail(c.id)),
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        c.name,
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
                if (_colVisible('schedule'))
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$days · $time',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: pallet.foreground,
                          ),
                        ),
                        Text(
                          'Weekly',
                          style: textTheme.labelSmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_colVisible('duration'))
                  DataCell(
                    Text(
                      '${c.lessonDurationMins} min',
                      style: textTheme.bodySmall,
                    ),
                  ),
                if (_colVisible('capacity'))
                  DataCell(
                    Text(
                      c.maxStudents != null
                          ? '${c.maxStudents} learners'
                          : 'Not capped',
                      style: textTheme.bodySmall,
                    ),
                  ),
                if (_colVisible('status'))
                  DataCell(
                    EduviaBadge(
                      label: statusLabel,
                      variant: c.isActive
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.outline,
                      compact: true,
                    ),
                  ),
                DataCell(
                  Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            );
          }).toList(growable: false),
        ),
      ),
    );
  }
}

class _ToolbarIconBtn extends StatelessWidget {
  const _ToolbarIconBtn({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: pallet.card,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: pallet.border),
          ),
          child: Icon(icon, size: 15, color: pallet.foreground),
        ),
      ),
    );
  }
}

class _ViewToggleBtn extends StatelessWidget {
  const _ViewToggleBtn({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 30,
          decoration: BoxDecoration(
            color: selected ? pallet.card : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            icon,
            size: 15,
            color: selected ? pallet.foreground : pallet.mutedForeground,
          ),
        ),
      ),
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
