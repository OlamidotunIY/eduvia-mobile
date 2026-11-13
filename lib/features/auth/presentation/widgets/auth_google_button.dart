import 'package:eduvia_mobile/core/common/widgets/google_logo.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Modern Google sign-in button following official identity guidelines and
/// matching Eduvia's web styling.
class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    super.key,
    required this.onPressed,
    this.label = 'Continue with Google',
    this.loadingLabel = 'Connecting to Google…',
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final String loadingLabel;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final action = isLoading ? null : onPressed;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: action,
        style: OutlinedButton.styleFrom(
          backgroundColor: pallet.isDark
              ? pallet.card
              : pallet.card,
          foregroundColor: pallet.foreground,
          side: BorderSide(
            color: pallet.isDark ? pallet.input : pallet.border,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          elevation: pallet.isDark ? 0 : 0.5,
          shadowColor: Colors.black.withValues(alpha: 0.05),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            if (isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: pallet.foreground,
                ),
              )
            else
              const GoogleLogo(size: 20),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                isLoading ? loadingLabel : label,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.1,
                  color: pallet.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
