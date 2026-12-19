import 'package:eduvia_mobile/core/common/widgets/app_logo.dart';
import 'package:flutter/material.dart';

/// Shared unauthenticated & onboarding scaffold matching web's pinned top
/// logo and width-constrained scrollable column (`max-w-xl`).
class EduviaUnauthScaffold extends StatelessWidget {
  const EduviaUnauthScaffold({
    super.key,
    required this.child,
    this.maxContentWidth = 576.0,
  });

  final Widget child;
  final double maxContentWidth;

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
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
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
