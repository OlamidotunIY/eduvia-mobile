import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// "or continue with" separator between the form and alternative sign-in.
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label = 'or continue with'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Row(
      children: [
        Expanded(child: Divider(color: pallet.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Expanded(child: Divider(color: pallet.border)),
      ],
    );
  }
}
