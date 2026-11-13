import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/features/auth/presentation/validators/auth_validators.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_field.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_form_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Forgot-password form. Submission is not connected to the API yet.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    showSnackBar(context, 'Password reset will be connected soon.');
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthFormHeader(
              eyebrow: 'Account recovery',
              title: 'Reset your password',
              description:
                  'Enter your email address and we will send you a link to reset your password.',
            ),
            AuthField(
              label: 'Email address',
              hintText: 'name@example.com',
              controller: _emailController,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.done,
              validator: AuthValidators.email,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            AuthButton(label: 'Send reset link', onPressed: _submit),
            const SizedBox(height: 24),
            AuthFooterLink(
              prompt: 'Remembered it?',
              actionLabel: 'Back to sign in',
              onPressed: () => context.go(AuthPaths.login),
            ),
          ],
        ),
      ),
    );
  }
}
