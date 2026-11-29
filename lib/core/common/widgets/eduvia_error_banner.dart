import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Soft borderless inline alert strip for partial or recoverable failures.
class EduviaErrorBanner extends StatelessWidget {
  const EduviaErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.onDismiss,
    this.title = 'Unable to load content',
    this.retryLabel = 'Try again',
  });

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  final String title;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: pallet.destructiveSoft.withValues(
            alpha: pallet.isDark ? 0.65 : 0.72,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: pallet.card,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 18,
                color: pallet.destructiveForeground,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.labelLarge?.copyWith(
                      color: pallet.destructiveForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.foreground,
                    ),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 10),
                    EduviaButton(
                      label: retryLabel,
                      icon: Icons.refresh_rounded,
                      variant: EduviaButtonVariant.secondary,
                      size: EduviaButtonSize.sm,
                      fullWidth: false,
                      onPressed: onRetry,
                    ),
                  ],
                ],
              ),
            ),
            if (onDismiss != null)
              Semantics(
                button: true,
                label: 'Dismiss error',
                child: IconButton(
                  onPressed: onDismiss,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: pallet.mutedForeground,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
