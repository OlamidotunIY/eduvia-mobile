import 'package:flutter/material.dart';

/// Theme extension applying [compactMode] density and [highContrast] stroke
/// widths consistently across Eduvia cards, rows, and headers.
@immutable
class AppVisualDensity extends ThemeExtension<AppVisualDensity> {
  const AppVisualDensity({
    this.compactMode = false,
    this.highContrast = false,
    this.reducedMotion = false,
  });

  final bool compactMode;
  final bool highContrast;
  final bool reducedMotion;

  double get borderWidth => highContrast ? 1.6 : 1.0;

  double get dividerThickness => highContrast ? 1.2 : 0.7;

  EdgeInsets get cardPadding =>
      compactMode ? const EdgeInsets.all(10) : const EdgeInsets.all(16);

  EdgeInsets get actionRowPadding => compactMode
      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
      : const EdgeInsets.symmetric(horizontal: 16, vertical: 14);

  EdgeInsets pagePadding({required bool embedded}) => compactMode
      ? EdgeInsets.fromLTRB(embedded ? 20 : 14, 8, embedded ? 20 : 14, 24)
      : EdgeInsets.fromLTRB(
          embedded ? 28 : 20,
          embedded ? 16 : 8,
          embedded ? 28 : 20,
          40,
        );

  double get sectionGap => compactMode ? 14 : 24;

  double get itemGap => compactMode ? 6 : 12;

  double get headerVerticalPadding => compactMode ? 6 : 12;

  double get sidebarWidth => compactMode ? 276 : 316;

  double get bottomNavHeight => compactMode ? 54 : 64;

  double get rowIconSize => compactMode ? 30 : 36;

  @override
  AppVisualDensity copyWith({
    bool? compactMode,
    bool? highContrast,
    bool? reducedMotion,
  }) {
    return AppVisualDensity(
      compactMode: compactMode ?? this.compactMode,
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
    );
  }

  @override
  AppVisualDensity lerp(
    covariant ThemeExtension<AppVisualDensity>? other,
    double t,
  ) {
    if (other is! AppVisualDensity) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppVisualDensityContext on BuildContext {
  AppVisualDensity get visualDensity =>
      Theme.of(this).extension<AppVisualDensity>() ??
      const AppVisualDensity();
}
