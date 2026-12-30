abstract final class ProgressPaths {
  static const progress = '/progress';
  static const studentDetailPattern = '/progress/students/:studentId';

  static String studentDetail(
    String studentId, {
    String? orgId,
    String? name,
  }) {
    final query = <String, String>{
      if (orgId != null && orgId.isNotEmpty) 'orgId': orgId,
      if (name != null && name.isNotEmpty) 'name': name,
    };
    return Uri(
      path: '/progress/students/$studentId',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}
