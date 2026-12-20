import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:flutter/material.dart';

/// Top bar above the Tablet Detail canvas displaying the selected section's
/// icon, title, subtitle, and optional contextual popout route button.
class TabletDetailTopBar extends StatelessWidget {
  const TabletDetailTopBar({
    super.key,
    required this.descriptor,
  });

  final ProfileSectionDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: density.compactMode
          ? const EdgeInsets.fromLTRB(20, 11, 20, 9)
          : const EdgeInsets.fromLTRB(28, 18, 28, 14),
      decoration: BoxDecoration(
        color: pallet.background,
        border: Border(
          bottom: BorderSide(
            width: density.borderWidth,
            color: density.highContrast
                ? pallet.border
                : pallet.border.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: pallet.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(descriptor.icon, size: 19, color: pallet.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(descriptor.title, style: textTheme.headlineSmall),
                const SizedBox(height: 2),
                Text(
                  descriptor.subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
