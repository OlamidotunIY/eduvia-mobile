import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Forces horizontal (landscape) orientation, immersive full-bleed system chrome,
/// and screen wakelock whenever a user enters a live Lesson Board session.
///
/// Automatically restores normal device orientation and system bars on exit.
class BoardOrientationGuard extends StatefulWidget {
  const BoardOrientationGuard({
    super.key,
    required this.child,
  });

  final Widget child;

  /// Explicitly restore system orientation & edge-to-edge UI (called before popping).
  static Future<void> restoreSystemDefaults() async {
    await SystemChrome.setPreferredOrientations(const []);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    try {
      await WakelockPlus.disable();
    } catch (_) {
      // Ignore in widget tests / unsupported platforms.
    }
  }

  @override
  State<BoardOrientationGuard> createState() => _BoardOrientationGuardState();
}

class _BoardOrientationGuardState extends State<BoardOrientationGuard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enforceLandscapeBoardMode();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _enforceLandscapeBoardMode();
    }
  }

  Future<void> _enforceLandscapeBoardMode() async {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    try {
      await WakelockPlus.enable();
    } catch (_) {
      // Ignore in widget tests / unsupported platforms.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    BoardOrientationGuard.restoreSystemDefaults();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
