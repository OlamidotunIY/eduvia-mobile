abstract final class MarketplacePaths {
  static const academyDetailPattern = '/marketplace/academies/:slugOrId';

  static String academyDetail(String slugOrId) =>
      '/marketplace/academies/${Uri.encodeComponent(slugOrId)}';
}
