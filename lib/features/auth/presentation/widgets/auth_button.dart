import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:flutter/material.dart';

/// Primary-action button for auth forms, backed by the shared [EduviaButton].
enum AuthButtonVariant { primary, outline }

class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
    this.variant = AuthButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Text shown while [isLoading]; defaults to [label].
  final String? loadingLabel;
  final AuthButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    return EduviaButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      loadingLabel: loadingLabel,
      variant: switch (variant) {
        AuthButtonVariant.primary => EduviaButtonVariant.primary,
        AuthButtonVariant.outline => EduviaButtonVariant.outline,
      },
    );
  }
}
