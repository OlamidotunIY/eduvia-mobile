import 'package:flutter/material.dart';

/// Temporary route target until its owning feature's presentation page exists.
class AppRoutePlaceholderPage extends StatelessWidget {
  const AppRoutePlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
