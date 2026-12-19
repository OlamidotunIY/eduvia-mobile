/// Validators matching `eduvia-web`'s `createOrgSchema` in
/// `create-organization.page.tsx`.
abstract final class OnboardingValidators {
  static final _slugRegex = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? academyName(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.length >= 2 ? null : 'Enter your organization name.';
  }

  static String? academySlug(String? value) {
    final trimmed = value?.trim() ?? '';
    return _slugRegex.hasMatch(trimmed)
        ? null
        : 'Use lowercase letters, numbers, and hyphens only.';
  }

  static String? contactEmail(String? value) {
    final text = value?.trim() ?? '';
    return _emailRegex.hasMatch(text) ? null : 'Enter a valid email address.';
  }

  static String slugifyAcademyName(String name) => name
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}
