import 'package:flutter/material.dart';

/// Semantic color tokens mirroring `eduvia-web/src/index.css`.
///
/// The `light` and `dark` values are the web's `:root` and `.dark` CSS
/// variables converted from OKLCH to sRGB. Names match the web tokens
/// (`--background`, `--primary`, `--muted-foreground`, ...), so a token that
/// exists on the web exists here under the same name.
///
/// Read the active set with [AppPalletContext.pallet]; never hard-code colors.
@immutable
class AppPallet extends ThemeExtension<AppPallet> {
  const AppPallet({
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.border,
    required this.input,
    required this.ring,
    required this.brightness,
  });

  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color destructive;
  final Color border;
  final Color input;
  final Color ring;
  final Brightness brightness;

  static const Color transparent = Colors.transparent;

  /// Web `:root` tokens.
  static const light = AppPallet(
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF090B0C),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF090B0C),
    primary: Color(0xFF007A55),
    primaryForeground: Color(0xFFECFDF5),
    secondary: Color(0xFFF4F4F5),
    secondaryForeground: Color(0xFF18181B),
    muted: Color(0xFFF1F3F3),
    mutedForeground: Color(0xFF67787C),
    accent: Color(0xFFF1F3F3),
    accentForeground: Color(0xFF161B1D),
    destructive: Color(0xFFE7000B),
    border: Color(0xFFE3E7E8),
    input: Color(0xFFE3E7E8),
    ring: Color(0xFF9CA8AB),
    brightness: Brightness.light,
  );

  /// Web `.dark` tokens (`border` is white at 10%, `input` white at 15%).
  static const dark = AppPallet(
    background: Color(0xFF090B0C),
    foreground: Color(0xFFF9FBFB),
    card: Color(0xFF161B1D),
    cardForeground: Color(0xFFF9FBFB),
    primary: Color(0xFF006045),
    primaryForeground: Color(0xFFECFDF5),
    secondary: Color(0xFF27272A),
    secondaryForeground: Color(0xFFFAFAFA),
    muted: Color(0xFF22292B),
    mutedForeground: Color(0xFF9CA8AB),
    accent: Color(0xFF22292B),
    accentForeground: Color(0xFFF9FBFB),
    destructive: Color(0xFFFF6467),
    border: Color(0x1AFFFFFF),
    input: Color(0x26FFFFFF),
    ring: Color(0xFF67787C),
    brightness: Brightness.dark,
  );

  bool get isDark => brightness == Brightness.dark;

  @override
  AppPallet copyWith({
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? destructive,
    Color? border,
    Color? input,
    Color? ring,
    Brightness? brightness,
  }) => AppPallet(
    background: background ?? this.background,
    foreground: foreground ?? this.foreground,
    card: card ?? this.card,
    cardForeground: cardForeground ?? this.cardForeground,
    primary: primary ?? this.primary,
    primaryForeground: primaryForeground ?? this.primaryForeground,
    secondary: secondary ?? this.secondary,
    secondaryForeground: secondaryForeground ?? this.secondaryForeground,
    muted: muted ?? this.muted,
    mutedForeground: mutedForeground ?? this.mutedForeground,
    accent: accent ?? this.accent,
    accentForeground: accentForeground ?? this.accentForeground,
    destructive: destructive ?? this.destructive,
    border: border ?? this.border,
    input: input ?? this.input,
    ring: ring ?? this.ring,
    brightness: brightness ?? this.brightness,
  );

  @override
  AppPallet lerp(covariant ThemeExtension<AppPallet>? other, double t) {
    if (other is! AppPallet) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPallet(
      background: mix(background, other.background),
      foreground: mix(foreground, other.foreground),
      card: mix(card, other.card),
      cardForeground: mix(cardForeground, other.cardForeground),
      primary: mix(primary, other.primary),
      primaryForeground: mix(primaryForeground, other.primaryForeground),
      secondary: mix(secondary, other.secondary),
      secondaryForeground: mix(secondaryForeground, other.secondaryForeground),
      muted: mix(muted, other.muted),
      mutedForeground: mix(mutedForeground, other.mutedForeground),
      accent: mix(accent, other.accent),
      accentForeground: mix(accentForeground, other.accentForeground),
      destructive: mix(destructive, other.destructive),
      border: mix(border, other.border),
      input: mix(input, other.input),
      ring: mix(ring, other.ring),
      brightness: t < 0.5 ? brightness : other.brightness,
    );
  }
}

extension AppPalletContext on BuildContext {
  /// The active palette. Falls back to the light tokens if the extension is
  /// not registered (for example in an isolated widget test).
  AppPallet get pallet =>
      Theme.of(this).extension<AppPallet>() ?? AppPallet.light;
}
