import 'package:flutter/material.dart';

/// Primary-action button for auth forms. Wraps the themed button variants and
/// adds the loading state used while a request is in flight.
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
    final action = isLoading ? null : onPressed;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              // The button supplies its foreground color through IconTheme.
              color: IconTheme.of(context).color,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            isLoading ? (loadingLabel ?? label) : label,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return SizedBox(
      width: double.infinity,
      child: switch (variant) {
        AuthButtonVariant.primary => FilledButton(
          onPressed: action,
          child: child,
        ),
        AuthButtonVariant.outline => OutlinedButton(
          onPressed: action,
          child: child,
        ),
      },
    );
  }
}
