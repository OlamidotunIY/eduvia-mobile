import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Square tool button rendered in [BoardInstrumentDock] with optional ink dot.
class BoardDockToolButton extends StatelessWidget {
  const BoardDockToolButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    this.enabled = true,
    this.accentDot,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final bool enabled;
  final Color? accentDot;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final fg = !enabled
        ? pallet.mutedForeground.withValues(alpha: 0.45)
        : selected
        ? pallet.primaryForeground
        : pallet.foreground;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        onLongPress: enabled ? onLongPress : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: selected ? pallet.primary : AppPallet.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 18, color: fg),
              if (accentDot != null)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accentDot,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? pallet.primary : pallet.card,
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact pill segment chip used in [BoardBottomLeftHud] for Blank/Notebook.
class BoardMiniSegmentChip extends StatelessWidget {
  const BoardMiniSegmentChip({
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
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? pallet.primary : AppPallet.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? pallet.primaryForeground : pallet.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Vertical hair-line divider inside board docks and HUD bars.
class BoardDockDivider extends StatelessWidget {
  const BoardDockDivider({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: color.withValues(alpha: 0.7),
    );
  }
}
