import 'package:eduvia_mobile/core/common/widgets/loading_screen.dart';
import 'package:flutter/material.dart';

/// Shown while the app restores the persisted session. The router leaves this
/// page as soon as the authentication state resolves.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => const LoadingScreen();
}
