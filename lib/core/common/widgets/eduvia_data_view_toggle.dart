/// Purpose: Segmented Table / Card view switcher mirroring Web DataViewToggle.
/// Responsibilities: Renders compact two-button toggle emitting EduviaDataViewMode changes.
/// Non-responsibilities: Does not persist preference or render the underlying list/grid.
/// Collaborators: EduviaDataTable, ClassroomsLoadedBody, ParentChildrenPage.
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum EduviaDataViewMode { table, card }

class EduviaDataViewToggle extends StatelessWidget {
  const EduviaDataViewToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final EduviaDataViewMode mode;
  final ValueChanged<EduviaDataViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: pallet.muted.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: pallet.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleItem(
            icon: LucideIcons.table2,
            tooltip: 'Table view',
            selected: mode == EduviaDataViewMode.table,
            onTap: () => onChanged(EduviaDataViewMode.table),
          ),
          const SizedBox(width: 2),
          _ToggleItem(
            icon: LucideIcons.layoutGrid,
            tooltip: 'Card view',
            selected: mode == EduviaDataViewMode.card,
            onTap: () => onChanged(EduviaDataViewMode.card),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  const _ToggleItem({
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
          width: 30,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? pallet.background : AppPallet.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: selected ? Border.all(color: pallet.border) : null,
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
