import 'package:eduvia_mobile/core/common/widgets/eduvia_unauth_scaffold.dart';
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
    return EduviaUnauthScaffold(
      maxContentWidth: maxContentWidth,
      child: child,
    );
  }
}
