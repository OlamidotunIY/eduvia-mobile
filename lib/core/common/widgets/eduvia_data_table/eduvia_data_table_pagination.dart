/// Purpose: Pagination footer matching Web DataPagination / DataTablePagination.
/// Responsibilities: Displays total item count, page-size selector, "Page X of Y", and first/prev/next/last buttons.
/// Non-responsibilities: Does not slice rows itself; triggers parent callbacks.
/// Collaborators: EduviaDataTable.
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EduviaDataTablePagination extends StatelessWidget {
  const EduviaDataTablePagination({
    super.key,
    required this.totalItems,
    required this.pageIndex,
    required this.pageSize,
    required this.onPageChanged,
    this.pageSizeOptions = const [10, 20, 50],
    this.onPageSizeChanged,
  });

  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final ValueChanged<int> onPageChanged;
  final List<int> pageSizeOptions;
  final ValueChanged<int>? onPageSizeChanged;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final pageCount = totalItems == 0 ? 1 : (totalItems / pageSize).ceil();
    final current = pageIndex.clamp(0, pageCount - 1);
    final canPrev = current > 0;
    final canNext = current < pageCount - 1;

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onPageSizeChanged != null) ...[
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: pallet.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: pageSizeOptions.contains(pageSize)
                    ? pageSize
                    : pageSizeOptions.first,
                isDense: true,
                style: textTheme.labelMedium?.copyWith(
                  color: pallet.foreground,
                ),
                items: pageSizeOptions
                    .map(
                      (size) => DropdownMenuItem<int>(
                        value: size,
                        child: Text('$size / page'),
                      ),
                    )
                    .toList(),
                onChanged: (next) {
                  if (next != null) onPageSizeChanged!(next);
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Text(
          'Page ${current + 1} of $pageCount',
          style: textTheme.labelMedium?.copyWith(
            color: pallet.foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        _NavIconButton(
          icon: LucideIcons.chevronsLeft,
          tooltip: 'First page',
          onPressed: canPrev ? () => onPageChanged(0) : null,
        ),
        const SizedBox(width: 4),
        _NavIconButton(
          icon: LucideIcons.chevronLeft,
          tooltip: 'Previous page',
          onPressed: canPrev ? () => onPageChanged(current - 1) : null,
        ),
        const SizedBox(width: 4),
        _NavIconButton(
          icon: LucideIcons.chevronRight,
          tooltip: 'Next page',
          onPressed: canNext ? () => onPageChanged(current + 1) : null,
        ),
        const SizedBox(width: 4),
        _NavIconButton(
          icon: LucideIcons.chevronsRight,
          tooltip: 'Last page',
          onPressed: canNext ? () => onPageChanged(pageCount - 1) : null,
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final summary = Text(
          '$totalItems total item${totalItems == 1 ? '' : 's'}',
          style: textTheme.labelSmall?.copyWith(
            color: pallet.mutedForeground,
          ),
        );

        if (constraints.maxWidth >= 520) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [summary, controls],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            summary,
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: controls),
          ],
        );
      },
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        foregroundColor: pallet.foreground,
        disabledForegroundColor: pallet.mutedForeground.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: pallet.border),
        ),
      ),
      icon: Icon(icon, size: 15),
    );
  }
}
