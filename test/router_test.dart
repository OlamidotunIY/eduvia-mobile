import 'package:eduvia_mobile/router/app_router.dart';
import 'package:eduvia_mobile/router/paths/assessments_paths.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:eduvia_mobile/router/paths/splash_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the router exposes stable auth, tab, and dynamic route paths', () {
    expect(AppRouter, isA<Type>());
    expect(SplashPaths.splash, '/splash');
    expect(AuthPaths.login, '/login');
    expect(AuthPaths.signUp, '/sign-up');
    expect(AuthPaths.verifyEmail, '/verify-email');
    expect(AuthPaths.registrationCallback, '/auth-callback');
    expect(AuthPaths.forgotPassword, '/forgot-password');
    expect(OnboardingPaths.roleSelection, '/onboarding');
    expect(OnboardingPaths.organizationChoice, '/onboarding/organization');
    expect(OnboardingPaths.createOrganization, '/onboarding/organization/create');
    expect(HomePaths.home, '/home');
    expect(ClassroomsPaths.classrooms, '/classrooms');
    expect(AssessmentsPaths.assessments, '/assessments');
    expect(ProgressPaths.progress, '/progress');
    expect(MorePaths.more, '/more');
    expect(ClassroomsPaths.classroomDetail, '/classrooms/:classroomId');
    expect(ClassroomsPaths.detail('cls-1'), '/classrooms/cls-1');
    expect(LessonsPaths.lessonDetail, '/lessons/:lessonId');
    expect(LessonsPaths.lessonBoard, '/lessons/:lessonId/board');
    expect(LessonsPaths.detail('les-1'), '/lessons/les-1');
    expect(LessonsPaths.board('les-1'), '/lessons/les-1/board');
  });
}
