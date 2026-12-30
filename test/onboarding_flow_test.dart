import 'dart:async';

import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/auth/data/models/registration_status_model.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/pending_registration.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/get_registration_status.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/login.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/logout.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/register_email.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/resend_otp.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/restore_session.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:eduvia_mobile/features/auth/domain/usecases/verify_device.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/registration_callback_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/verify_email_page.dart';
import 'package:eduvia_mobile/features/onboarding/data/models/onboarding_completion_model.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/onboarding_completion_result.dart';
import 'package:eduvia_mobile/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:eduvia_mobile/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:eduvia_mobile/features/onboarding/domain/usecases/create_organization.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/pages/create_organization_page.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/pages/organization_choice_page.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/pages/role_selection_page.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/validators/onboarding_validators.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:eduvia_mobile/router/app_router.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeAuthRepository implements AuthRepository {
  AuthSession? restoredSession;
  PendingRegistration? pendingRegistration;
  GoogleLoginResult? googleResult;
  RegistrationStatus? registrationStatus;
  final readyController = StreamController<String>.broadcast();
  bool clearedPending = false;
  bool verifyOtpCalled = false;

  @override
  Future<Either<Failure, AuthSession?>> restoreSession() async =>
      right(restoredSession);

  @override
  Future<PendingRegistration?> readPendingRegistration() async =>
      pendingRegistration;

  @override
  Future<void> clearPendingRegistration() async {
    clearedPending = true;
    pendingRegistration = null;
  }

  @override
  Future<Either<Failure, GoogleLoginResult>> signInWithGoogle({
    required String intent,
    String? inviteToken,
    String? inviteKind,
  }) async => right(googleResult ?? const GoogleLoginCancelled());

  @override
  Future<Either<Failure, RegistrationStatus>> getRegistrationStatus({
    required String registrationRequestId,
    required String registrationContinuation,
  }) async => right(
    registrationStatus ??
        RegistrationStatus(
          registrationRequestId: registrationRequestId,
          status: 'pending',
          nextAction: RegistrationNextAction.wait,
        ),
  );

  @override
  Stream<String> watchRegistrationReady({
    required String registrationRequestId,
    required String registrationContinuation,
  }) => readyController.stream;

  @override
  void stopWatchingRegistrationReady() {}

  @override
  Future<Either<Failure, LoginResult>> login({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> logout() async => right(unit);

  @override
  Future<Either<Failure, RegistrationResult>> registerEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String timezone,
    required String country,
    required String role,
    String? inviteToken,
    String? inviteKind,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) async =>
      right(unit);

  @override
  Future<Either<Failure, Unit>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    verifyOtpCalled = true;
    return right(unit);
  }
}

class _FakeProfileRepository implements ProfileRepository {
  User nextUser = const User(
    id: 'user-1',
    firstName: 'Raji',
    lastName: 'Taiwo',
    email: 'raji@example.com',
    userType: 'pending',
    onboardingStatus: 'pending',
    emailVerified: true,
    timezone: 'UTC',
  );

  int getCurrentUserCalls = 0;
  User Function(int callIndex)? userSequence;

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    getCurrentUserCalls++;
    final seq = userSequence;
    if (seq != null) {
      return right(seq(getCurrentUserCalls));
    }
    return right(nextUser);
  }

  @override
  Future<Either<Failure, User>> selectActiveOrganization(
    String organizationId,
  ) => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeOnboardingRepository implements OnboardingRepository {
  String? lastUserType;
  CreateOrganizationInput? lastOrgInput;
  OnboardingCompletionResult completionResult =
      const OnboardingCompletionResult(
        id: 'user-1',
        nextStep: OnboardingNextStep.teacherOrganizationChoice,
      );
  String? preferredRole;
  String? signupCountry;

  @override
  Future<Either<Failure, OnboardingCompletionResult>> completeOnboarding({
    required String userType,
    required String firstName,
    required String lastName,
    required String timezone,
  }) async {
    lastUserType = userType;
    return right(completionResult);
  }

  @override
  Future<Either<Failure, String>> createOrganization(
    CreateOrganizationInput input,
  ) async {
    lastOrgInput = input;
    return right('org-1');
  }

  @override
  Future<String?> consumePreferredRole() async => preferredRole;

  @override
  Future<String?> readSignupCountry() async => signupCountry;
}

