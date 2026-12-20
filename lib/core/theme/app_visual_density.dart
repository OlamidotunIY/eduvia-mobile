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
      compactMode ? const EdgeInsets.all(11) : const EdgeInsets.all(16);

  EdgeInsets get actionRowPadding => compactMode
      ? const EdgeInsets.symmetric(horizontal: 14, vertical: 9)
      : const EdgeInsets.symmetric(horizontal: 16, vertical: 14);

  double get headerVerticalPadding => compactMode ? 6 : 12;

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
