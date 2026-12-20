import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// App-wide visual & accessibility preferences hydrated from storage and
/// synchronized with `UserSettings.appearance`.
@immutable
class AppVisualSettings {
  const AppVisualSettings({
    this.themeMode = ThemeMode.system,
    this.compactMode = false,
    this.reducedMotion = false,
    this.highContrast = false,
  });

  final ThemeMode themeMode;
  final bool compactMode;
  final bool reducedMotion;
  final bool highContrast;

  AppVisualSettings copyWith({
    ThemeMode? themeMode,
    bool? compactMode,
    bool? reducedMotion,
    bool? highContrast,
  }) {
    return AppVisualSettings(
      themeMode: themeMode ?? this.themeMode,
      compactMode: compactMode ?? this.compactMode,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppVisualSettings &&
            other.themeMode == themeMode &&
            other.compactMode == compactMode &&
            other.reducedMotion == reducedMotion &&
            other.highContrast == highContrast;
  }

  @override
  int get hashCode =>
      Object.hash(themeMode, compactMode, reducedMotion, highContrast);
}

/// Persisted theme and accessibility cubit controlling [ThemeMode], compact
/// density, reduced motion, and high contrast borders app-wide.
class AppThemeCubit extends Cubit<AppVisualSettings> {
  AppThemeCubit(this._storage) : super(const AppVisualSettings()) {
    _hydrate();
  }

  final SecureStorageService _storage;

  Future<void> _hydrate() async {
    final storedTheme = await _storage.readThemeMode();
    final compact = await _storage.readCompactMode();
    final reducedMotion = await _storage.readReducedMotion();
    final highContrast = await _storage.readHighContrast();

    emit(
      state.copyWith(
        themeMode: storedTheme != null ? _parseTheme(storedTheme) : null,
        compactMode: compact,
        reducedMotion: reducedMotion,
        highContrast: highContrast,
      ),
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    if (state != next) {
      emit(next);
    }
    await _storage.writeThemeMode(wireName(mode));
  }

  Future<void> setAccessibility({
    bool? compactMode,
    bool? reducedMotion,
    bool? highContrast,
  }) async {
    final next = state.copyWith(
      compactMode: compactMode,
      reducedMotion: reducedMotion,
      highContrast: highContrast,
    );
    if (state != next) {
      emit(next);
    }
    await _storage.writeAccessibility(
      compactMode: next.compactMode,
      reducedMotion: next.reducedMotion,
      highContrast: next.highContrast,
    );
  }

  Future<void> syncFromAppearance(AppearanceSettings appearance) async {
    final next = AppVisualSettings(
      themeMode: _parseTheme(appearance.theme),
      compactMode: appearance.compactMode,
      reducedMotion: appearance.reducedMotion,
      highContrast: appearance.highContrast,
    );
    if (state != next) {
      emit(next);
    }
    await _storage.writeThemeMode(wireName(next.themeMode));
    await _storage.writeAccessibility(
      compactMode: next.compactMode,
      reducedMotion: next.reducedMotion,
      highContrast: next.highContrast,
    );
  }

  static String wireName(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  static ThemeMode _parseTheme(String raw) => switch (raw.toLowerCase()) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
