import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

class Loader extends StatelessWidget {
  const Loader({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return RepaintBoundary(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: pallet.surfaceSubtle,
                  color: pallet.primary,
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Smooth sweeping shimmer placeholder container wrapped in [RepaintBoundary]
/// and automatically neutralized when [MediaQuery.disableAnimationsOf] is set.
class EduviaShimmer extends StatefulWidget {
  const EduviaShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<EduviaShimmer> createState() => _EduviaShimmerState();
}

class _EduviaShimmerState extends State<EduviaShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    final pallet = context.pallet;
    final baseColor = pallet.surfaceSubtle;
    final highlightColor = pallet.isDark
        ? pallet.muted.withValues(alpha: 0.9)
        : pallet.card.withValues(alpha: 0.92);

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final slide = (_controller.value * 2.4) - 1.2;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(-1.0 + slide, -0.2),
                end: Alignment(0.2 + slide, 0.2),
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.15, 0.5, 0.85],
              ).createShader(bounds);
            },
            child: child,
          );
        },
      ),
    );
  }
}

/// Borderless rounded placeholder shape inside [EduviaShimmer].
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.height = 14,
    this.width,
    this.radius = 8,
    this.circle = false,
  });

  final double height;
  final double? width;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: pallet.surfaceSubtle,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

Widget _skeletonSurface(
  AppPallet pallet, {
  required Widget child,
  double radius = 16,
  EdgeInsetsGeometry padding = const EdgeInsets.all(16),
}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: pallet.card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: pallet.border.withValues(alpha: 0.65)),
    ),
    child: child,
  );
}

/// General shimmering list placeholder matching the borderless surface language.
class EduviaSkeletonList extends StatelessWidget {
  const EduviaSkeletonList({
    super.key,
    this.itemCount = 3,
    this.showStatsRow = true,
  });

  final int itemCount;
  final bool showStatsRow;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return EduviaShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showStatsRow) ...[
            Row(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _skeletonSurface(
                      pallet,
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: const Row(
                        children: [
                          ShimmerBox(height: 36, width: 36, radius: 12),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShimmerBox(height: 16, width: 42, radius: 6),
                                SizedBox(height: 6),
                                ShimmerBox(height: 10, width: 72, radius: 6),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
          ],
          for (var i = 0; i < itemCount; i++) ...[
            _skeletonSurface(
              pallet,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ShimmerBox(height: 44, circle: true),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(height: 15, width: 170),
                            SizedBox(height: 8),
                            ShimmerBox(height: 11, width: 115),
                          ],
                        ),
                      ),
                      ShimmerBox(height: 22, width: 58, radius: 999),
                    ],
                  ),
                  SizedBox(height: 16),
                  ShimmerBox(height: 11, width: 220),
                ],
              ),
            ),
            if (i < itemCount - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Home dashboard shimmering layout matching Spotlight + Stat row + Timeline.
class HomeSkeletonView extends StatelessWidget {
  const HomeSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return EduviaShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _skeletonSurface(
            pallet,
            radius: 24,
            padding: const EdgeInsets.all(20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShimmerBox(height: 24, width: 92, radius: 999),
                    Spacer(),
                    ShimmerBox(height: 14, width: 64),
                  ],
                ),
                SizedBox(height: 16),
                ShimmerBox(height: 22, width: 220),
                SizedBox(height: 8),
                ShimmerBox(height: 13, width: 170),
                SizedBox(height: 20),
                ShimmerBox(height: 44, radius: 14),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: ShimmerBox(height: 70, radius: 18)),
              SizedBox(width: 10),
              Expanded(child: ShimmerBox(height: 70, radius: 18)),
              SizedBox(width: 10),
              Expanded(child: ShimmerBox(height: 70, radius: 18)),
            ],
          ),
          const SizedBox(height: 24),
          const ShimmerBox(height: 14, width: 140),
          const SizedBox(height: 12),
          for (var i = 0; i < 3; i++) ...[
            _skeletonSurface(
              pallet,
              radius: 18,
              padding: const EdgeInsets.all(14),
              child: const Row(
                children: [
                  ShimmerBox(height: 46, width: 46, radius: 14),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(height: 14, width: 150),
                        SizedBox(height: 7),
                        ShimmerBox(height: 11, width: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i < 2) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Classrooms catalog shimmering skeleton.
class ClassroomsSkeletonView extends StatelessWidget {
  const ClassroomsSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return EduviaShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(height: 48, radius: 16),
          const SizedBox(height: 12),
          const Row(
            children: [
              ShimmerBox(height: 34, width: 80, radius: 999),
              SizedBox(width: 8),
              ShimmerBox(height: 34, width: 92, radius: 999),
              SizedBox(width: 8),
              ShimmerBox(height: 34, width: 96, radius: 999),
            ],
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < 3; i++) ...[
            _skeletonSurface(
              pallet,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ShimmerBox(height: 46, circle: true),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(height: 16, width: 160),
                            SizedBox(height: 7),
                            ShimmerBox(height: 11, width: 105),
                          ],
                        ),
                      ),
                      ShimmerBox(height: 24, width: 64, radius: 999),
                    ],
                  ),
                  SizedBox(height: 16),
                  ShimmerBox(height: 6, radius: 999),
                ],
              ),
            ),
            if (i < 2) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Classroom detail skeleton matching banner card + metrics + lesson list.
