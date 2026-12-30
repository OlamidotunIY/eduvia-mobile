/// Purpose:
///   Small reusable button/chip primitives shared across [BoardBottomOverlay] and
///   its settings modal sheet.
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

class BoardSurfaceChoiceChip extends StatelessWidget {
  const BoardSurfaceChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? pallet.primary.withValues(alpha: 0.12)
              : pallet.muted.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? pallet.primary : pallet.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? pallet.primary : pallet.foreground,
          ),
        ),
      ),
    );
  }
}

class BoardDockIconButton extends StatelessWidget {
  const BoardDockIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final double size;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: active
                ? pallet.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: active ? pallet.primary : pallet.foreground,
          ),
        ),
      ),
    );
  }
}

class BoardLiveMediaButton extends StatelessWidget {
  const BoardLiveMediaButton({
    super.key,
    required this.icon,
    required this.active,
    required this.tooltip,
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final String tooltip;
  final double size;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF10B981).withValues(alpha: 0.14)
                : pallet.muted.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: iconSize - 0.5,
            color: active ? const Color(0xFF10B981) : pallet.mutedForeground,
          ),
        ),
      ),
    );
  }
}
