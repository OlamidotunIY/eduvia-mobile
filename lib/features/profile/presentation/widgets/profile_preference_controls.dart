import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:flutter/material.dart';

/// Shared switch row styled cleanly inside an [EduviaGroupedCard].
class ProfileSwitchRow extends StatelessWidget {
  const ProfileSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.badge,
    this.loading = false,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? badge;
  final bool loading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: (loading || !enabled) ? null : () => onChanged(!value),
      child: Padding(
        padding: density.actionRowPadding,
        child: Row(
          children: [
            Container(
              width: density.rowIconSize,
              height: density.rowIconSize,
              decoration: BoxDecoration(
                color: value ? pallet.accent : pallet.muted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(
                icon,
                size: 18,
                color: value ? pallet.primary : pallet.foreground,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        title,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ?badge,
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (loading)
              RepaintBoundary(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: pallet.primary,
                  ),
                ),
              )
            else
              Switch.adaptive(
                value: value,
                onChanged: enabled ? onChanged : null,
                activeTrackColor: pallet.primary,
              ),
          ],
        ),
      ),
    );
  }
}

/// Shared labeled dropdown selector used across Profile preference cards.
class ProfileLabeledDropdown extends StatelessWidget {
  const ProfileLabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final List<SettingsCatalogOption> options;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey('${label}_$value'),
          initialValue: matchCatalogValue(value, options),
          isExpanded: true,
          onChanged: enabled ? onChanged : null,
          decoration: const InputDecoration(
            isDense: true,
          ).applyDefaults(context.inputStyles.outlined),
          style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
          items: [
            for (final opt in options)
              DropdownMenuItem<String>(
                value: opt.value,
                child: Text(
                  opt.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

String? matchCatalogValue(
  String? current,
  List<SettingsCatalogOption> options,
) {
  if (current == null || current.isEmpty) return null;
  for (final opt in options) {
    if (opt.value == current) return opt.value;
  }
  return null;
}
