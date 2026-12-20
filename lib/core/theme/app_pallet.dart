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
    required this.destructiveSoft,
    required this.destructiveForeground,
    required this.warning,
    required this.warningSoft,
    required this.warningForeground,
    required this.success,
    required this.successSoft,
    required this.surfaceSubtle,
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
  final Color destructiveSoft;
  final Color destructiveForeground;
  final Color warning;
  final Color warningSoft;
  final Color warningForeground;
  final Color success;
  final Color successSoft;
  final Color surfaceSubtle;
  final Color border;
  final Color input;
  final Color ring;
  final Brightness brightness;

  static const Color transparent = Colors.transparent;

  /// Light tokens grounded in web `:root`, tuned with a warm stone canvas so
  /// pure-white borderless cards lift off the background naturally.
  static const light = AppPallet(
    background: Color(0xFFF1F3F2),
    foreground: Color(0xFF0A0D0E),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF0A0D0E),
    primary: Color(0xFF007A55),
    primaryForeground: Color(0xFFECFDF5),
    secondary: Color(0xFFE8ECEB),
    secondaryForeground: Color(0xFF18181B),
    muted: Color(0xFFE7ECEA),
    mutedForeground: Color(0xFF536368),
    accent: Color(0xFFE6F2EE),
    accentForeground: Color(0xFF0B2B21),
    destructive: Color(0xFFDC2626),
    destructiveSoft: Color(0xFFFEE2E2),
    destructiveForeground: Color(0xFF991B1B),
    warning: Color(0xFFD97706),
    warningSoft: Color(0xFFFEF3C7),
    warningForeground: Color(0xFF92400E),
    success: Color(0xFF047857),
    successSoft: Color(0xFFD1FAE5),
    surfaceSubtle: Color(0xFFE2E8E6),
    border: Color(0xFFD8E0DE),
    input: Color(0xFFD8E0DE),
    ring: Color(0xFF9CA8AB),
    brightness: Brightness.light,
  );

  /// Dark tokens derived from web `.dark`.
  static const dark = AppPallet(
    background: Color(0xFF090C0D),
    foreground: Color(0xFFF9FBFB),
    card: Color(0xFF14191B),
    cardForeground: Color(0xFFF9FBFB),
    primary: Color(0xFF10B981),
    primaryForeground: Color(0xFF042F22),
    secondary: Color(0xFF1E2427),
    secondaryForeground: Color(0xFFFAFAFA),
    muted: Color(0xFF1B2124),
    mutedForeground: Color(0xFFA6B3B6),
    accent: Color(0xFF132821),
    accentForeground: Color(0xFFF9FBFB),
    destructive: Color(0xFFF87171),
    destructiveSoft: Color(0xFF3F1518),
    destructiveForeground: Color(0xFFFCA5A5),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF3B2806),
    warningForeground: Color(0xFFFDE68A),
    success: Color(0xFF34D399),
    successSoft: Color(0xFF0A3324),
    surfaceSubtle: Color(0xFF192023),
    border: Color(0x18FFFFFF),
    input: Color(0x26FFFFFF),
    ring: Color(0xFF67787C),
    brightness: Brightness.dark,
  );

  bool get isDark => brightness == Brightness.dark;

  AppPallet withHighContrast() {
    if (isDark) {
      return copyWith(
        mutedForeground: const Color(0xFFE2E8F0),
        border: const Color(0xAA94A3B8),
        input: const Color(0xCCCBD5E1),
        surfaceSubtle: const Color(0xFF283236),
        ring: const Color(0xFFE2E8F0),
      );
    }
    return copyWith(
      mutedForeground: const Color(0xFF243236),
      border: const Color(0xFF475559),
      input: const Color(0xFF334145),
      surfaceSubtle: const Color(0xFFC8D3D0),
      ring: const Color(0xFF1E293B),
    );
  }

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
    Color? destructiveSoft,
    Color? destructiveForeground,
    Color? warning,
    Color? warningSoft,
    Color? warningForeground,
    Color? success,
    Color? successSoft,
    Color? surfaceSubtle,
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
    destructiveSoft: destructiveSoft ?? this.destructiveSoft,
    destructiveForeground:
        destructiveForeground ?? this.destructiveForeground,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    warningForeground: warningForeground ?? this.warningForeground,
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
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
      destructiveSoft: mix(destructiveSoft, other.destructiveSoft),
      destructiveForeground: mix(
        destructiveForeground,
        other.destructiveForeground,
      ),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      warningForeground: mix(warningForeground, other.warningForeground),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      surfaceSubtle: mix(surfaceSubtle, other.surfaceSubtle),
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
