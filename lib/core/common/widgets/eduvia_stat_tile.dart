import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Editorial KPI statistic card featuring a prominent tabular figure,
/// corner icon badge, and full-width caption underneath.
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
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    final badgeBg = highlighted
        ? pallet.primary.withValues(alpha: 0.14)
        : (tonal ? pallet.card : pallet.muted);
    final iconColor = highlighted ? pallet.primary : pallet.mutedForeground;

    return EduviaCard(
      onTap: onTap,
      highlighted: highlighted,
      tonal: tonal,
      backgroundColor: highlighted
          ? pallet.primary.withValues(alpha: 0.06)
          : pallet.card,
      borderColor: highlighted
          ? pallet.primary.withValues(alpha: density.highContrast ? 0.9 : 0.35)
          : pallet.border.withValues(alpha: density.highContrast ? 1.0 : 0.55),
      padding: EdgeInsets.symmetric(
        horizontal: density.compactMode ? 12 : 16,
        vertical: density.compactMode ? 11 : 14,
      ),
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                    letterSpacing: -0.4,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: highlighted ? pallet.primary : pallet.foreground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: density.compactMode ? 28 : 32,
                height: density.compactMode ? 28 : 32,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  icon,
                  size: density.compactMode ? 15 : 17,
                  color: iconColor,
                ),
              ),
            ],
          ),
          SizedBox(height: density.compactMode ? 8 : 12),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: highlighted ? pallet.foreground : pallet.mutedForeground,
              fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
