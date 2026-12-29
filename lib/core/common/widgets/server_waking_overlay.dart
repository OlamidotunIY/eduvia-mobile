import 'dart:async';
import 'dart:math' as math;

import 'package:eduvia_mobile/core/common/widgets/app_logo.dart';
import 'package:eduvia_mobile/core/network/server_wake_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Full-screen minimal overlay shown when the cloud backend is spinning up.
class ServerWakingOverlay extends StatelessWidget {
  const ServerWakingOverlay({super.key, required this.coordinator});

  final ServerWakeCoordinator coordinator;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ServerWakeState>(
      valueListenable: coordinator.state,
      builder: (context, wakeState, _) {
        return IgnorePointer(
          ignoring: !wakeState.active,
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 240),
            child: wakeState.active
                ? _ServerWakingView(
                    key: const ValueKey('server-waking-active'),
                    wakeState: wakeState,
                    onRetry: coordinator.retryNow,
                  )
                : const SizedBox.shrink(key: ValueKey('server-waking-idle')),
          ),
        );
      },
    );
  }
}

class _ServerWakingView extends StatefulWidget {
  const _ServerWakingView({
    super.key,
    required this.wakeState,
    required this.onRetry,
  });

  final ServerWakeState wakeState;
  final VoidCallback onRetry;

  @override
  State<_ServerWakingView> createState() => _ServerWakingViewState();
}

class _ServerWakingViewState extends State<_ServerWakingView> {
  Timer? _ticker;
  int _elapsedSec = 0;

  @override
  void initState() {
    super.initState();
    _syncElapsed();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _syncElapsed());
  }

  @override
  void didUpdateWidget(covariant _ServerWakingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wakeState.startedAt != widget.wakeState.startedAt) {
      _syncElapsed();
    }
  }

  void _syncElapsed() {
    final startedAt = widget.wakeState.startedAt;
    if (startedAt == null) return;
    final next = math.max(0, DateTime.now().difference(startedAt).inSeconds);
    if (next != _elapsedSec && mounted) {
      setState(() => _elapsedSec = next);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final state = widget.wakeState;

    final isReady = state.ec2State == 'ready';
    final serverBooted =
        isReady || state.ec2State == 'running' || _elapsedSec >= 22;

    final progress = isReady
        ? 1.0
        : math.min(0.92, 0.10 + (1 - math.exp(-_elapsedSec / 55)) * 0.82);

    final title = isReady
        ? '${state.displayName} is ready'
        : state.timedOut
            ? 'Still starting up'
            : 'Waking up ${state.displayName}';

    final description = isReady
        ? 'Connecting your workspace…'
        : state.timedOut
            ? 'Taking longer than usual. Tap retry to check again.'
            : serverBooted
                ? 'Starting ${state.displayName} services…'
                : 'Waking cloud server…';

    return Material(
      color: pallet.background.withValues(alpha: 0.97),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isReady ? LucideIcons.circleCheck : LucideIcons.cloud,
                        size: 16,
                        color: pallet.primary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          title,
                          style: textTheme.titleMedium?.copyWith(
                            color: pallet.foreground,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    child: Text(
                      description,
                      key: ValueKey(description),
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 176,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.10, end: progress),
                        duration: reducedMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 4,
                          backgroundColor: pallet.surfaceSubtle,
                          color: pallet.primary,
                        ),
                      ),
                    ),
                  ),
                  if (state.timedOut) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: widget.onRetry,
                      icon: const Icon(LucideIcons.refreshCw, size: 15),
                      label: const Text('Retry now'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