AuthBloc _buildAuthBloc(
  _FakeAuthRepository authRepo,
  _FakeProfileRepository profileRepo,
) {
  return AuthBloc(
    restoreSession: RestoreSession(authRepo),
    login: Login(authRepo),
    verifyDevice: VerifyDevice(authRepo),
    resendOtp: ResendOtp(authRepo),
    logout: Logout(authRepo),
    registerEmail: RegisterEmail(authRepo),
    getRegistrationStatus: GetRegistrationStatus(authRepo),
    authRepository: authRepo,
    signInWithGoogle: SignInWithGoogle(authRepo),
    profileRepository: profileRepo,
    appUserCubit: AppUserCubit(),
  );
}

OnboardingBloc _buildOnboardingBloc(
  _FakeOnboardingRepository onboardingRepo,
  _FakeAuthRepository authRepo,
  _FakeProfileRepository profileRepo,
) {
  return OnboardingBloc(
    onboardingRepository: onboardingRepo,
    completeOnboarding: CompleteOnboarding(
      onboardingRepo,
      authRepo,
      profileRepo,
    ),
    createOrganization: CreateOrganization(onboardingRepo),
    profileRepository: profileRepo,
    workspacePollInterval: const Duration(milliseconds: 1),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Models & Validators', () {
    test('RegistrationStatusModel parses pending wait and completed session', () {
      final waiting = RegistrationStatusModel.fromJson({
        'registrationRequestId': 'req-1',
        'status': 'pending',
        'nextAction': 'wait',
      });
      expect(waiting.nextAction, RegistrationNextAction.wait);
      expect(waiting.session, isNull);

      final ready = RegistrationStatusModel.fromJson({
        'registrationRequestId': 'req-1',
        'status': 'completed',
        'nextAction': 'exchange_google_oauth',
        'session': {
          'sessionId': 'sess-1',
          'accessToken': 'acc-1',
          'accessTokenExpiresAt': '2026-12-20T00:00:00.000Z',
          'refreshToken': 'ref-1',
          'refreshTokenExpiresAt': '2027-01-20T00:00:00.000Z',
        },
      });
      expect(ready.nextAction, RegistrationNextAction.exchangeGoogleOauth);
      expect(ready.session?.sessionId, 'sess-1');
    });

    test('OnboardingCompletionModel parses nextStep cleanly', () {
      final teacher = OnboardingCompletionModel.fromJson({
        'id': 'u-1',
        'nextStep': 'teacher_organization_choice',
      });
      expect(teacher.nextStep, OnboardingNextStep.teacherOrganizationChoice);

      final parent = OnboardingCompletionModel.fromJson({
        'id': 'u-2',
        'nextStep': 'parent_dashboard',
      });
      expect(parent.nextStep, OnboardingNextStep.parentDashboard);
    });

    test('OnboardingValidators validates academy name, slug, and email', () {
      expect(OnboardingValidators.academyName('A'), isNotNull);
      expect(OnboardingValidators.academyName('Summit Academy'), isNull);
      expect(
        OnboardingValidators.slugifyAcademyName('Summit STEM Academy!'),
        'summit-stem-academy',
      );
      expect(OnboardingValidators.academySlug('Bad Slug'), isNotNull);
      expect(OnboardingValidators.academySlug('summit-stem-academy'), isNull);
      expect(OnboardingValidators.contactEmail('bad'), isNotNull);
      expect(OnboardingValidators.contactEmail('hi@eduvia.name.ng'), isNull);
    });
  });

  group('AuthBloc registration persistence & onboarding redirect', () {
    test(
      'AuthStarted restores pending Google registration and transitions to Authenticated when ready',
      () async {
        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        final session = AuthSession(
          sessionId: 'sess-1',
          accessToken: 'acc-1',
          accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
          refreshToken: 'ref-1',
          refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 7)),
        );
        authRepo.pendingRegistration = const PendingRegistration(
          registrationRequestId: 'req-google-1',
          registrationContinuation: 'cont-1',
          provider: 'google',
        );
        authRepo.registrationStatus = RegistrationStatus(
          registrationRequestId: 'req-google-1',
          status: 'completed',
          nextAction: RegistrationNextAction.exchangeGoogleOauth,
          session: session,
        );

        final bloc = _buildAuthBloc(authRepo, profileRepo);
        addTearDown(() async {
          await authRepo.readyController.close();
          await bloc.close();
        });

        bloc.add(const AuthStarted());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<Authenticated>().having(
              (s) => s.user.isOnboardingCompleted,
              'isOnboardingCompleted',
              false,
            ),
          ),
        );
      },
    );

    test(
      'GoogleSignInRequested with pending registration emits RegistrationProvisioningPending then completes',
      () async {
        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        final session = AuthSession(
          sessionId: 'sess-2',
          accessToken: 'acc-2',
          accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
          refreshToken: 'ref-2',
          refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 7)),
        );
        authRepo.googleResult = const GoogleRegistrationPending(
          registrationRequestId: 'req-google-2',
          registrationContinuation: 'cont-2',
        );
        authRepo.registrationStatus = RegistrationStatus(
          registrationRequestId: 'req-google-2',
          status: 'pending',
          nextAction: RegistrationNextAction.wait,
        );

        final bloc = _buildAuthBloc(authRepo, profileRepo);
        addTearDown(() async {
          await authRepo.readyController.close();
          await bloc.close();
        });

        bloc.add(const GoogleSignInRequested(intent: 'signup'));
        await expectLater(
          bloc.stream,
          emitsThrough(isA<RegistrationProvisioningPending>()),
        );

        authRepo.registrationStatus = RegistrationStatus(
          registrationRequestId: 'req-google-2',
          status: 'completed',
          nextAction: RegistrationNextAction.exchangeGoogleOauth,
          session: session,
        );
        authRepo.readyController.add('req-google-2');

        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<Authenticated>().having(
              (s) => s.user.isOnboardingCompleted,
              'isOnboardingCompleted',
              false,
            ),
          ),
        );
      },
    );

    testWidgets(
      'AppRouter redirects restored user with pending onboarding directly to /onboarding',
      (tester) async {
        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        authRepo.restoredSession = AuthSession(
          sessionId: 'sess-restored',
          accessToken: 'acc',
          accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
          refreshToken: 'ref',
          refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 7)),
        );

        final bloc = _buildAuthBloc(authRepo, profileRepo);
        final onboardingRepo = _FakeOnboardingRepository();
        if (sl.isRegistered<OnboardingBloc>()) {
          await sl.unregister<OnboardingBloc>();
        }
        sl.registerFactory<OnboardingBloc>(
          () => _buildOnboardingBloc(onboardingRepo, authRepo, profileRepo),
        );
        final router = AppRouter(authBloc: bloc);
        addTearDown(() {
          router.dispose();
          if (sl.isRegistered<OnboardingBloc>()) {
            sl.unregister<OnboardingBloc>();
          }
          authRepo.readyController.close();
          bloc.close();
        });

        await tester.pumpWidget(
          BlocProvider.value(
            value: bloc,
            child: MaterialApp.router(
              theme: AppTheme.lightThemeMode,
              routerConfig: router.router,
            ),
          ),
        );

        bloc.add(const AuthStarted());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(
          router.router.routerDelegate.currentConfiguration.uri.path,
          OnboardingPaths.roleSelection,
        );
      },
    );
  });

  group('OnboardingBloc', () {
    test('Completing teacher role emits OnboardingRoleCompleted with updated user', () async {
      final authRepo = _FakeAuthRepository();
      final profileRepo = _FakeProfileRepository();
      final onboardingRepo = _FakeOnboardingRepository();
      profileRepo.nextUser = const User(
        id: 'user-1',
        firstName: 'Raji',
        lastName: 'Taiwo',
        email: 'raji@example.com',
        userType: 'teacher',
        onboardingStatus: 'completed',
        emailVerified: true,
        timezone: 'UTC',
      );
      authRepo.restoredSession = AuthSession(
        sessionId: 'sess-1',
        accessToken: 'acc-1',
        accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
        refreshToken: 'ref-1',
        refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 7)),
      );

      final bloc = _buildOnboardingBloc(onboardingRepo, authRepo, profileRepo);
      addTearDown(() async {
        await authRepo.readyController.close();
        await bloc.close();
      });

      bloc.add(
        const OnboardingRoleSelected(
          userType: 'teacher',
          firstName: 'Raji',
          lastName: 'Taiwo',
          timezone: 'UTC',
        ),
      );

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<OnboardingRoleSubmitting>().having((s) => s.stepIndex, 'step', 1),
          isA<OnboardingRoleSubmitting>().having((s) => s.stepIndex, 'step', 2),
          isA<OnboardingRoleSubmitting>().having((s) => s.stepIndex, 'step', 3),
          isA<OnboardingRoleCompleted>().having(
            (s) => s.nextStep,
            'nextStep',
            OnboardingNextStep.teacherOrganizationChoice,
          ),
        ]),
      );
      expect(onboardingRepo.lastUserType, 'teacher');
    });

    test('Creating organization polls until activeOrganizationId is ready', () async {
      final authRepo = _FakeAuthRepository();
      final profileRepo = _FakeProfileRepository();
      final onboardingRepo = _FakeOnboardingRepository();
      profileRepo.userSequence = (call) => User(
        id: 'user-1',
        firstName: 'Raji',
        lastName: 'Taiwo',
        email: 'raji@example.com',
        userType: 'teacher',
        onboardingStatus: 'completed',
        activeOrganizationId: call >= 2 ? 'org-1' : null,
      );

      final bloc = _buildOnboardingBloc(onboardingRepo, authRepo, profileRepo);
      addTearDown(() async {
        await authRepo.readyController.close();
        await bloc.close();
      });

      bloc.add(
        const OnboardingOrganizationSubmitted(
          CreateOrganizationInput(
            name: 'Summit STEM',
            slug: 'summit-stem',
            contactEmail: 'hi@summit.edu',
            country: 'NG',
            timezone: 'UTC',
          ),
        ),
      );

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<OnboardingOrganizationSubmitting>(),
          isA<OnboardingOrganizationProvisioning>(),
          isA<OnboardingOrganizationCreated>().having(
            (s) => s.user.activeOrganizationId,
            'activeOrganizationId',
            'org-1',
          ),
        ]),
      );
    });
  });

  group('Widget & Semantics at phone width (360x780)', () {
    Future<void> pumpPhoneScreen(
      WidgetTester tester, {
      required Widget child,
      required AuthBloc authBloc,
    }) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        BlocProvider.value(
          value: authBloc,
          child: MaterialApp(
            theme: AppTheme.lightThemeMode,
            home: child,
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets(
      'RoleSelectionPage renders web copy and triggers teacher onboarding with semantics',
      (tester) async {
        final semantics = tester.ensureSemantics();

        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        final onboardingRepo = _FakeOnboardingRepository();
        final authBloc = _buildAuthBloc(authRepo, profileRepo);
        final onboardingBloc = _buildOnboardingBloc(
          onboardingRepo,
          authRepo,
          profileRepo,
        );
        authBloc.add(
          const AuthUserUpdated(
            User(
              id: 'user-1',
              firstName: 'Raji',
              lastName: 'Taiwo',
              email: 'raji@example.com',
              userType: 'pending',
              onboardingStatus: 'pending',
              timezone: 'UTC',
            ),
          ),
        );
        await pumpPhoneScreen(
          tester,
          authBloc: authBloc,
          child: RoleSelectionPage(onboardingBloc: onboardingBloc),
        );
        addTearDown(() async {
          await onboardingBloc.close();
          await authRepo.readyController.close();
          await authBloc.close();
        });

        expect(find.text('How will you use Eduvia?'), findsOneWidget);
        expect(find.text("I'm a teacher"), findsOneWidget);
        expect(find.text("I'm a parent"), findsOneWidget);
        expect(find.text('Sign out instead'), findsOneWidget);

        await tester.tap(find.text("I'm a teacher"));
        await tester.pumpAndSettle();

        expect(onboardingRepo.lastUserType, 'teacher');
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );

    testWidgets(
      'OrganizationChoicePage renders cleanly on 360x780 with semantics',
      (tester) async {
        final semantics = tester.ensureSemantics();

        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        final authBloc = _buildAuthBloc(authRepo, profileRepo);
        await pumpPhoneScreen(
          tester,
          authBloc: authBloc,
          child: const OrganizationChoicePage(),
        );
        addTearDown(() async {
          await authRepo.readyController.close();
          await authBloc.close();
        });

        expect(find.text('Choose how you want to begin'), findsOneWidget);
        expect(find.text('Create an organization'), findsOneWidget);
        expect(find.text('Explore the marketplace'), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );

    testWidgets(
      'CreateOrganizationPage auto-generates slug and submits on 360x780',
      (tester) async {
        final semantics = tester.ensureSemantics();

        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        profileRepo.nextUser = const User(
          id: 'user-1',
          firstName: 'Raji',
          lastName: 'Taiwo',
          email: 'raji@example.com',
          userType: 'teacher',
          onboardingStatus: 'completed',
          activeOrganizationId: 'org-1',
          timezone: 'UTC',
        );
        final onboardingRepo = _FakeOnboardingRepository();
        final authBloc = _buildAuthBloc(authRepo, profileRepo);
        final onboardingBloc = _buildOnboardingBloc(
          onboardingRepo,
          authRepo,
          profileRepo,
        );
        authBloc.add(
          const AuthUserUpdated(
            User(
              id: 'user-1',
              firstName: 'Raji',
              lastName: 'Taiwo',
              email: 'raji@example.com',
              userType: 'teacher',
              onboardingStatus: 'completed',
              timezone: 'UTC',
            ),
          ),
        );

        await pumpPhoneScreen(
          tester,
          authBloc: authBloc,
          child: CreateOrganizationPage(onboardingBloc: onboardingBloc),
        );
        addTearDown(() async {
          await onboardingBloc.close();
          await authRepo.readyController.close();
          await authBloc.close();
        });

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Summit STEM Academy'),
          'Apex Learning',
        );
        await tester.pump();
        expect(
          onboardingRepo.lastOrgInput,
          isNull,
        );

        final createButton = find.text('Create academy');
        await tester.ensureVisible(createButton);
        await tester.tap(createButton);
        await tester.pumpAndSettle();

        expect(onboardingRepo.lastOrgInput?.name, 'Apex Learning');
        expect(onboardingRepo.lastOrgInput?.slug, 'apex-learning');
        expect(onboardingRepo.lastOrgInput?.country, 'NG');
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );

    testWidgets(
      'RegistrationCallbackPage and VerifyEmailPage render cleanly on 360x780',
      (tester) async {
        final semantics = tester.ensureSemantics();

        final authRepo = _FakeAuthRepository();
        final profileRepo = _FakeProfileRepository();
        final authBloc = _buildAuthBloc(authRepo, profileRepo);
        addTearDown(() async {
          await authRepo.readyController.close();
          await authBloc.close();
        });
        authBloc.emit(
          const RegistrationProvisioningPending(
            registrationRequestId: 'req-1',
            registrationContinuation: 'cont-1',
          ),
        );
        await pumpPhoneScreen(
          tester,
          authBloc: authBloc,
          child: const RegistrationCallbackPage(),
        );
        expect(find.text('Creating your Eduvia account'), findsOneWidget);
        expect(find.text('Provisioning Eduvia account'), findsOneWidget);

        authBloc.emit(
          const RegistrationVerificationPending(
            email: 'raji@example.com',
            message: 'Check raji@example.com',
          ),
        );
        await pumpPhoneScreen(
          tester,
          authBloc: authBloc,
          child: const VerifyEmailPage(),
        );
        expect(find.text('Verify your email'), findsOneWidget);
        expect(find.text('Resend code'), findsOneWidget);
        expect(find.text('Back to sign in'), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );

    test('AuthPaths constants expose expected routes', () {
      expect(AuthPaths.verifyEmail, '/verify-email');
      expect(AuthPaths.registrationCallback, '/auth-callback');
    });
  });
}
