import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Bordered surface card matching `eduvia-web/src/shared/ui/card.tsx`.
class EduviaCard extends StatelessWidget {
  const EduviaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.highlighted = false,
    this.header,
    this.footer,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool highlighted;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final radius = BorderRadius.circular(AppRadius.xl);
    final effectiveBorderColor =
        borderColor ??
        (highlighted ? pallet.primary.withValues(alpha: 0.45) : pallet.border);

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null) ...[
          header!,
          const SizedBox(height: 12),
        ],
        child,
        if (footer != null) ...[
          const SizedBox(height: 12),
          footer!,
        ],
      ],
    );

    return Material(
      color: backgroundColor ?? pallet.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: effectiveBorderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: body)
          : InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(padding: padding, child: body),
            ),
    );
  }
}
