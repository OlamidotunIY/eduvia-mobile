import 'dart:async';
import 'dart:math' as math;

import 'package:eduvia_mobile/core/common/widgets/app_logo.dart';
import 'package:eduvia_mobile/core/network/server_wake_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Full-screen overlay shown when the cloud backend is spinning up from idle.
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
                : const Duration(milliseconds: 260),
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

class _ServerWakingViewState extends State<_ServerWakingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _ticker;
  int _elapsedSec = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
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
    _pulseController.dispose();
    super.dispose();
  }

  String _formatElapsed(int seconds) {
    final mins = seconds ~/ 60;
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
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
        : math.min(0.92, 0.08 + (1 - math.exp(-_elapsedSec / 55)) * 0.84);

    final steps = [
      _WakeStep(
        label: 'Waking cloud server',
        status: serverBooted ? _WakeStepStatus.done : _WakeStepStatus.active,
      ),
      _WakeStep(
        label: 'Starting ${state.displayName} services',
        status: isReady
            ? _WakeStepStatus.done
            : serverBooted
            ? _WakeStepStatus.active
            : _WakeStepStatus.pending,
      ),
      _WakeStep(
        label: 'Connecting your workspace',
        status: isReady ? _WakeStepStatus.done : _WakeStepStatus.pending,
      ),
    ];

    return Material(
      color: pallet.background.withValues(alpha: 0.97),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(),
                  const SizedBox(height: 28),
                  _PulseBadge(
                    controller: _pulseController,
                    reducedMotion: reducedMotion || state.timedOut || isReady,
                    icon: isReady
                        ? Icons.check_circle_outline_rounded
                        : Icons.cloud_outlined,
                    pallet: pallet,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isReady
                        ? '${state.displayName} is ready'
                        : state.timedOut
                        ? 'Taking a little longer…'
                        : 'Waking up ${state.displayName}…',
                    style: textTheme.titleLarge?.copyWith(
                      color: pallet.foreground,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isReady
                        ? 'Taking you right into your workspace.'
                        : state.timedOut
                        ? 'The server is still starting up. Tap below to check again.'
                        : 'Our server rests when idle to stay fast and efficient. Usually ready in about a minute — we’ll take you right in.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: pallet.mutedForeground,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.08, end: progress),
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 650),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 5,
                        backgroundColor: pallet.surfaceSubtle,
                        color: pallet.primary,
                      ),
                    ),
                  ),
                  if (!state.timedOut) ...[
                    const SizedBox(height: 10),
                    Text(
                      isReady
                          ? 'Connected'
                          : 'Checking status automatically · ${_formatElapsed(_elapsedSec)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 22),
                  Divider(height: 1, color: pallet.border),
                  const SizedBox(height: 18),
                  Column(
                    children: [
                      for (var i = 0; i < steps.length; i++) ...[
                        _StepRow(step: steps[i], pallet: pallet),
                        if (i < steps.length - 1) const SizedBox(height: 12),
                      ],
                    ],
                  ),
                  if (state.timedOut) ...[
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.onRetry,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Retry now'),
                      ),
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

class _PulseBadge extends StatelessWidget {
  const _PulseBadge({
    required this.controller,
    required this.reducedMotion,
    required this.icon,
    required this.pallet,
  });

  final AnimationController controller;
  final bool reducedMotion;
  final IconData icon;
  final AppPallet pallet;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!reducedMotion)
            AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final scale = 0.85 + (controller.value * 0.35);
                final opacity = (1.0 - controller.value) * 0.28;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pallet.primary.withValues(alpha: opacity),
                    ),
                  ),
                );
              },
            ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pallet.primary.withValues(alpha: 0.12),
              border: Border.all(
                color: pallet.primary.withValues(alpha: 0.22),
              ),
            ),
            child: Icon(icon, size: 26, color: pallet.primary),
          ),
        ],
      ),
    );
  }
}

enum _WakeStepStatus { done, active, pending }

class _WakeStep {
  const _WakeStep({required this.label, required this.status});

  final String label;
  final _WakeStepStatus status;
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.pallet});

  final _WakeStep step;
  final AppPallet pallet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: Center(
            child: switch (step.status) {
              _WakeStepStatus.done => Icon(
                Icons.check_circle_rounded,
                size: 17,
                color: pallet.primary,
              ),
              _WakeStepStatus.active => SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: pallet.primary,
                ),
              ),
              _WakeStepStatus.pending => Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: pallet.mutedForeground.withValues(alpha: 0.35),
                ),
              ),
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            step.label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: step.status == _WakeStepStatus.pending
                  ? pallet.mutedForeground
                  : pallet.foreground,
            ),
          ),
        ),
      ],
    );
  }
}
