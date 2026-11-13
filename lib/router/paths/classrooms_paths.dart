abstract final class ClassroomsPaths {
  static const classrooms = '/classrooms';
  static const classroomDetail = '$classrooms/:classroomId';

  static String detail(String classroomId) => '$classrooms/$classroomId';
}

abstract final class ClassroomsRouteSegments {
  static const classroomDetail = ':classroomId';
}
