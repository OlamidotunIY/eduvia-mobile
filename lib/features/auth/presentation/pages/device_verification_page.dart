import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_button.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_form_header.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:eduvia_mobile/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DeviceVerificationPage extends StatefulWidget {
  const DeviceVerificationPage({super.key});

  @override
  State<DeviceVerificationPage> createState() => _DeviceVerificationPageState();
}

class _DeviceVerificationPageState extends State<DeviceVerificationPage> {
  String _otp = '';

  void _verify(String email) {
    if (_otp.length != 6) {
      showSnackBar(context, 'Enter the six-digit verification code.');
      return;
    }
    context.read<AuthBloc>().add(DeviceOtpSubmitted(email: email, otp: _otp));
  }

  void _resendCode(String email) {
    context.read<AuthBloc>().add(DeviceOtpResendRequested(email: email));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          final message = state.message;
          if (message != null) showSnackBar(context, message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        // While loading or between states keep the last known email visible.
        final pending = state is DeviceVerificationPending ? state : null;
        final email = pending?.email ?? '';

        return AuthLayout(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthFormHeader(
                eyebrow: 'Security check',
                title: 'Verify this device',
                description: 'Enter the six-digit code sent to $email.',
              ),
              OtpCodeField(
                onChanged: (otp) => setState(() => _otp = otp),
                onCompleted: (otp) => setState(() => _otp = otp),
              ),
              if (pending != null) ...[
                const SizedBox(height: 16),
                Text(
                  pending.message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 32),
              AuthButton(
                label: 'Verify device',
                loadingLabel: 'Verifying…',
                isLoading: isLoading,
                onPressed: _otp.length == 6 && email.isNotEmpty
                    ? () => _verify(email)
                    : null,
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: isLoading || email.isEmpty
                      ? null
                      : () => _resendCode(email),
                  style: context.buttonStyles.link,
                  child: const Text('Resend code'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
