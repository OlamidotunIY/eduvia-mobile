import 'package:flutter/material.dart';

/// The Eduvia brand mark (the same logo the web app uses), with an optional
/// "eduvia" wordmark beside it.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96, this.showWordmark = false});

  static const assetPath = 'assets/branding/eduvia_logo.png';

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.12),
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        semanticLabel: 'Eduvia logo',
      ),
    );
    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.25),
        Text(
          'eduvia',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: size * 0.55,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
