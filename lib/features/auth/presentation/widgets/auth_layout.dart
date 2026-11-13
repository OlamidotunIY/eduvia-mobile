import 'package:eduvia_mobile/core/common/widgets/app_logo.dart';
import 'package:flutter/material.dart';

/// Shared scaffold for every unauthenticated screen, matching the web
/// `AuthLayout`: logo pinned at the top, then a scrollable, width-constrained
/// content column. Pages compose their content from the other `Auth*` widgets.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child});

  /// Matches the web `max-w-xl` content column.
  static const maxContentWidth = 576.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppLogo(size: 32, showWordmark: true),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: maxContentWidth,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
