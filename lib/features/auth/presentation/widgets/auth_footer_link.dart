import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:flutter/material.dart';

/// Centered "prompt + link" line below auth forms, e.g.
/// "New to Eduvia? Create an account".
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onPressed,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(prompt, style: Theme.of(context).textTheme.bodyMedium),
          TextButton(
            onPressed: onPressed,
            style: context.buttonStyles.link,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
