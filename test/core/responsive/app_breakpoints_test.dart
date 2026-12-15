import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppBreakpoints', () {
    test('classifies phone, medium tablet, and expanded tablet widths', () {
      expect(AppBreakpoints.ofWidth(390), AppScreenSizeClass.compact);
      expect(AppBreakpoints.ofWidth(599), AppScreenSizeClass.compact);
      expect(AppBreakpoints.ofWidth(600), AppScreenSizeClass.medium);
      expect(AppBreakpoints.ofWidth(839), AppScreenSizeClass.medium);
      expect(AppBreakpoints.ofWidth(840), AppScreenSizeClass.expanded);
      expect(AppBreakpoints.ofWidth(1280), AppScreenSizeClass.expanded);
    });
  });
}
