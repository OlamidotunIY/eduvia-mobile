import 'package:flutter/material.dart';

/// Page heading for auth screens: optional eyebrow, title, and description
/// (web `AuthFormHeader`).
class AuthFormHeader extends StatelessWidget {
  const AuthFormHeader({
    super.key,
    required this.title,
    required this.description,
    this.eyebrow,
  });

  final String title;
  final String description;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(eyebrow!.toUpperCase(), style: textTheme.labelSmall),
          const SizedBox(height: 12),
        ],
        Text(title, style: textTheme.displaySmall),
        const SizedBox(height: 12),
        Text(description, style: textTheme.bodyMedium),
        const SizedBox(height: 32),
      ],
    );
  }
}
