import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Compact KPI tile with tabular numeric figures and optional tap interaction.
class EduviaStatTile extends StatelessWidget {
  const EduviaStatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.highlighted = false,
    this.tonal = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlighted;
  final bool tonal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      onTap: onTap,
      highlighted: highlighted,
      tonal: tonal,
      backgroundColor: highlighted ? pallet.accent : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      radius: 18,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: highlighted
                  ? pallet.primary.withValues(alpha: 0.16)
                  : (tonal ? pallet.card : pallet.muted),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              icon,
              size: 19,
              color: highlighted ? pallet.primary : pallet.foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: highlighted ? pallet.primary : pallet.foreground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                    fontWeight: FontWeight.w500,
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
