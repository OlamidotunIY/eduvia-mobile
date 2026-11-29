import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Soft borderless informational notice strip for read-only hints,
/// role boundaries, and live board locks.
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

    final bg = highlighted ? pallet.accent : pallet.muted;
    final iconColor = highlighted ? pallet.primary : pallet.mutedForeground;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: pallet.card,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 12),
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
                    height: 1.45,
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
