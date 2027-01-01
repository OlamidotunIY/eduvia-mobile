import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/rbac/rbac_state.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/device_verification_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/registration_callback_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/sign_up_page.dart';
import 'package:eduvia_mobile/features/auth/presentation/pages/verify_email_page.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/add_payment_method_page.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/checkout_payment_page.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/pages/classroom_detail_page.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/pages/classrooms_page.dart';
import 'package:eduvia_mobile/features/command_center/presentation/pages/command_center_page.dart';
import 'package:eduvia_mobile/features/home/presentation/pages/home_page.dart';
import 'package:eduvia_mobile/features/invitations/presentation/pages/organization_invite_page.dart';
import 'package:eduvia_mobile/features/invitations/presentation/pages/parent_invite_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/calendar_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/lesson_board_page.dart';
import 'package:eduvia_mobile/features/lessons/presentation/pages/lesson_detail_page.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/pages/academy_detail_page.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/pages/marketplace_page.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/pages/my_applications_page.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/pages/messages_page.dart';
import 'package:eduvia_mobile/features/messages/presentation/pages/messages_room_page.dart';
import 'package:eduvia_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/pages/create_organization_page.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/pages/organization_choice_page.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/pages/role_selection_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/appearance_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/classroom_media_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/educator_portfolio_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/family_oversight_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/general_profile_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/help_support_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/notification_preferences_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_applications_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_parents_invites_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_payment_methods_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_policies_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_roles_permissions_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_scheduling_automation_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_subscription_plan_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_team_members_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_tuition_plans_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/org_wallet_payouts_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/parent_children_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/security_sessions_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/student_academics_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_applications_section_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_availability_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_booking_policy_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/teacher_payouts_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/pages/tuition_billing_page.dart';
import 'package:eduvia_mobile/features/progress/presentation/pages/progress_hub_page.dart';
import 'package:eduvia_mobile/features/progress/presentation/pages/student_mastery_page.dart';
import 'package:eduvia_mobile/features/splash/presentation/pages/splash_page.dart';
import 'package:eduvia_mobile/router/app_navigation_shell.dart';
import 'package:eduvia_mobile/router/auth_refresh_notifier.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:eduvia_mobile/router/paths/billing_paths.dart';
import 'package:eduvia_mobile/router/paths/calendar_paths.dart';
import 'package:eduvia_mobile/router/paths/classrooms_paths.dart';
import 'package:eduvia_mobile/router/paths/command_center_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/invite_paths.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:eduvia_mobile/router/paths/marketplace_paths.dart';
import 'package:eduvia_mobile/router/paths/messages_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:eduvia_mobile/router/paths/splash_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    PendingDeepLinkCoordinator? deepLinkCoordinator,
  })  : _authBloc = authBloc,
        _deepLinkCoordinator =
            deepLinkCoordinator ?? PendingDeepLinkCoordinator() {
    _authRefreshNotifier = AuthRefreshNotifier(authBloc);
    router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: SplashPaths.splash,
      refreshListenable: Listenable.merge([
        _authRefreshNotifier,
        _deepLinkCoordinator,
      ]),
      redirect: _redirect,
      routes: [
        GoRoute(
          path: SplashPaths.splash,
          name: 'splash',
          builder: (_, _) => const SplashPage(),
        ),
        GoRoute(
          path: AuthPaths.login,
          name: 'login',
          builder: (_, _) => const LoginPage(),
        ),
        GoRoute(
          path: AuthPaths.signUp,
          name: 'signUp',
          builder: (_, _) => const SignUpPage(),
        ),
        GoRoute(
          path: AuthPaths.forgotPassword,
          name: 'forgotPassword',
          builder: (_, _) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: AuthPaths.deviceVerification,
          name: 'deviceVerification',
          builder: (_, _) => const DeviceVerificationPage(),
        ),
        GoRoute(
          path: AuthPaths.verifyEmail,
          name: 'verifyEmail',
          builder: (_, _) => const VerifyEmailPage(),
        ),
        GoRoute(
          path: AuthPaths.registrationCallback,
          name: 'registrationCallback',
          builder: (_, _) => const RegistrationCallbackPage(),
        ),
        GoRoute(
          path: OnboardingPaths.roleSelection,
          name: 'onboarding',
          builder: (_, _) => const RoleSelectionPage(),
        ),
        GoRoute(
          path: OnboardingPaths.organizationChoice,
          name: 'onboardingOrganization',
          builder: (_, _) => const OrganizationChoicePage(),
        ),
        GoRoute(
          path: OnboardingPaths.createOrganization,
          name: 'onboardingCreateOrganization',
          builder: (_, _) => const CreateOrganizationPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppNavigationShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              navigatorKey: _homeNavigatorKey,
              routes: [
                GoRoute(
                  path: HomePaths.home,
                  name: 'home',
                  builder: (context, _) {
                    final user = _watchUser(context);
                    final mode = _watchMode(context, user);
                    return mode == AppWorkspaceMode.marketplace
                        ? const MarketplacePage()
                        : const HomePage();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _classroomsNavigatorKey,
              routes: [
                GoRoute(
                  path: ClassroomsPaths.classrooms,
                  name: 'classrooms',
                  builder: (context, _) {
                    final user = _watchUser(context);
                    if (user?.isParent ?? false) {
                      return const ParentChildrenPage(showBackButton: false);
                    }
                    final mode = _watchMode(context, user);
                    if (mode == AppWorkspaceMode.marketplace &&
                        (user?.isTeacher ?? true)) {
                      return const MyApplicationsPage();
                    }
                    return const ClassroomsPage();
                  },
                  routes: [
                    GoRoute(
                      path: ClassroomsRouteSegments.classroomDetail,
                      name: 'classroomDetail',
                      builder: (_, state) => ClassroomDetailPage(
                        classroomId: state.pathParameters['classroomId'] ?? '',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _assessmentsNavigatorKey,
              routes: [
                GoRoute(
                  path: MessagesPaths.messages,
                  name: 'messages',
                  builder: (_, _) => const MessagesPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _progressNavigatorKey,
              routes: [
                GoRoute(
                  path: CalendarPaths.calendar,
                  name: 'calendar',
                  builder: (context, _) {
                    final user = _watchUser(context);
                    final mode = _watchMode(context, user);
                    if (mode == AppWorkspaceMode.marketplace) {
                      return const NotificationsPage();
                    }
                    final isParent = user?.isParent ?? false;
                    return isParent
                        ? const ProgressHubPage()
                        : const CalendarPage();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _moreNavigatorKey,
              routes: [
                GoRoute(
                  path: MorePaths.more,
                  name: 'more',
                  builder: (_, _) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: MarketplacePaths.academyDetailPattern,
          name: 'academyDetail',
          builder: (_, state) => AcademyDetailPage(
            slugOrId: state.pathParameters['slugOrId'] ?? '',
          ),
        ),
        GoRoute(
          path: CommandCenterPaths.commandCenter,
          name: 'commandCenter',
          builder: (_, _) => const CommandCenterPage(),
        ),
        GoRoute(
          path: HomePaths.notifications,
          name: 'notifications',
          builder: (_, _) => const NotificationsPage(standalone: true),
        ),
        GoRoute(
          path: MorePaths.generalProfile,
          name: 'generalProfile',
          builder: (_, _) => const GeneralProfilePage(),
        ),
        GoRoute(
          path: MorePaths.security,
          name: 'securitySessions',
          builder: (_, _) => const SecuritySessionsPage(),
        ),
        GoRoute(
          path: MorePaths.notifications,
          name: 'notificationPreferences',
          builder: (_, _) => const NotificationPreferencesPage(),
        ),
        GoRoute(
          path: MorePaths.appearance,
          name: 'appearance',
          builder: (_, _) => const AppearancePage(),
        ),
        GoRoute(
          path: MorePaths.children,
          name: 'parentChildren',
          builder: (_, _) => const ParentChildrenPage(),
        ),
        GoRoute(
          path: MorePaths.familyControls,
          name: 'familyOversight',
          builder: (_, _) => const FamilyOversightPage(),
        ),
        GoRoute(
          path: MorePaths.billing,
          name: 'tuitionBilling',
          builder: (_, _) => const TuitionBillingPage(),
        ),
        GoRoute(
          path: MorePaths.academics,
          name: 'studentAcademics',
          builder: (_, _) => const StudentAcademicsPage(),
        ),
        GoRoute(
          path: ProgressPaths.progress,
          name: 'progressHub',
          builder: (_, _) => const ProgressHubPage(),
        ),
        GoRoute(
          path: ProgressPaths.studentDetailPattern,
          name: 'studentMastery',
          builder: (_, state) => StudentMasteryPage(
            studentId: state.pathParameters['studentId'] ?? '',
            orgId: state.uri.queryParameters['orgId'],
            studentName: state.uri.queryParameters['name'],
          ),
        ),
        GoRoute(
          path: MorePaths.classroomMedia,
          name: 'classroomMedia',
          builder: (_, _) => const ClassroomMediaPage(),
        ),
        GoRoute(
          path: MorePaths.educatorPortfolio,
          name: 'educatorPortfolio',
          builder: (_, _) => const EducatorPortfolioPage(),
        ),
        GoRoute(
          path: MorePaths.teacherAvailability,
          name: 'teacherAvailability',
          builder: (_, _) => const TeacherAvailabilityPage(),
        ),
        GoRoute(
          path: MorePaths.teacherBookingPolicy,
          name: 'teacherBookingPolicy',
          builder: (_, _) => const TeacherBookingPolicyPage(),
        ),
        GoRoute(
          path: MorePaths.teacherPayouts,
          name: 'teacherPayouts',
          builder: (_, _) => const TeacherPayoutsPage(),
        ),
        GoRoute(
          path: MorePaths.teachingPreferences,
          name: 'teachingPreferences',
          builder: (_, _) => const TeacherPayoutsPage(),
        ),
        GoRoute(
          path: MorePaths.applications,
          name: 'teacherApplicationsSection',
          builder: (_, _) => const TeacherApplicationsSectionPage(),
        ),
        GoRoute(
          path: MorePaths.orgTeamMembers,
          name: 'orgTeamMembers',
          builder: (_, _) => const OrgTeamMembersPage(),
        ),
        GoRoute(
          path: MorePaths.orgRoles,
          name: 'orgRolesPermissions',
          builder: (_, _) => const OrgRolesPermissionsPage(),
        ),
        GoRoute(
          path: MorePaths.orgApplications,
          name: 'orgApplications',
          builder: (_, _) => const OrgApplicationsPage(),
        ),
        GoRoute(
          path: MorePaths.orgParents,
          name: 'orgParentsInvites',
          builder: (_, _) => const OrgParentsInvitesPage(),
        ),
        GoRoute(
          path: MorePaths.orgScheduling,
          name: 'orgSchedulingAutomation',
          builder: (_, _) => const OrgSchedulingAutomationPage(),
        ),
        GoRoute(
          path: MorePaths.orgPolicies,
          name: 'orgPolicies',
          builder: (_, _) => const OrgPoliciesPage(),
        ),
        GoRoute(
          path: MorePaths.orgSubscriptionPlan,
          name: 'orgSubscriptionPlan',
          builder: (_, _) => const OrgSubscriptionPlanPage(),
        ),
        GoRoute(
          path: MorePaths.orgPaymentMethods,
          name: 'orgPaymentMethods',
          builder: (_, _) => const OrgPaymentMethodsPage(),
        ),
        GoRoute(
          path: MorePaths.orgTuitionPlans,
          name: 'orgTuitionPlans',
          builder: (_, _) => const OrgTuitionPlansPage(),
        ),
        GoRoute(
          path: MorePaths.orgWalletPayouts,
          name: 'orgWalletPayouts',
          builder: (_, _) => const OrgWalletPayoutsPage(),
        ),
        GoRoute(
          path: MorePaths.orgPlan,
          name: 'orgPlanWallet',
          builder: (_, _) => const OrgSubscriptionPlanPage(),
        ),
        GoRoute(
          path: MorePaths.support,
          name: 'helpSupport',
          builder: (_, _) => const HelpSupportPage(),
        ),
        GoRoute(
          path: InvitePaths.organizationPattern,
          name: 'organizationInvite',
          builder: (_, state) => OrganizationInvitePage(
            token: state.pathParameters['token'] ?? '',
          ),
        ),
        GoRoute(
          path: InvitePaths.parentPattern,
          name: 'parentInvite',
          builder: (_, state) => ParentInvitePage(
            token: state.pathParameters['token'] ?? '',
          ),
        ),
        GoRoute(
          path: BillingPaths.addCard,
          name: 'addPaymentMethod',
          builder: (_, state) => AddPaymentMethodPage(
            args: state.extra is AddPaymentMethodArgs
                ? state.extra as AddPaymentMethodArgs
                : null,
          ),
        ),
        GoRoute(
          path: BillingPaths.checkout,
          name: 'billingCheckout',
          builder: (_, state) {
            final extra = state.extra;
            if (extra is CheckoutPaymentArgs) {
              return CheckoutPaymentPage(args: extra);
            }
            return const HomePage();
          },
        ),
        GoRoute(
          path: MessagesPaths.roomPattern,
          name: 'messageRoom',
          builder: (_, state) {
            final extra = state.extra;
            return MessagesRoomPage(
              conversationId: state.pathParameters['conversationId'] ?? '',
              initialConversation: extra is ChatConversation ? extra : null,
            );
          },
        ),
        GoRoute(
          path: LessonsPaths.lessonDetail,
          name: 'lessonDetail',
          builder: (_, state) => LessonDetailPage(
            lessonId: state.pathParameters['lessonId'] ?? '',
          ),
          routes: [
            GoRoute(
              path: LessonsRouteSegments.lessonBoard,
              name: 'lessonBoard',
              builder: (_, state) => LessonBoardPage(
                lessonId: state.pathParameters['lessonId'] ?? '',
              ),
            ),
          ],
        ),
      ],
    );
  }

  final AuthBloc _authBloc;
  final PendingDeepLinkCoordinator _deepLinkCoordinator;
  final _rootNavigatorKey = GlobalKey<NavigatorState>();
  final _homeNavigatorKey = GlobalKey<NavigatorState>();
  final _classroomsNavigatorKey = GlobalKey<NavigatorState>();
  final _assessmentsNavigatorKey = GlobalKey<NavigatorState>();
  final _progressNavigatorKey = GlobalKey<NavigatorState>();
  final _moreNavigatorKey = GlobalKey<NavigatorState>();
  late final AuthRefreshNotifier _authRefreshNotifier;
  late final GoRouter router;

  static const _publicAuthPaths = {
    AuthPaths.login,
    AuthPaths.signUp,
    AuthPaths.forgotPassword,
    AuthPaths.resetPassword,
  };

  String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    if (PendingDeepLinkCoordinator.isInviteRoute(location)) {
      _deepLinkCoordinator.handleIncomingUri(state.uri);
    }

    final isOnSplash = location == SplashPaths.splash;
    final isOnPublicAuth = _publicAuthPaths.contains(location);
    final isOnDeviceVerification = location == AuthPaths.deviceVerification;
    final isOnVerifyEmail = location == AuthPaths.verifyEmail;
    final isOnRegistrationCallback = location == AuthPaths.registrationCallback;

    return switch (_authBloc.state) {
      Authenticated(:final user) => _redirectAuthenticated(
        location: location,
        user: user,
        isOnSplash: isOnSplash,
        isOnPublicAuth: isOnPublicAuth,
        isOnDeviceVerification: isOnDeviceVerification,
        isOnVerifyEmail: isOnVerifyEmail,
        isOnRegistrationCallback: isOnRegistrationCallback,
      ),
      DeviceVerificationPending() =>
        isOnDeviceVerification ? null : AuthPaths.deviceVerification,
      RegistrationProvisioningPending() =>
        isOnRegistrationCallback ? null : AuthPaths.registrationCallback,
      RegistrationVerificationPending() =>
        isOnVerifyEmail ? null : AuthPaths.verifyEmail,
      Unauthenticated() =>
        isOnPublicAuth ? null : AuthPaths.login,
      AuthInitial() => isOnSplash ? null : SplashPaths.splash,
      AuthLoading() => null,
    };
  }

  String? _redirectAuthenticated({
    required String location,
    required User user,
    required bool isOnSplash,
    required bool isOnPublicAuth,
    required bool isOnDeviceVerification,
    required bool isOnVerifyEmail,
    required bool isOnRegistrationCallback,
  }) {
    final hasActiveOrg =
        user.activeOrganizationId != null &&
        user.activeOrganizationId!.isNotEmpty;

    if (!user.isOnboardingCompleted) {
      return location == OnboardingPaths.roleSelection
          ? null
          : OnboardingPaths.roleSelection;
    }

    final pendingInvite = _deepLinkCoordinator.pendingRoute;
    if (pendingInvite != null && pendingInvite.isNotEmpty) {
      if (location == pendingInvite) {
        _deepLinkCoordinator.consumePendingRoute();
        return null;
      }
      _deepLinkCoordinator.consumePendingRoute();
      return pendingInvite;
    }

    final isOnTeacherOrgRoute =
        location == OnboardingPaths.organizationChoice ||
        location == OnboardingPaths.createOrganization;
    if (isOnTeacherOrgRoute) {
      return user.isTeacher && !hasActiveOrg ? null : HomePaths.home;
    }

    if (location == OnboardingPaths.roleSelection) {
      return user.isTeacher && !hasActiveOrg
          ? OnboardingPaths.organizationChoice
          : HomePaths.home;
    }

    if (isOnSplash ||
        isOnPublicAuth ||
        isOnDeviceVerification ||
        isOnVerifyEmail ||
        isOnRegistrationCallback) {
      return HomePaths.home;
    }

    final rbac = RbacState.fromUser(user);
    if (!rbac.canAccessRoute(location)) {
      return location.startsWith(MorePaths.more)
          ? MorePaths.more
          : HomePaths.home;
    }

    if (location == CommandCenterPaths.commandCenter &&
        !AppWorkspaceModeCubit.canAccessDashboard(user)) {
      return HomePaths.home;
    }

    return null;
  }

  static User? _watchUser(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    return userState is AppUserAuthenticated ? userState.user : null;
  }

  static AppWorkspaceMode _watchMode(BuildContext context, User? user) {
    if (user == null) return AppWorkspaceMode.marketplace;
    try {
      return context.watch<AppWorkspaceModeCubit>().effectiveModeFor(user);
    } on Object {
      return AppWorkspaceModeCubit.hasActiveOrganization(user) ||
              (user.isStudent || user.isAdmin)
          ? AppWorkspaceMode.dashboard
          : AppWorkspaceMode.marketplace;
    }
  }

  void dispose() {
    router.dispose();
    _authRefreshNotifier.dispose();
  }
}
