import 'package:flutter/material.dart';

/// Canonical color and geometry tokens for the interactive classroom board canvas.
/// Mirrors `eduvia-web` (`board-canvas-panel.tsx` & `board-settings-state.ts`).
final class BoardCanvasPreset {
  const BoardCanvasPreset({
    required this.label,
    required this.hex,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String hex;
  final Color color;
  final bool isDark;
}

abstract final class BoardCanvasTokens {
  /// Canonical reference space matching `eduvia-web` (`1440 x 900`).
  static const double coordRefW = 1440;
  static const double coordRefH = 900;
  static const double initialWorldW = 2400;
  static const double initialWorldH = 3200;
  static const double maxWorldW = 12000;
  static const double maxWorldH = 24000;

  static const double notebookMaxLogicalW = 820;
  static const double notebookTopPad = 76;
  static const double notebookBottomPad = 110;
  static const double notebookPageHRef = 1860;
  static const double notebookPageGapRef = 56;
  static const int initialNotebookPages = 2;

  static const String defaultLightBgHex = '#ffffff';
  static const String defaultDarkBgHex = '#0b0c0e';

  static const Color whiteboardSurface = Color(0xFFFFFFFF);
  static const Color blackboardSurface = Color(0xFF0B0C0E);
  static const Color charcoalSurface = Color(0xFF16181D);
  static const Color warmPaperSurface = Color(0xFFFDF8EC);
  static const Color coolSlateSurface = Color(0xFFF1F5F9);
  static const Color midnightSurface = Color(0xFF0F172A);

  static const Color notebookRuleLight = Color(0x243B82F6);
  static const Color notebookMarginLight = Color(0x38EF4444);
  static const Color notebookRuleDark = Color(0x2693C5FD);
  static const Color notebookMarginDark = Color(0x3DF87171);

  static const Color stickyNoteLightBg = Color(0xFFFEF3C7);
  static const Color stickyNoteLightBorder = Color(0xFFF59E0B);
  static const Color stickyNoteLightText = Color(0xFF78350F);

  static const Color stickyNoteDarkBg = Color(0xFF422006);
  static const Color stickyNoteDarkBorder = Color(0xFFD97706);
  static const Color stickyNoteDarkText = Color(0xFFFEF3C7);

  static const Color laserGlow = Color(0xFFEF4444);
  static const Color laserCore = Color(0xFFFCA5A5);
  static const Color selectionAccent = Color(0xFF2563EB);
  static const Color dusterFill = Color(0x2E94A3B8);
  static const Color dusterBorder = Color(0x9964748B);

  static const List<BoardCanvasPreset> bgPresets = [
    BoardCanvasPreset(
      label: 'Whiteboard',
      hex: '#ffffff',
      color: whiteboardSurface,
      isDark: false,
    ),
    BoardCanvasPreset(
      label: 'Blackboard',
      hex: '#0b0c0e',
      color: blackboardSurface,
      isDark: true,
    ),
    BoardCanvasPreset(
      label: 'Charcoal',
      hex: '#16181d',
      color: charcoalSurface,
      isDark: true,
    ),
    BoardCanvasPreset(
      label: 'Warm Paper',
      hex: '#fdf8ec',
      color: warmPaperSurface,
      isDark: false,
    ),
    BoardCanvasPreset(
      label: 'Cool Slate',
      hex: '#f1f5f9',
      color: coolSlateSurface,
      isDark: false,
    ),
    BoardCanvasPreset(
      label: 'Midnight',
      hex: '#0f172a',
      color: midnightSurface,
      isDark: true,
    ),
  ];

  static const List<String> lightInkHexes = [
    '#0f172a',
    '#2563eb',
    '#dc2626',
    '#16a34a',
    '#9333ea',
    '#d97706',
    '#0d9488',
    '#db2777',
    '#475569',
  ];

  static const List<Color> lightInks = [
    Color(0xFF0F172A),
    Color(0xFF2563EB),
    Color(0xFFDC2626),
    Color(0xFF16A34A),
    Color(0xFF9333EA),
    Color(0xFFD97706),
    Color(0xFF0D9488),
    Color(0xFFDB2777),
    Color(0xFF475569),
  ];

  static const List<String> darkInkHexes = [
    '#f8fafc',
    '#fde047',
    '#38bdf8',
    '#4ade80',
    '#f472b6',
    '#fb923c',
    '#2dd4bf',
    '#c084fc',
    '#94a3b8',
  ];

  static const List<Color> darkInks = [
    Color(0xFFF8FAFC),
    Color(0xFFFDE047),
    Color(0xFF38BDF8),
    Color(0xFF4ADE80),
    Color(0xFFF472B6),
    Color(0xFFFB923C),
    Color(0xFF2DD4BF),
    Color(0xFFC084FC),
    Color(0xFF94A3B8),
  ];

  static Color colorFromHex(
    String? hex, {
    Color fallback = const Color(0xFF0F172A),
  }) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  static String colorToHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }

  static bool isDarkHex(String? hex, {required bool fallbackDark}) {
    if (hex == null || hex.trim().isEmpty) return fallbackDark;
    final c = colorFromHex(
      hex,
      fallback: fallbackDark ? blackboardSurface : whiteboardSurface,
    );
    return c.computeLuminance() < 0.35;
  }

  static double widthLevelToCanvasPx(int level) {
    final clamped = level.clamp(1, 10);
    return 1.5 + (clamped - 1) * 1.45;
  }

  static double eraserLevelToRadiusRef(int level) {
    final clamped = level.clamp(1, 10);
    return 10 + clamped * 5.5;
  }
}
