abstract final class InvitePaths {
  static const organizationPrefix = '/invite/organization';
  static const parentPrefix = '/invite/parent';

  static const organizationPattern = '$organizationPrefix/:token';
  static const parentPattern = '$parentPrefix/:token';

  static String organization(String token) =>
      '$organizationPrefix/${Uri.encodeComponent(token)}';

  static String parent(String token) =>
      '$parentPrefix/${Uri.encodeComponent(token)}';
}
