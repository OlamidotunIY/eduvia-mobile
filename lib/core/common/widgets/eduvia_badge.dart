import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Semantic pill badge matching `eduvia-web/src/shared/ui/badge.tsx` variants.
enum EduviaBadgeVariant { primary, primarySoft, secondary, outline, destructive }

class EduviaBadge extends StatelessWidget {
  const EduviaBadge({
    super.key,
    required this.label,
    this.variant = EduviaBadgeVariant.secondary,
    this.icon,
    this.compact = false,
  });

  final String label;
  final EduviaBadgeVariant variant;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final (bg, fg, border) = switch (variant) {
      EduviaBadgeVariant.primary => (
        pallet.primary,
        pallet.primaryForeground,
        AppPallet.transparent,
      ),
      EduviaBadgeVariant.primarySoft => (
        pallet.primary.withValues(alpha: 0.12),
        pallet.primary,
        pallet.primary.withValues(alpha: 0.28),
      ),
      EduviaBadgeVariant.secondary => (
        pallet.secondary,
        pallet.secondaryForeground,
        AppPallet.transparent,
      ),
      EduviaBadgeVariant.outline => (
        AppPallet.transparent,
        pallet.foreground,
        pallet.border,
      ),
      EduviaBadgeVariant.destructive => (
        pallet.destructive.withValues(alpha: 0.12),
        pallet.destructive,
        pallet.destructive.withValues(alpha: 0.28),
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 11 : 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontSize: compact ? 11 : 12,
                color: fg,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
