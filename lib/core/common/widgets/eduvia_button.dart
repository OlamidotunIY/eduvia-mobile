import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Semantic button variants aligned with `eduvia-web` buttonVariants.
enum EduviaButtonVariant { primary, secondary, outline, ghost, destructive }

/// Size presets matching web button heights while staying touch-friendly.
enum EduviaButtonSize { sm, md }

/// Reusable themed button used across Eduvia screens and forms.
class EduviaButton extends StatelessWidget {
  const EduviaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = EduviaButtonVariant.primary,
    this.size = EduviaButtonSize.md,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final EduviaButtonVariant variant;
  final EduviaButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final String? loadingLabel;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final buttonStyles = context.buttonStyles;
    final action = isLoading ? null : onPressed;

    final spinnerColor = switch (variant) {
      EduviaButtonVariant.primary => pallet.primaryForeground,
      EduviaButtonVariant.secondary => pallet.secondaryForeground,
      EduviaButtonVariant.outline ||
      EduviaButtonVariant.ghost => pallet.foreground,
      EduviaButtonVariant.destructive => pallet.destructive,
    };

    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: spinnerColor,
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: size == EduviaButtonSize.sm ? 16 : 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            isLoading ? (loadingLabel ?? label) : label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    final minSize = size == EduviaButtonSize.sm
        ? const Size(0, 40)
        : const Size(0, 48);
    final padding = size == EduviaButtonSize.sm
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 12);

    ButtonStyle sized(ButtonStyle base) => base.copyWith(
      minimumSize: WidgetStatePropertyAll(minSize),
      padding: WidgetStatePropertyAll(padding),
    );

    final widget = switch (variant) {
      EduviaButtonVariant.primary => FilledButton(
        style: sized(buttonStyles.defaultStyle),
        onPressed: action,
        child: content,
      ),
      EduviaButtonVariant.secondary => FilledButton(
        style: sized(buttonStyles.secondary),
        onPressed: action,
        child: content,
      ),
      EduviaButtonVariant.outline => OutlinedButton(
        style: sized(buttonStyles.outline),
        onPressed: action,
        child: content,
      ),
      EduviaButtonVariant.ghost => TextButton(
        style: sized(buttonStyles.ghost),
        onPressed: action,
        child: content,
      ),
      EduviaButtonVariant.destructive => FilledButton(
        style: sized(buttonStyles.destructive),
        onPressed: action,
        child: content,
      ),
    };

    if (!fullWidth) return widget;
    return SizedBox(width: double.infinity, child: widget);
  }
}
