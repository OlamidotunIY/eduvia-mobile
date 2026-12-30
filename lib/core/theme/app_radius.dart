/// Corner radii mirroring the web `--radius` scale (`--radius: 0.5rem`).
abstract final class AppRadius {
  static const double _base = 8;

  /// `--radius-sm` (0.6 × base).
  static const double sm = _base * 0.6;

  /// `--radius-md` (0.8 × base).
  static const double md = _base * 0.8;

  /// `--radius-lg` (base).
  static const double lg = _base;

  /// `--radius-xl` (1.4 × base).
  static const double xl = _base * 1.4;

  /// Fully rounded pill/capsule radius (`rounded-full`).
  static const double full = 999;
}
