import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// The app's semantic button variants, mirroring the web `buttonVariants`
/// (`default`, `secondary`, `outline`, `ghost`, `destructive`, `link`).
///
/// Use [AppButtonStylesContext.buttonStyles] for an explicit variant, while
/// [ThemeData.filledButtonTheme], [ThemeData.outlinedButtonTheme], and
/// [ThemeData.textButtonTheme] provide the sensible defaults.
@immutable
class AppButtonStyles extends ThemeExtension<AppButtonStyles> {
  const AppButtonStyles({
    required this.defaultStyle,
    required this.secondary,
    required this.outline,
    required this.ghost,
    required this.destructive,
    required this.link,
  });

  final ButtonStyle defaultStyle;
  final ButtonStyle secondary;
  final ButtonStyle outline;
  final ButtonStyle ghost;
  final ButtonStyle destructive;
  final ButtonStyle link;

  /// Builds every variant from the web-derived [pallet].
  ///
  /// Heights are 48dp (web `lg` is 40px) to keep touch targets comfortable.
  factory AppButtonStyles.fromPallet(TextTheme textTheme, AppPallet pallet) {
    final label = textTheme.labelLarge;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    );
    const height = Size.fromHeight(48);
    // The web fades disabled buttons to 50% opacity.
    Color faded(Color color) => color.withValues(alpha: 0.5);
    Color pressed(Color color) => color.withValues(alpha: 0.12);

    return AppButtonStyles(
      defaultStyle: FilledButton.styleFrom(
        backgroundColor: pallet.primary,
        foregroundColor: pallet.primaryForeground,
        disabledBackgroundColor: faded(pallet.primary),
        disabledForegroundColor: faded(pallet.primaryForeground),
        overlayColor: pressed(pallet.primaryForeground),
        textStyle: label,
        minimumSize: height,
        shape: shape,
      ),
      secondary: FilledButton.styleFrom(
        backgroundColor: pallet.secondary,
        foregroundColor: pallet.secondaryForeground,
        disabledBackgroundColor: faded(pallet.secondary),
        disabledForegroundColor: faded(pallet.secondaryForeground),
        overlayColor: pressed(pallet.foreground),
        textStyle: label,
        minimumSize: height,
        shape: shape,
      ),
      outline: OutlinedButton.styleFrom(
        backgroundColor: pallet.isDark
            ? pallet.input.withValues(alpha: 0.3)
            : pallet.background,
        foregroundColor: pallet.foreground,
        disabledForegroundColor: faded(pallet.foreground),
        overlayColor: pressed(pallet.foreground),
        textStyle: label,
        minimumSize: height,
        side: BorderSide(color: pallet.isDark ? pallet.input : pallet.border),
        shape: shape,
      ),
      ghost: TextButton.styleFrom(
        foregroundColor: pallet.foreground,
        disabledForegroundColor: faded(pallet.foreground),
        overlayColor: pallet.muted,
        textStyle: label,
        minimumSize: height,
        shape: shape,
      ),
      destructive: FilledButton.styleFrom(
        backgroundColor: pallet.destructive.withValues(
          alpha: pallet.isDark ? 0.2 : 0.1,
        ),
        foregroundColor: pallet.destructive,
        disabledBackgroundColor: faded(pallet.destructive).withValues(
          alpha: 0.05,
        ),
        disabledForegroundColor: faded(pallet.destructive),
        overlayColor: pressed(pallet.destructive),
        textStyle: label,
        minimumSize: height,
        shape: shape,
      ),
      link: TextButton.styleFrom(
        foregroundColor: pallet.primary,
        textStyle: label?.copyWith(decoration: TextDecoration.underline),
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  @override
  AppButtonStyles copyWith({
    ButtonStyle? defaultStyle,
    ButtonStyle? secondary,
    ButtonStyle? outline,
    ButtonStyle? ghost,
    ButtonStyle? destructive,
    ButtonStyle? link,
  }) => AppButtonStyles(
    defaultStyle: defaultStyle ?? this.defaultStyle,
    secondary: secondary ?? this.secondary,
    outline: outline ?? this.outline,
    ghost: ghost ?? this.ghost,
    destructive: destructive ?? this.destructive,
    link: link ?? this.link,
  );

  @override
  AppButtonStyles lerp(
    covariant ThemeExtension<AppButtonStyles>? other,
    double t,
  ) {
    if (other is! AppButtonStyles) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppButtonStylesContext on BuildContext {
  /// Reads the app's registered button variants, falling back to styles built
  /// from the active palette if the extension is not registered.
  AppButtonStyles get buttonStyles {
    final theme = Theme.of(this);
    return theme.extension<AppButtonStyles>() ??
        AppButtonStyles.fromPallet(theme.textTheme, pallet);
  }
}
