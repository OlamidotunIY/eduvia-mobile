/// Purpose: Web-parity DataTable toolbar (Filter, Search, Reload, Column Settings, View Toggle, Actions).
/// Responsibilities: Renders responsive single-row (tablet/wide) or wrapped (phone) toolbar matching Web DataToolbar.
/// Non-responsibilities: Does not own filtering or pagination state; delegates callbacks upward.
/// Collaborators: EduviaDataTable, EduviaDataViewToggle.
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EduviaDataTableToolbar extends StatelessWidget {
  const EduviaDataTableToolbar({
    super.key,
    this.searchController,
    this.searchQuery = '',
    this.searchPlaceholder = 'Search...',
    this.onSearchChanged,
    this.filterSlot,
    this.onReload,
    this.isReloading = false,
    this.settingsMenu,
    this.viewToggle,
    this.trailingActions,
  });

  final TextEditingController? searchController;
  final String searchQuery;
  final String searchPlaceholder;
  final ValueChanged<String>? onSearchChanged;
  final Widget? filterSlot;
  final VoidCallback? onReload;
  final bool isReloading;
  final Widget? settingsMenu;
  final Widget? viewToggle;
  final Widget? trailingActions;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final searchBox = onSearchChanged == null
        ? null
        : SizedBox(
            height: 36,
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              textInputAction: TextInputAction.search,
              style: textTheme.bodySmall,
              decoration: InputDecoration(
                hintText: searchPlaceholder,
                prefixIcon: const Icon(LucideIcons.search, size: 15),
                prefixIconConstraints: const BoxConstraints(minWidth: 34),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                filled: true,
                fillColor: pallet.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: pallet.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: pallet.border),
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: () {
                          searchController?.clear();
                          onSearchChanged?.call('');
                        },
                        icon: const Icon(LucideIcons.x, size: 14),
                      )
                    : null,
              ),
            ),
          );

    final reloadBtn = onReload == null
        ? null
        : IconButton(
            tooltip: 'Refresh',
            onPressed: isReloading ? null : onReload,
            style: IconButton.styleFrom(
              minimumSize: const Size(36, 36),
              padding: EdgeInsets.zero,
              foregroundColor: pallet.mutedForeground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: pallet.border),
              ),
            ),
            icon: isReloading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.refreshCw, size: 15),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 620;
        if (isWide) {
          return Row(
            children: [
              if (filterSlot != null) ...[
                filterSlot!,
                const SizedBox(width: 8),
              ],
              if (searchBox != null) SizedBox(width: 240, child: searchBox),
              const Spacer(),
              if (reloadBtn != null) ...[
                reloadBtn,
                const SizedBox(width: 6),
              ],
              if (settingsMenu != null) ...[
                settingsMenu!,
                const SizedBox(width: 6),
              ],
              if (viewToggle != null) ...[
                viewToggle!,
                if (trailingActions != null) const SizedBox(width: 8),
              ],
              ?trailingActions,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (searchBox != null) Expanded(child: searchBox),
                if (searchBox == null) const Spacer(),
                if (reloadBtn != null) ...[
                  const SizedBox(width: 6),
                  reloadBtn,
                ],
                if (settingsMenu != null) ...[
                  const SizedBox(width: 6),
                  settingsMenu!,
                ],
                if (viewToggle != null) ...[
                  const SizedBox(width: 6),
                  viewToggle!,
                ],
              ],
            ),
            if (filterSlot != null || trailingActions != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ?filterSlot,
                  ?trailingActions,
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
