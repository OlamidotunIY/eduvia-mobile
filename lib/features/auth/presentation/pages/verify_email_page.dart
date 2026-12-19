import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_form_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Email OTP verification page for new email registrations, mirroring
/// `eduvia-web/src/features/authentication/presentation/pages/verify-email.page.tsx`.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  String _otp = '';

  void _verify(RegistrationVerificationPending pending) {
    if (_otp.length != 6) {
      showSnackBar(context, 'Enter the six-digit verification code.');
      return;
    }
    context.read<AuthBloc>().add(
      RegistrationOtpSubmitted(
        email: pending.email,
        otp: _otp,
        registrationRequestId: pending.registrationRequestId,
        registrationContinuation: pending.registrationContinuation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated && state.message != null) {
          showSnackBar(context, state.message!);
        }
      },
      builder: (context, state) {
        final pending = state is RegistrationVerificationPending
            ? state
            : null;
        final email = pending?.email ?? '';
        final isSubmitting = pending?.isSubmitting ?? false;

        return AuthLayout(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthFormHeader(
                eyebrow: 'Email verification',
                title: 'Verify your email',
                description: email.isNotEmpty
                    ? 'Enter the six-digit code sent to $email.'
                    : 'Enter the six-digit code sent to your email address.',
              ),
              OtpCodeField(
                onChanged: (otp) => setState(() => _otp = otp),
                onCompleted: (otp) => setState(() => _otp = otp),
              ),
              if (pending != null && pending.message.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  pending.message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 32),
              AuthButton(
                label: 'Verify email',
                loadingLabel: 'Verifying…',
                isLoading: isSubmitting,
                onPressed: _otp.length == 6 && pending != null && !isSubmitting
                    ? () => _verify(pending)
                    : null,
              ),
              const SizedBox(height: 16),
              Center(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: isSubmitting || pending == null || email.isEmpty
                          ? null
                          : () => context.read<AuthBloc>().add(
                              RegistrationOtpResendRequested(
                                email: email,
                                registrationRequestId:
                                    pending.registrationRequestId,
                                registrationContinuation:
                                    pending.registrationContinuation,
                              ),
                            ),
                      style: context.buttonStyles.link,
                      child: const Text('Resend code'),
                    ),
                    TextButton(
                      onPressed: isSubmitting
                          ? null
                          : () => context.read<AuthBloc>().add(
                              const RegistrationHandoffCancelled(),
                            ),
                      style: context.buttonStyles.ghost,
                      child: const Text('Back to sign in'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
