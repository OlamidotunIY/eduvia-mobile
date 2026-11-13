import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the app exposes light and dark themes', () {
    expect(AppTheme.lightThemeMode.brightness.name, 'light');
    expect(AppTheme.darkThemeMode.brightness.name, 'dark');
  });

  test('themes register the web-derived palette', () {
    expect(
      AppTheme.lightThemeMode.extension<AppPallet>()!.primary,
      AppPallet.light.primary,
    );
    expect(
      AppTheme.darkThemeMode.extension<AppPallet>()!.background,
      AppPallet.dark.background,
    );
  });

  test('the app theme exposes all button variants', () {
    final styles = AppTheme.darkThemeMode.extension<AppButtonStyles>();

    expect(styles, isNotNull);
    expect(styles!.defaultStyle, isNotNull);
    expect(styles.secondary, isNotNull);
    expect(styles.outline, isNotNull);
    expect(styles.ghost, isNotNull);
    expect(styles.destructive, isNotNull);
    expect(styles.link, isNotNull);
  });
}
