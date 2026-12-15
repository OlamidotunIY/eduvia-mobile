import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/validators/auth_validators.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_country_field.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_divider.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_field.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_form_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_google_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_role_selector.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Sign-up page matching `eduvia-web`'s registration fields (name, email,
/// password, country/region, and Teacher/Parent role) and `/auth/register/email`.
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedCountry = 'NG';
  String _selectedRole = 'teacher';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
      RegisterSubmitted(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        timezone: DateTime.now().timeZoneName,
        country: _selectedCountry,
        role: _selectedRole,
      ),
    );
  }

  void _handleGoogleSignIn() {
    context.read<AuthBloc>().add(const GoogleSignInRequested(intent: 'signup'));
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is RegistrationVerificationPending) {
            showSnackBar(context, state.message);
          }
        },
        builder: (context, state) {
          final isAnyLoading = state is AuthLoading;
          final isRegisterLoading =
              state is AuthLoading && state.source == AuthLoadingSource.register;
          final isGoogleLoading =
              state is AuthLoading && state.source == AuthLoadingSource.google;
          final error = state is Unauthenticated ? state.message : null;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthFormHeader(
                  eyebrow: 'Get started',
                  title: 'Create your Eduvia account',
                  description:
                      'Enter your details, country, and role to get started.',
                ),
                AuthField(
                  label: 'First name',
                  hintText: 'First name',
                  controller: _firstNameController,
                  prefixIcon: Icons.person_outline,
                  autofillHints: const [AutofillHints.givenName],
                  textInputAction: TextInputAction.next,
                  validator:
                      AuthValidators.requiredText('Enter your first name.'),
                  enabled: !isAnyLoading,
                ),
                const SizedBox(height: 20),
                AuthField(
                  label: 'Last name',
                  hintText: 'Last name',
                  controller: _lastNameController,
                  prefixIcon: Icons.person_outline,
                  autofillHints: const [AutofillHints.familyName],
                  textInputAction: TextInputAction.next,
                  validator:
                      AuthValidators.requiredText('Enter your last name.'),
                  enabled: !isAnyLoading,
                ),
                const SizedBox(height: 20),
                AuthField(
                  label: 'Email address',
                  hintText: 'name@example.com',
                  controller: _emailController,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: AuthValidators.email,
                  enabled: !isAnyLoading,
                ),
                const SizedBox(height: 20),
                AuthField(
                  label: 'Password',
                  hintText: 'At least 8 characters',
                  controller: _passwordController,
                  prefixIcon: Icons.lock_outline,
                  isObscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  validator: AuthValidators.newPassword,
                  onFieldSubmitted: (_) => _submit(),
                  enabled: !isAnyLoading,
                ),
                const SizedBox(height: 20),
                AuthCountryField(
                  selectedCode: _selectedCountry,
                  enabled: !isAnyLoading,
                  onChanged: (code) => setState(() => _selectedCountry = code),
                ),
                const SizedBox(height: 20),
                AuthRoleSelector(
                  selectedRole: _selectedRole,
                  enabled: !isAnyLoading,
                  onChanged: (role) => setState(() => _selectedRole = role),
                ),
                if (error != null) ...[
                  const SizedBox(height: 20),
                  AuthErrorBanner(message: error),
                ],
                const SizedBox(height: 24),
                AuthButton(
                  label: 'Create account',
                  loadingLabel: 'Creating account…',
                  isLoading: isRegisterLoading,
                  onPressed: isAnyLoading ? null : _submit,
                ),
                const SizedBox(height: 20),
                const AuthDivider(),
                const SizedBox(height: 20),
                AuthGoogleButton(
                  label: 'Sign up with Google',
                  isLoading: isGoogleLoading,
                  onPressed: isAnyLoading ? null : _handleGoogleSignIn,
                ),
                const SizedBox(height: 24),
                AuthFooterLink(
                  prompt: 'Already have an account?',
                  actionLabel: 'Sign in',
                  onPressed: () => context.go(AuthPaths.login),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
