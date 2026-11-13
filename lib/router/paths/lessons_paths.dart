abstract final class LessonsPaths {
  static const lessons = '/lessons';
  static const lessonDetail = '$lessons/:lessonId';
  static const lessonBoard = '$lessons/:lessonId/board';

  static String detail(String lessonId) => '$lessons/$lessonId';
  static String board(String lessonId) => '$lessons/$lessonId/board';
}

abstract final class LessonsRouteSegments {
  static const lessonBoard = 'board';
}
