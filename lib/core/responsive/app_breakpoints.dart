import 'package:flutter/material.dart';

/// Material 3 / Eduvia responsive window-size classes across phones & tablets.
enum AppScreenSizeClass {
  /// Phones in portrait (`width < 600dp`) or compact screens.
  compact,

  /// Tablets in portrait or small foldables (`600dp <= width < 840dp`).
  medium,

  /// Tablets in landscape and large tablets (`width >= 840dp`).
  expanded,
}

abstract final class AppBreakpoints {
  static const double compactMax = 600;
  static const double mediumMax = 840;
  static const double largeTabletMin = 1024;
  static const double tabletShortestSide = 600;

  static AppScreenSizeClass ofWidth(double width) {
    if (width >= mediumMax) return AppScreenSizeClass.expanded;
    if (width >= compactMax) return AppScreenSizeClass.medium;
    return AppScreenSizeClass.compact;
  }
}

extension AppResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  bool get isLandscape => screenWidth > screenHeight;

  /// True when the physical device is a tablet (shortest side >= 600dp).
  bool get isTabletDevice =>
      screenSize.shortestSide >= AppBreakpoints.tabletShortestSide;

  /// True when the physical device is a phone (shortest side < 600dp).
  bool get isPhoneDevice => !isTabletDevice;

  AppScreenSizeClass get screenClass => AppBreakpoints.ofWidth(screenWidth);

  bool get isCompact => screenClass == AppScreenSizeClass.compact;
  bool get isMedium => screenClass == AppScreenSizeClass.medium;
  bool get isExpanded => screenClass == AppScreenSizeClass.expanded;

  /// Adaptive horizontal page gutter across phones, portrait tablets, and landscape tablets.
  double get pageHorizontalPadding => switch (screenClass) {
        AppScreenSizeClass.compact => 16,
        AppScreenSizeClass.medium => 24,
        AppScreenSizeClass.expanded => 32,
      };

  /// Recommended max content width for centered single-column reading/forms on tablets.
  double get maxReadableContentWidth => switch (screenClass) {
        AppScreenSizeClass.compact => double.infinity,
        AppScreenSizeClass.medium => 720,
        AppScreenSizeClass.expanded => 1120,
      };

  /// Adaptive grid column count for cards/dashboards.
  int gridColumns({
    int compact = 1,
    int medium = 2,
    int expanded = 3,
  }) =>
      switch (screenClass) {
        AppScreenSizeClass.compact => compact,
        AppScreenSizeClass.medium => medium,
        AppScreenSizeClass.expanded => expanded,
      };
}