class ClassroomDetailSkeletonView extends StatelessWidget {
  const ClassroomDetailSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return EduviaShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _skeletonSurface(
            pallet,
            radius: 22,
            padding: const EdgeInsets.all(20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 22, width: 200),
                SizedBox(height: 8),
                ShimmerBox(height: 12, width: 140),
                SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: ShimmerBox(height: 54, radius: 14)),
                    SizedBox(width: 10),
                    Expanded(child: ShimmerBox(height: 54, radius: 14)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Expanded(child: ShimmerBox(height: 38, radius: 12)),
              SizedBox(width: 8),
              Expanded(child: ShimmerBox(height: 38, radius: 12)),
              SizedBox(width: 8),
              Expanded(child: ShimmerBox(height: 38, radius: 12)),
            ],
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < 3; i++) ...[
            _skeletonSurface(
              pallet,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(height: 15, width: 180),
                  SizedBox(height: 8),
                  ShimmerBox(height: 12, width: 120),
                ],
              ),
            ),
            if (i < 2) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Lesson detail shimmering skeleton matching hero schedule card + actions + details.
class LessonDetailSkeletonView extends StatelessWidget {
  const LessonDetailSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return EduviaShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _skeletonSurface(
            pallet,
            radius: 24,
            padding: const EdgeInsets.all(20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShimmerBox(height: 24, width: 88, radius: 999),
                    Spacer(),
                    ShimmerBox(height: 24, width: 70, radius: 999),
                  ],
                ),
                SizedBox(height: 16),
                ShimmerBox(height: 24, width: 220),
                SizedBox(height: 8),
                ShimmerBox(height: 13, width: 140),
                SizedBox(height: 20),
                ShimmerBox(height: 46, radius: 14),
                SizedBox(height: 10),
                ShimmerBox(height: 40, radius: 14),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _skeletonSurface(
            pallet,
            radius: 20,
            padding: const EdgeInsets.all(18),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 14, width: 120),
                SizedBox(height: 12),
                ShimmerBox(height: 12, width: double.infinity),
                SizedBox(height: 8),
                ShimmerBox(height: 12, width: 240),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _skeletonSurface(
            pallet,
            radius: 20,
            padding: const EdgeInsets.all(18),
            child: const Column(
              children: [
                Row(
                  children: [
                    ShimmerBox(height: 12, width: 90),
                    Spacer(),
                    ShimmerBox(height: 12, width: 110),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    ShimmerBox(height: 12, width: 80),
                    Spacer(),
                    ShimmerBox(height: 12, width: 130),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive board shimmering skeleton replacing the blocking spinner screen.
class BoardSkeletonView extends StatelessWidget {
  const BoardSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return ColoredBox(
      color: pallet.background,
      child: SafeArea(
        child: EduviaShimmer(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                const Row(
                  children: [
                    ShimmerBox(height: 44, width: 170, radius: 999),
                    Spacer(),
                    ShimmerBox(height: 44, width: 140, radius: 999),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: _skeletonSurface(
                    pallet,
                    radius: 24,
                    padding: const EdgeInsets.all(24),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(height: 18, width: 180),
                        SizedBox(height: 12),
                        ShimmerBox(height: 12, width: 260),
                        SizedBox(height: 28),
                        Expanded(child: ShimmerBox(height: 200, radius: 16)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    ShimmerBox(height: 38, width: 112, radius: 999),
                    Spacer(),
                    ShimmerBox(height: 48, width: 210, radius: 999),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
