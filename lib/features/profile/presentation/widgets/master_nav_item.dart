import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:flutter/material.dart';

/// Selectable navigation item inside the Tablet Master rail.
class MasterNavItem extends StatelessWidget {
  const MasterNavItem({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ProfileSectionDescriptor item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? pallet.accent : AppPallet.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: density.compactMode
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 7)
              : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 19,
                color: selected ? pallet.primary : pallet.mutedForeground,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 13.5,
                    color: selected ? pallet.accentForeground : pallet.foreground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
