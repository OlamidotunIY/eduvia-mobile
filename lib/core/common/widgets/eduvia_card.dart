import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Surface card with clean border separation by default, or [borderless] mode
/// that blends into the page background with zero border, zero outer padding
/// (unless [padding] is specified), and zero shadow/glow.
class EduviaCard extends StatelessWidget {
  const EduviaCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.highlighted = false,
    this.tonal = false,
    this.borderless = false,
    this.header,
    this.footer,
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool highlighted;
  final bool tonal;
  final bool borderless;
  final Widget? header;
  final Widget? footer;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final borderRadius = BorderRadius.circular(radius);

    final effectivePadding =
        padding ?? (borderless ? EdgeInsets.zero : density.cardPadding);

    final resolvedColor =
        backgroundColor ??
        (borderless
            ? AppPallet.transparent
            : tonal
            ? (highlighted ? pallet.accent : pallet.muted)
            : pallet.card);

    final BorderSide side;
    if (borderless || (tonal && !density.highContrast)) {
      side = borderColor != null
          ? BorderSide(color: borderColor!, width: density.borderWidth)
          : BorderSide.none;
    } else {
      side = BorderSide(
        width: density.borderWidth,
        color:
            borderColor ??
            (highlighted
                ? pallet.primary.withValues(alpha: density.highContrast ? 0.9 : 0.45)
                : pallet.border),
      );
    }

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

    final card = Material(
      color: resolvedColor,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: side,
      ),
      clipBehavior: borderless ? Clip.none : Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: effectivePadding, child: body)
          : InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: Padding(padding: effectivePadding, child: body),
            ),
    );

    return EduviaPressable(onTap: onTap, child: card);
  }
}

/// Grouped container uniting related items with soft hairlines.
/// When [borderless] is true, items sit directly on the page background with
/// zero outer border and edge-to-edge dividers.
class EduviaGroupedCard extends StatelessWidget {
  const EduviaGroupedCard({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.borderless = false,
    this.radius = 16,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final bool borderless;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;

    return EduviaCard(
      borderless: borderless,
      radius: radius,
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: density.dividerThickness,
                indent: borderless ? 0 : 16,
                endIndent: borderless ? 0 : 16,
                color: density.highContrast
                    ? pallet.border
                    : pallet.border.withValues(alpha: 0.6),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}
