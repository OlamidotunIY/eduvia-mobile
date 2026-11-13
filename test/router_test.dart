import 'package:eduvia_mobile/router/app_router.dart';
import 'package:eduvia_mobile/router/paths/assessments_paths.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:eduvia_mobile/router/paths/splash_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the router exposes stable auth, tab, and dynamic route paths', () {
    expect(AppRouter, isA<Type>());
    expect(SplashPaths.splash, '/splash');
    expect(AuthPaths.login, '/login');
    expect(AuthPaths.signUp, '/sign-up');
    expect(AuthPaths.forgotPassword, '/forgot-password');
    expect(HomePaths.home, '/home');
    expect(ClassroomsPaths.classrooms, '/classrooms');
    expect(AssessmentsPaths.assessments, '/assessments');
    expect(ProgressPaths.progress, '/progress');
    expect(MorePaths.more, '/more');
    expect(ClassroomsPaths.classroomDetail, '/classrooms/:classroomId');
  });
}
