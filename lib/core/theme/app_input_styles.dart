import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Input decoration variants. `outlined` is the web `Input`: transparent
/// (input/30 in dark mode), `border-input`, `rounded-lg`, ring-colored focus
/// and destructive error border.
@immutable
class AppInputStyles extends ThemeExtension<AppInputStyles> {
  const AppInputStyles({
    required this.underlined,
    required this.outlined,
    required this.pill,
  });

  final InputDecorationTheme underlined;
  final InputDecorationTheme outlined;
  final InputDecorationTheme pill;

  /// Builds every variant from the web-derived [pallet].
  factory AppInputStyles.fromPallet(TextTheme textTheme, AppPallet pallet) {
    UnderlineInputBorder underline(Color color, [double width = 1]) =>
        UnderlineInputBorder(borderSide: BorderSide(color: color, width: width));

    OutlineInputBorder outline({
      required Color color,
      required double radius,
      double width = 1,
    }) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );

    final restingBorder = pallet.input;
    final fill = pallet.isDark ? pallet.input.withValues(alpha: 0.3) : null;

    InputDecorationTheme base({
      required InputBorder enabledBorder,
      required InputBorder focusedBorder,
      required InputBorder errorBorder,
      required InputBorder focusedErrorBorder,
      Color? fillColor,
    }) => InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      enabledBorder: enabledBorder,
      border: enabledBorder,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedErrorBorder,
      prefixIconColor: pallet.mutedForeground,
      suffixIconColor: pallet.mutedForeground,
      hintStyle: textTheme.bodyMedium?.copyWith(color: pallet.mutedForeground),
      errorStyle: textTheme.bodySmall?.copyWith(color: pallet.destructive),
      floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: pallet.primary),
      filled: fillColor != null,
      fillColor: fillColor,
    );

    return AppInputStyles(
      underlined: base(
        enabledBorder: underline(restingBorder),
        focusedBorder: underline(pallet.ring, 2),
        errorBorder: underline(pallet.destructive),
        focusedErrorBorder: underline(pallet.destructive, 2),
      ),
      outlined: base(
        enabledBorder: outline(color: restingBorder, radius: AppRadius.lg),
        focusedBorder: outline(
          color: pallet.ring,
          radius: AppRadius.lg,
          width: 2,
        ),
        errorBorder: outline(color: pallet.destructive, radius: AppRadius.lg),
        focusedErrorBorder: outline(
          color: pallet.destructive,
          radius: AppRadius.lg,
          width: 2,
        ),
        fillColor: fill,
      ),
      pill: base(
        enabledBorder: outline(color: restingBorder, radius: 999),
        focusedBorder: outline(color: pallet.ring, radius: 999, width: 2),
        errorBorder: outline(color: pallet.destructive, radius: 999),
        focusedErrorBorder: outline(
          color: pallet.destructive,
          radius: 999,
          width: 2,
        ),
        fillColor: fill,
      ),
    );
  }

  @override
  AppInputStyles copyWith({
    InputDecorationTheme? underlined,
    InputDecorationTheme? outlined,
    InputDecorationTheme? pill,
  }) => AppInputStyles(
    underlined: underlined ?? this.underlined,
    outlined: outlined ?? this.outlined,
    pill: pill ?? this.pill,
  );

  @override
  AppInputStyles lerp(
    covariant ThemeExtension<AppInputStyles>? other,
    double t,
  ) {
    if (other is! AppInputStyles) return this;
    // InputDecorationTheme has no interpolation API. Selecting the nearest
    // complete style keeps variants internally consistent during transitions.
    return t < 0.5 ? this : other;
  }
}

extension AppInputStylesContext on BuildContext {
  /// Reads the app's registered input variants.
  ///
  /// A fallback keeps widgets usable immediately after a hot reload that added
  /// this ThemeExtension. A full restart will then register the extension on
  /// the application's [ThemeData] as normal.
  AppInputStyles get inputStyles {
    final theme = Theme.of(this);
    return theme.extension<AppInputStyles>() ??
        AppInputStyles.fromPallet(theme.textTheme, pallet);
  }
}
