import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Muted or primary-tinted informational notice banner for read-only hints,
/// role boundaries (e.g. "Managed on web"), and live board locks.
class EduviaInfoBanner extends StatelessWidget {
  const EduviaInfoBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
    this.title,
    this.highlighted = false,
  });

  final String message;
  final IconData icon;
  final String? title;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final bg = highlighted
        ? pallet.primary.withValues(alpha: 0.08)
        : pallet.muted;
    final border = highlighted
        ? pallet.primary.withValues(alpha: 0.25)
        : pallet.border;
    final iconColor = highlighted ? pallet.primary : pallet.mutedForeground;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(title!, style: textTheme.labelLarge),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(
                    color: highlighted ? pallet.foreground : pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
