import 'package:flutter/material.dart';

/// Shared motion curves and durations grounded in Emil Kowalski's animation
/// engineering discipline (`emil-design-eng` & `animate`):
/// - UI interactions stay brisk (`<= 240ms`) with custom ease-out curves
/// - Enter transitions never originate from `scale(0)` (`>= 0.96` + opacity)
/// - Reduced-motion preferences skip transform motion immediately
abstract final class EduviaMotion {
  static const Curve easeOut = Cubic(0.22, 1, 0.36, 1);
  static const Duration pressDown = Duration(milliseconds: 110);
  static const Duration pressUp = Duration(milliseconds: 180);
  static const Duration stateSwitch = Duration(milliseconds: 220);
}

/// Adds subtle, interruptible physical press compression to tappable cards and
/// tiles while automatically disabling scale motion under `disableAnimations`.
class EduviaPressable extends StatefulWidget {
  const EduviaPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.98,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enabled;

  @override
  State<EduviaPressable> createState() => _EduviaPressableState();
}

class _EduviaPressableState extends State<EduviaPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isInteractive = widget.enabled && widget.onTap != null;

    if (!isInteractive || reduceMotion) {
      return widget.child;
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: _pressed ? EduviaMotion.pressDown : EduviaMotion.pressUp,
        curve: EduviaMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Smooth state switcher (loading -> loaded / error / empty) pairing opacity
/// and a subtle `0.97 -> 1.0` settle, respecting reduced motion.
class EduviaStateTransition extends StatelessWidget {
  const EduviaStateTransition({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return AnimatedSwitcher(
      duration: EduviaMotion.stateSwitch,
      switchInCurve: EduviaMotion.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (widget, animation) {
        final scale = Tween<double>(begin: 0.975, end: 1.0).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: scale, child: widget),
        );
      },
      child: child,
    );
  }
}
