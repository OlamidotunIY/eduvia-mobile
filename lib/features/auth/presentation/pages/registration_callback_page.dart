import 'package:eduvia_mobile/core/common/widgets/eduvia_step_progress_card.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_form_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles the asynchronous Google sign-up registration provisioning wait and
/// one-time session handoff, mirroring `eduvia-web/src/features/authentication/
/// presentation/pages/auth-callback.page.tsx`.
class RegistrationCallbackPage extends StatelessWidget {
  const RegistrationCallbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final pending = state is RegistrationProvisioningPending
            ? state
            : null;
        final isAwaitingProvisioning = pending == null || pending.stepIndex <= 1;
        final error = pending?.errorMessage;

        return AuthLayout(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthFormHeader(
                eyebrow: 'Google sign-up',
                title: error != null
                    ? 'Could not complete sign-in'
                    : isAwaitingProvisioning
                    ? 'Creating your Eduvia account'
                    : 'Finalizing your session',
                description: error != null
                    ? 'Please review the message below and try again.'
                    : isAwaitingProvisioning
                    ? 'Securely connecting your Google account to Eduvia.'
                    : 'Your account is ready. Signing you in now…',
              ),
              MergeSemantics(
                child: EduviaStepProgressCard(
                  title: isAwaitingProvisioning
                      ? 'Provisioning account'
                      : 'Starting session',
                  subtitle: isAwaitingProvisioning
                      ? 'Waiting for real-time confirmation from the registration service…'
                      : 'Loading your Eduvia profile and onboarding status…',
                  steps: [
                    const EduviaProgressStep(
                      label: 'Verified Google account',
                      status: EduviaProgressStepStatus.done,
                    ),
                    EduviaProgressStep(
                      label: 'Provisioning Eduvia account',
                      status: isAwaitingProvisioning
                          ? EduviaProgressStepStatus.active
                          : EduviaProgressStepStatus.done,
                    ),
                    EduviaProgressStep(
                      label: 'Starting your workspace session',
                      status: isAwaitingProvisioning
                          ? EduviaProgressStepStatus.pending
                          : EduviaProgressStepStatus.active,
                    ),
                  ],
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 20),
                AuthErrorBanner(message: error),
                const SizedBox(height: 20),
                if (pending != null)
                  AuthButton(
                    label: 'Retry connection',
                    onPressed: () => context.read<AuthBloc>().add(
                      RegistrationCompletionCheckRequested(
                        registrationRequestId: pending.registrationRequestId,
                        registrationContinuation:
                            pending.registrationContinuation,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              AuthButton(
                label: 'Back to sign in',
                variant: AuthButtonVariant.outline,
                onPressed: () => context.read<AuthBloc>().add(
                  const RegistrationHandoffCancelled(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
