import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Destructive alert for auth failures (web `AuthErrorBanner`). Renders
/// nothing when [message] is null or empty.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null || text.isEmpty) return const SizedBox.shrink();

    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: pallet.card,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: pallet.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Something went wrong',
              style: textTheme.labelLarge?.copyWith(color: pallet.destructive),
            ),
            const SizedBox(height: 2),
            Text(
              text,
              style: textTheme.bodyMedium?.copyWith(
                color: pallet.destructive.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
