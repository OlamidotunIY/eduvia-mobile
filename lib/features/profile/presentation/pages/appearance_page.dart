import 'package:eduvia_mobile/core/common/cubits/app_theme/app_theme_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Appearance & Accessibility page featuring interactive Light / Dark / System
/// preview cards and motion/density toggles.
class AppearancePage extends StatefulWidget {
  const AppearancePage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  Future<void> _selectTheme(ThemeMode mode) async {
    await context.read<AppThemeCubit>().setTheme(mode);
    if (!mounted) return;
    final settingsState = context.read<UserSettingsCubit>().state;
    final currentAppearance = settingsState is UserSettingsLoaded
        ? settingsState.settings.appearance
        : const AppearanceSettings();

    final nextAppearance = currentAppearance.copyWith(
      theme: AppThemeCubit.wireName(mode),
    );
    await context.read<UserSettingsCubit>().patchSettings(
      {'appearance': nextAppearance.toJson()},
      optimistic: settingsState is UserSettingsLoaded
          ? settingsState.settings.copyWith(appearance: nextAppearance)
          : null,
    );
  }

  Future<void> _updateAccessibility(AppearanceSettings nextAppearance) async {
    final themeCubit = context.read<AppThemeCubit>();
    await themeCubit.setAccessibility(
      compactMode: nextAppearance.compactMode,
      reducedMotion: nextAppearance.reducedMotion,
      highContrast: nextAppearance.highContrast,
    );
    if (!mounted) return;
    final cubit = context.read<UserSettingsCubit>();
    final state = cubit.state;
    final ok = await cubit.patchSettings(
      {'appearance': nextAppearance.toJson()},
      optimistic: state is UserSettingsLoaded
          ? state.settings.copyWith(appearance: nextAppearance)
          : null,
    );
    if (!ok && mounted) {
      showSnackBar(context, 'Failed to save accessibility preferences.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final visual = context.watch<AppThemeCubit>().state;
    final density = context.visualDensity;
    final activeTheme = visual.themeMode;
    final appearance = AppearanceSettings(
      theme: AppThemeCubit.wireName(activeTheme),
      compactMode: visual.compactMode,
      reducedMotion: visual.reducedMotion,
      highContrast: visual.highContrast,
    );

    return ProfileSubPageScaffold(
      title: 'Appearance & accessibility',
      subtitle: 'Choose your theme mode and display comfort preferences',
      embedded: widget.embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EduviaSectionHeader(
            title: 'Theme',
            subtitle: 'Select how Eduvia looks across classrooms and workspace',
          ),
          SizedBox(height: density.compactMode ? 10 : 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final useRow = constraints.maxWidth >= 340;
              final gap = density.itemGap;
              final cards = [
                _ThemePreviewCard(
                  mode: ThemeMode.light,
                  label: 'Light',
                  description: 'Crisp bright surface',
                  selected: activeTheme == ThemeMode.light,
                  onTap: () => _selectTheme(ThemeMode.light),
                ),
                _ThemePreviewCard(
                  mode: ThemeMode.dark,
                  label: 'Dark',
                  description: 'Low-light contrast',
                  selected: activeTheme == ThemeMode.dark,
                  onTap: () => _selectTheme(ThemeMode.dark),
                ),
                _ThemePreviewCard(
                  mode: ThemeMode.system,
                  label: 'System',
                  description: 'Matches device',
                  selected: activeTheme == ThemeMode.system,
                  onTap: () => _selectTheme(ThemeMode.system),
                ),
              ];

              if (useRow) {
                return Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) SizedBox(width: gap),
                      Expanded(child: cards[i]),
                    ],
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) SizedBox(height: gap),
                    cards[i],
                  ],
                ],
              );
            },
          ),
          SizedBox(height: density.sectionGap + 2),
          const EduviaSectionHeader(
            title: 'Accessibility',
            subtitle: 'Visual clarity, layout density & animation comfort',
          ),
          SizedBox(height: density.compactMode ? 8 : 10),
          EduviaGroupedCard(
            children: [
              _AccessibilitySwitchRow(
                icon: Icons.view_compact_outlined,
                title: 'Compact density',
                subtitle: 'Tighter spacing for lists and workspace cards',
                value: appearance.compactMode,
                onChanged: (v) => _updateAccessibility(
                  appearance.copyWith(compactMode: v),
                ),
              ),
              _AccessibilitySwitchRow(
                icon: Icons.animation_outlined,
                title: 'Reduce motion',
                subtitle: 'Minimize screen transitions and animated effects',
                value: appearance.reducedMotion,
                onChanged: (v) => _updateAccessibility(
                  appearance.copyWith(reducedMotion: v),
                ),
              ),
              _AccessibilitySwitchRow(
                icon: Icons.contrast_rounded,
                title: 'High contrast borders',
                subtitle: 'Stronger visual separation around controls and cards',
                value: appearance.highContrast,
                onChanged: (v) => _updateAccessibility(
                  appearance.copyWith(highContrast: v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.mode,
    required this.label,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return EduviaPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: density.reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? pallet.accent : pallet.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? pallet.primary : pallet.border,
            width: selected ? 2 : density.borderWidth,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: pallet.primary.withValues(alpha: 0.14),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(density.compactMode ? 9 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: density.compactMode ? 1.55 : 1.35,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: _MiniThemeMock(mode: mode),
                  ),
                ),
                SizedBox(height: density.compactMode ? 8 : 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected
                              ? pallet.accentForeground
                              : pallet.foreground,
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: selected
                          ? Container(
                              key: const ValueKey('checked'),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: pallet.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: pallet.primaryForeground,
                              ),
                            )
                          : Container(
                              key: const ValueKey('unchecked'),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: pallet.border,
                                  width: 1.5,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniThemeMock extends StatelessWidget {
  const _MiniThemeMock({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    if (mode == ThemeMode.system) {
      return const Row(
        children: [
          Expanded(child: _MiniMockCanvas(pallet: AppPallet.light)),
          Expanded(child: _MiniMockCanvas(pallet: AppPallet.dark)),
        ],
      );
    }
    return _MiniMockCanvas(
      pallet: mode == ThemeMode.dark ? AppPallet.dark : AppPallet.light,
    );
  }
}

class _MiniMockCanvas extends StatelessWidget {
  const _MiniMockCanvas({required this.pallet});

  final AppPallet pallet;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pallet.background,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: pallet.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: pallet.foreground.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: pallet.card,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: pallet.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: pallet.foreground.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 28,
                        height: 4,
                        decoration: BoxDecoration(
                          color: pallet.mutedForeground.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 26,
                    height: 8,
                    decoration: BoxDecoration(
                      color: pallet.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessibilitySwitchRow extends StatelessWidget {
  const _AccessibilitySwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => onChanged(!value),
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
                  Text(
                    title,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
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
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeTrackColor: pallet.primary,
            ),
          ],
        ),
      ),
    );
  }
}
