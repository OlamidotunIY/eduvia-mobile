/// Purpose: Web-parity floating popover card container (matched corner radius, translucent border, subtle shadow).
/// Responsibilities: Wraps board/toolbar contextual menus so they render identically to Web rounded-xl popovers.
/// Non-responsibilities: Does not own popover open/close state or positioning.
/// Collaborators: BoardBottomOverlay (+ insert menu, settings popover), contextual toolbars.
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

class EduviaPopoverCard extends StatelessWidget {
  const EduviaPopoverCard({
    super.key,
    required this.child,
    this.width,
    this.padding = const EdgeInsets.all(6),
  });

  final Widget child;
  final double? width;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Material(
      color: pallet.card.withValues(alpha: 0.96),
      elevation: 12,
      shadowColor: pallet.foreground.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        width: width,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
        ),
        child: child,
      ),
    );
  }
}
