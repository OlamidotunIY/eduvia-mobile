/// Purpose:
///   Small floating chrome pills rendered over the full-bleed lesson board canvas.
///
/// Responsibilities:
///   - Top-left circular back button pill with adaptive light/dark canvas contrast.
///   - Centered read-only status badge (`Teach mode · View only` / `Locked · View only`).
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class BoardFloatingBackButton extends StatelessWidget {
  const BoardFloatingBackButton({
    super.key,
    required this.isDarkCanvas,
    required this.onTap,
  });

  final bool isDarkCanvas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Positioned(
      top: 12,
      left: 12,
      child: SafeArea(
        bottom: false,
        child: Material(
          color: isDarkCanvas
              ? const Color(0xFF141820).withValues(alpha: 0.82)
              : pallet.card.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(999),
          elevation: 4,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDarkCanvas
                      ? Colors.white.withValues(alpha: 0.14)
                      : pallet.border,
                ),
              ),
              child: Icon(
                LucideIcons.arrowLeft,
                size: 18,
                color: isDarkCanvas ? Colors.white : pallet.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BoardReadOnlyBanner extends StatelessWidget {
  const BoardReadOnlyBanner({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Positioned(
      top: 14,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: pallet.card.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: pallet.border),
            ),
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
