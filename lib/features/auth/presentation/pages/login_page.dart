import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/validators/auth_validators.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_divider.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_field.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_form_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_google_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/pending_invite_context_banner.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
      LoginSubmitted(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  void _handleGoogleSignIn() {
    final pendingRoute = sl.isRegistered<PendingDeepLinkCoordinator>()
        ? sl<PendingDeepLinkCoordinator>().pendingRoute
        : null;
    final parsed = PendingDeepLinkCoordinator.parseInviteRoute(pendingRoute);
    context.read<AuthBloc>().add(
      GoogleSignInRequested(
        intent: parsed != null ? 'signup' : 'login',
        inviteToken: parsed?.token,
        inviteKind: parsed?.kind,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isAnyLoading = state is AuthLoading;
          final isCredentialLoading =
              state is AuthLoading &&
              state.source == AuthLoadingSource.credentials;
          final isGoogleLoading =
              state is AuthLoading && state.source == AuthLoadingSource.google;
          final error = state is Unauthenticated ? state.message : null;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthFormHeader(
                  eyebrow: 'Eduvia account',
                  title: 'Welcome back',
                  description: 'Sign in to continue learning with Eduvia.',
                ),
                const PendingInviteContextBanner(),
                AuthField(
                  label: 'Email address',
                  hintText: 'name@example.com',
                  controller: _emailController,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [
                    AutofillHints.username,
                    AutofillHints.email,
                  ],
                  textInputAction: TextInputAction.next,
                  validator: AuthValidators.email,
                  enabled: !isAnyLoading,
                ),
                const SizedBox(height: 20),
                AuthField(
                  label: 'Password',
                  hintText: 'Enter your password',
                  controller: _passwordController,
                  prefixIcon: Icons.lock_outline,
                  isObscureText: true,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  validator: AuthValidators.requiredPassword,
                  onFieldSubmitted: (_) => _submit(),
                  enabled: !isAnyLoading,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push(AuthPaths.forgotPassword),
                    style: context.buttonStyles.link,
                    child: const Text('Forgot password?'),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 20),
                  AuthErrorBanner(message: error),
                ],
                const SizedBox(height: 20),
                AuthButton(
                  label: 'Sign in',
                  loadingLabel: 'Signing in…',
                  isLoading: isCredentialLoading,
                  onPressed: isAnyLoading ? null : _submit,
                ),
                const SizedBox(height: 20),
                const AuthDivider(),
                const SizedBox(height: 20),
                AuthGoogleButton(
                  isLoading: isGoogleLoading,
                  onPressed: isAnyLoading ? null : _handleGoogleSignIn,
                ),
                const SizedBox(height: 24),
                AuthFooterLink(
                  prompt: 'New to Eduvia?',
                  actionLabel: 'Create an account',
                  onPressed: () => context.go(AuthPaths.signUp),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
