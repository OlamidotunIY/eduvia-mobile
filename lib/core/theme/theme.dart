import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Eduvia's themes, derived from the web styling system
/// (`eduvia-web/src/index.css`): Inter for body text, Roboto Slab for
/// headings, an emerald primary, and the same light/dark tokens.
class AppTheme {
  static TextTheme _textTheme(AppPallet pallet) {
    TextStyle heading(
      double size,
      FontWeight weight, {
      double height = 1.2,
      double tracking = 0,
    }) => GoogleFonts.robotoSlab(
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: tracking,
      color: pallet.foreground,
    );

    TextStyle body(
      double size,
      FontWeight weight, {
      double height = 1.5,
      double tracking = 0,
      Color? color,
    }) => GoogleFonts.inter(
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color ?? pallet.mutedForeground,
    );

    return TextTheme(
      displayLarge: heading(48, FontWeight.w600, height: 1.1, tracking: -1.2),
      displayMedium: heading(36, FontWeight.w600, height: 1.15, tracking: -0.9),
      // Web `text-3xl font-semibold tracking-tight` page headings.
      displaySmall: heading(30, FontWeight.w600, tracking: -0.75),
      headlineMedium: heading(24, FontWeight.w600, tracking: -0.6),
      headlineSmall: heading(20, FontWeight.w600, tracking: -0.3),
      titleLarge: heading(18, FontWeight.w600, height: 1.3),
      titleMedium: body(
        16,
        FontWeight.w600,
        height: 1.35,
        color: pallet.foreground,
      ),
      bodyLarge: body(16, FontWeight.w400),
      // Web `text-sm leading-6` descriptions.
      bodyMedium: body(14, FontWeight.w400, height: 1.6),
      bodySmall: body(12, FontWeight.w400, height: 1.4),
      // Web `font-medium text-sm` for buttons and links.
      labelLarge: body(
        14,
        FontWeight.w500,
        height: 1.2,
        color: pallet.foreground,
      ),
      // Web field labels: `text-xs font-semibold tracking-wide uppercase`.
      labelMedium: body(
        12,
        FontWeight.w600,
        height: 1.2,
        tracking: 0.3,
        color: pallet.foreground,
      ),
      // Web eyebrow: `text-xs font-semibold tracking-[0.18em] text-primary`.
      labelSmall: body(
        12,
        FontWeight.w600,
        height: 1.2,
        tracking: 2.16,
        color: pallet.primary,
      ),
    );
  }

  static ThemeData _build(AppPallet pallet) {
    final textTheme = _textTheme(pallet);
    final buttonStyles = AppButtonStyles.fromPallet(textTheme, pallet);
    final inputStyles = AppInputStyles.fromPallet(textTheme, pallet);

    return ThemeData(
      brightness: pallet.brightness,
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: pallet.brightness,
        primary: pallet.primary,
        onPrimary: pallet.primaryForeground,
        secondary: pallet.secondary,
        onSecondary: pallet.secondaryForeground,
        error: pallet.destructive,
        onError: pallet.background,
        surface: pallet.card,
        onSurface: pallet.foreground,
        outline: pallet.border,
        outlineVariant: pallet.border,
      ),
      scaffoldBackgroundColor: pallet.background,
      canvasColor: pallet.background,
      dividerColor: pallet.border.withValues(alpha: 0.45),
      dividerTheme: DividerThemeData(
        color: pallet.border.withValues(alpha: 0.45),
        space: 1,
        thickness: 0.7,
      ),
      textTheme: textTheme,
      extensions: [pallet, inputStyles, buttonStyles],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
      inputDecorationTheme: inputStyles.outlined,
      appBarTheme: AppBarTheme(
        backgroundColor: pallet.background,
        foregroundColor: pallet.foreground,
        surfaceTintColor: AppPallet.transparent,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pallet.background,
        surfaceTintColor: AppPallet.transparent,
        indicatorColor: pallet.accent,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? pallet.foreground
                : pallet.mutedForeground,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? pallet.foreground
                : pallet.mutedForeground,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: pallet.foreground,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: pallet.background,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: pallet.card,
        surfaceTintColor: AppPallet.transparent,
        modalBackgroundColor: pallet.card,
        showDragHandle: true,
        dragHandleColor: pallet.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: pallet.card,
        surfaceTintColor: AppPallet.transparent,
        elevation: 16,
        shadowColor: pallet.foreground.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: pallet.primary),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyles.defaultStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyles.outline),
      textButtonTheme: TextButtonThemeData(style: buttonStyles.ghost),
    );
  }

  static final lightThemeMode = _build(AppPallet.light);
  static final darkThemeMode = _build(AppPallet.dark);
}
