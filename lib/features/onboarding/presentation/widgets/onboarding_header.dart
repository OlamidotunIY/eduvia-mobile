import 'package:flutter/material.dart';

/// Academic onboarding section header mirroring `eduvia-web`'s onboarding
/// pages (`Welcome to Eduvia` / `Teacher onboarding`).
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: textTheme.labelSmall),
        const SizedBox(height: 10),
        Text(title, style: textTheme.displaySmall),
        const SizedBox(height: 12),
        Text(description, style: textTheme.bodyMedium),
      ],
    );
  }
}
