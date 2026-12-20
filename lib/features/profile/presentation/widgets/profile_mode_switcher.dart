import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Clean segmented pill toggle between Marketplace Mode and Dashboard Mode
/// shown only when the user belongs to at least one active organization.
class ProfileModeSwitcher extends StatelessWidget {
  const ProfileModeSwitcher({
    super.key,
    required this.activeMode,
    required this.onSelected,
  });

  final AppWorkspaceMode activeMode;
  final ValueChanged<AppWorkspaceMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: pallet.surfaceSubtle,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModePill(
              icon: Icons.storefront_outlined,
              label: 'Marketplace',
              selected: activeMode == AppWorkspaceMode.marketplace,
              pallet: pallet,
              onTap: () => onSelected(AppWorkspaceMode.marketplace),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModePill(
              icon: Icons.dashboard_outlined,
              label: 'Dashboard',
              selected: activeMode == AppWorkspaceMode.dashboard,
              pallet: pallet,
              onTap: () => onSelected(AppWorkspaceMode.dashboard),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.pallet,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final AppPallet pallet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? pallet.card : AppPallet.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: selected ? Border.all(color: pallet.border) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? pallet.primary : pallet.mutedForeground,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    color: selected ? pallet.foreground : pallet.mutedForeground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

/// Interactive list tile row inside a grouped settings card.
class ProfileActionRow extends StatelessWidget {
  const ProfileActionRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.destructive = false,
    this.accent = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool destructive;
  final bool accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final iconColor = destructive
        ? pallet.destructive
        : accent
        ? pallet.primary
        : pallet.foreground;
    final bgColor = destructive
        ? pallet.destructiveSoft
        : accent
        ? pallet.accent
        : pallet.muted;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: density.actionRowPadding,
        child: Row(
          children: [
            Container(
              width: density.rowIconSize,
              height: density.rowIconSize,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.labelLarge?.copyWith(
                      color: destructive
                          ? pallet.destructive
                          : pallet.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: pallet.mutedForeground,
              ),
          ],
        ),
      ),
    );
  }
}
