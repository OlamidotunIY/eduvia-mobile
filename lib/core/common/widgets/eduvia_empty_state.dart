import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Borderless, calm empty-state panel with generous spacing and next-step CTA.
class EduviaEmptyState extends StatelessWidget {
  const EduviaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: EduviaCard(
          borderless: true,
          radius: compact ? 20 : 24,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 22 : 28,
            vertical: compact ? 24 : 32,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: compact ? 48 : 58,
                  height: compact ? 48 : 58,
                  decoration: BoxDecoration(
                    color: pallet.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: compact ? 22 : 26,
                    color: pallet.primary,
                  ),
                ),
                SizedBox(height: compact ? 14 : 18),
                Text(
                  title,
                  style: compact
                      ? textTheme.titleMedium
                      : textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (actionLabel != null && onAction != null) ...[
                  SizedBox(height: compact ? 16 : 22),
                  EduviaButton(
                    label: actionLabel!,
                    variant: EduviaButtonVariant.secondary,
                    size: EduviaButtonSize.sm,
                    fullWidth: false,
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
