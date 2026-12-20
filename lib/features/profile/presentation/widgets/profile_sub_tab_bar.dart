import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:flutter/material.dart';

/// Horizontal scrollable pill bar for switching inner sub-tabs inside grouped
/// Profile and Organization settings panels.
class ProfileSubTabBar extends StatelessWidget {
  const ProfileSubTabBar({
    super.key,
    required this.tabs,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ProfileSubTabItem> tabs;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pallet.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                _SubTabChip(
                  tab: tabs[i],
                  selected: tabs[i].id == selectedId,
                  pallet: pallet,
                  textTheme: textTheme,
                  onTap: () => onSelected(tabs[i].id),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SubTabChip extends StatelessWidget {
  const _SubTabChip({
    required this.tab,
    required this.selected,
    required this.pallet,
    required this.textTheme,
    required this.onTap,
  });

  final ProfileSubTabItem tab;
  final bool selected;
  final AppPallet pallet;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EduviaPressable(
      onTap: onTap,
      child: Material(
        color: selected ? pallet.card : AppPallet.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: selected
                  ? Border.all(color: pallet.border.withValues(alpha: 0.75))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  tab.icon,
                  size: 16,
                  color: selected ? pallet.primary : pallet.mutedForeground,
                ),
                const SizedBox(width: 6),
                Text(
                  tab.label,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    color: selected ? pallet.foreground : pallet.mutedForeground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
