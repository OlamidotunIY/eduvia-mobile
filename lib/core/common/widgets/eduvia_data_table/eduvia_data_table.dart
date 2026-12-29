/// Purpose: Full-width, Web-parity paginated DataTable widget for Eduvia Mobile.
/// Responsibilities: Mirrors eduvia-web's DataTable (no outer card wrapper, rounded muted header strip, crisp visible row/bottom borders, column visibility menu, horizontal overflow safety while filling 100% width on tablets, and pagination footer).
/// Non-responsibilities: Does not fetch remote data or own domain filtering logic.
/// Collaborators: EduviaDataTableColumn, EduviaDataTableToolbar, EduviaDataTablePagination, EduviaEmptyState.
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table_column.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table_pagination.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table_toolbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EduviaDataTable<T> extends StatefulWidget {
  const EduviaDataTable({
    super.key,
    required this.columns,
    required this.items,
    this.onRowTap,
    this.searchController,
    this.searchQuery = '',
    this.searchPlaceholder = 'Search...',
    this.onSearchChanged,
    this.filterSlot,
    this.onReload,
    this.isReloading = false,
    this.viewToggle,
    this.toolbarActions,
    this.emptyIcon = LucideIcons.inbox,
    this.emptyTitle = 'No results',
    this.emptyDescription = 'Nothing matches the current filters.',
    this.emptyActionLabel,
    this.onEmptyAction,
    this.enableColumnVisibility = true,
    this.initialPageSize = 10,
    this.showToolbar = true,
  });

  final List<EduviaDataTableColumn<T>> columns;
  final List<T> items;
  final ValueChanged<T>? onRowTap;
  final TextEditingController? searchController;
  final String searchQuery;
  final String searchPlaceholder;
  final ValueChanged<String>? onSearchChanged;
  final Widget? filterSlot;
  final VoidCallback? onReload;
  final bool isReloading;
  final Widget? viewToggle;
  final Widget? toolbarActions;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyDescription;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final bool enableColumnVisibility;
  final int initialPageSize;
  final bool showToolbar;

  @override
  State<EduviaDataTable<T>> createState() => _EduviaDataTableState<T>();
}

class _EduviaDataTableState<T> extends State<EduviaDataTable<T>> {
  final Set<String> _hiddenColumns = <String>{};
  int _pageIndex = 0;
  late int _pageSize;

  @override
  void initState() {
    super.initState();
    _pageSize = widget.initialPageSize;
  }

  @override
  void didUpdateWidget(covariant EduviaDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final maxPage = widget.items.isEmpty
        ? 0
        : ((widget.items.length - 1) ~/ _pageSize);
    if (_pageIndex > maxPage) {
      _pageIndex = maxPage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final visibleCols = widget.columns
        .where((c) => !_hiddenColumns.contains(c.id))
        .toList(growable: false);

    final hideableCols = widget.columns.where((c) => c.canHide).toList();
    final settingsMenu = widget.enableColumnVisibility && hideableCols.isNotEmpty
        ? PopupMenuButton<String>(
            tooltip: 'Toggle columns',
            onSelected: (colId) {
              setState(() {
                if (_hiddenColumns.contains(colId)) {
                  _hiddenColumns.remove(colId);
                } else if (visibleCols.length > 1) {
                  _hiddenColumns.add(colId);
                }
              });
            },
            itemBuilder: (_) => hideableCols
                .map(
                  (c) => CheckedPopupMenuItem<String>(
                    value: c.id,
                    checked: !_hiddenColumns.contains(c.id),
                    child: Text(c.label),
                  ),
                )
                .toList(),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: pallet.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.slidersHorizontal,
                    size: 14,
                    color: pallet.mutedForeground,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Columns',
                    style: textTheme.labelMedium?.copyWith(
                      color: pallet.foreground,
                    ),
                  ),
                ],
              ),
            ),
          )
        : null;

    final start = (_pageIndex * _pageSize).clamp(0, widget.items.length);
    final end = (start + _pageSize).clamp(0, widget.items.length);
    final pageItems = widget.items.sublist(start, end);

    final minTableWidth = visibleCols.fold<double>(
      0,
      (sum, col) => sum + col.minWidth,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showToolbar) ...[
          EduviaDataTableToolbar(
            searchController: widget.searchController,
            searchQuery: widget.searchQuery,
            searchPlaceholder: widget.searchPlaceholder,
            onSearchChanged: widget.onSearchChanged,
            filterSlot: widget.filterSlot,
            onReload: widget.onReload,
            isReloading: widget.isReloading,
            settingsMenu: settingsMenu,
            viewToggle: widget.viewToggle,
            trailingActions: widget.toolbarActions,
          ),
          const SizedBox(height: 14),
        ],

        // Bare Web-parity table with crisp borders (no outer Card box)
        LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = constraints.maxWidth > minTableWidth
                ? constraints.maxWidth
                : minTableWidth;

            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: pallet.border, width: 1.2),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Rounded muted header row matching Web
                      Container(
                        decoration: BoxDecoration(
                          color: pallet.muted.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: pallet.border, width: 0.8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            for (final col in visibleCols)
                              Expanded(
                                flex: col.flex,
                                child: Align(
                                  alignment: col.alignment,
                                  child: Text(
                                    col.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: pallet.mutedForeground,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (pageItems.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: EduviaEmptyState(
                            compact: true,
                            icon: widget.emptyIcon,
                            title: widget.emptyTitle,
                            description: widget.emptyDescription,
                            actionLabel: widget.emptyActionLabel,
                            onAction: widget.onEmptyAction,
                          ),
                        )
                      else
                        for (var i = 0; i < pageItems.length; i++)
                          InkWell(
                            onTap: widget.onRowTap == null
                                ? null
                                : () => widget.onRowTap!(pageItems[i]),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                border: i == pageItems.length - 1
                                    ? null
                                    : Border(
                                        bottom: BorderSide(
                                          color: pallet.border,
                                          width: 0.9,
                                        ),
                                      ),
                              ),
                              child: Row(
                                children: [
                                  for (final col in visibleCols)
                                    Expanded(
                                      flex: col.flex,
                                      child: Align(
                                        alignment: col.alignment,
                                        child: col.cellBuilder(
                                          context,
                                          pageItems[i],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        EduviaDataTablePagination(
          totalItems: widget.items.length,
          pageIndex: _pageIndex,
          pageSize: _pageSize,
          onPageChanged: (next) => setState(() => _pageIndex = next),
          onPageSizeChanged: (nextSize) => setState(() {
            _pageSize = nextSize;
            _pageIndex = 0;
          }),
        ),
      ],
    );
  }
}
