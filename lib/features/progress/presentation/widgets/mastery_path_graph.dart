/// Purpose:
///   Duolingo-style winding unit/strand mastery path graph for Mobile,
///   mirroring Web's `StudentMasteryTree`.
///
/// Responsibilities:
///   - Group curriculum mastery items by unit/subject with completion percentage badges.
///   - Render alternating curved S-curve connector lines and circular status discs.
///   - Call `onNodeTap` when the user inspects a topic node.
///
/// Non-responsibilities:
///   - Does not fetch progress data or perform teacher override mutations.
///
/// Collaborators:
///   - Mirrors `eduvia-web/src/features/student-progress/presentation/components/student-mastery-tree.tsx`.
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum MasteryNodeStatus { mastered, inProgress, notStarted }

class MasteryPathItem {
  const MasteryPathItem({
    required this.nodeId,
    required this.title,
    required this.unitTitle,
    required this.status,
    this.code,
    this.scorePercent,
  });

  final String nodeId;
  final String title;
  final String unitTitle;
  final MasteryNodeStatus status;
  final String? code;
  final int? scorePercent;
}

class MasteryPathGraph extends StatelessWidget {
  const MasteryPathGraph({
    super.key,
    required this.items,
    this.onNodeTap,
  });

  final List<MasteryPathItem> items;
  final ValueChanged<MasteryPathItem>? onNodeTap;

  static const _offsets = <double>[0, -48, -72, -38, 0, 48, 72, 38];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 180),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: pallet.card,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: pallet.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.bookOpen,
              size: 26,
              color: pallet.mutedForeground.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 10),
            Text(
              'No curriculum topics found',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Topics will appear along the mastery path once linked to a classroom curriculum.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
            ),
          ],
        ),
      );
    }

    final grouped = <String, List<MasteryPathItem>>{};
    for (final item in items) {
      final key = item.unitTitle.trim().isEmpty ? 'General Strand' : item.unitTitle;
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return Column(
      children: grouped.entries.map((entry) {
        final unitItems = entry.value;
        final masteredCount = unitItems
            .where((n) => n.status == MasteryNodeStatus.mastered)
            .length;
        final pct = ((masteredCount / unitItems.length) * 100).round();

        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: pallet.card,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: pallet.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.sparkles, size: 15, color: pallet.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$masteredCount of ${unitItems.length} mastered',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: pallet.secondary,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        '$pct%',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: pallet.secondaryForeground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(unitItems.length, (idx) {
                final node = unitItems[idx];
                final dx = _offsets[idx % _offsets.length];
                final nextDx = idx < unitItems.length - 1
                    ? _offsets[(idx + 1) % _offsets.length]
                    : null;
                final isMastered = node.status == MasteryNodeStatus.mastered;
                final isInProgress = node.status == MasteryNodeStatus.inProgress;
                final discBg = isMastered
                    ? const Color(0xFF10B981)
                    : isInProgress
                        ? pallet.primary
                        : pallet.muted;
                final discFg = (isMastered || isInProgress)
                    ? Colors.white
                    : pallet.mutedForeground;

                return Column(
                  children: [
                    Transform.translate(
                      offset: Offset(dx, 0),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: onNodeTap == null ? null : () => onNodeTap!(node),
                            child: Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                color: discBg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isMastered
                                      ? const Color(0xFF6EE7B7)
                                      : isInProgress
                                          ? pallet.primary.withValues(alpha: 0.35)
                                          : pallet.border,
                                  width: 4,
                                ),
                              ),
                              child: Icon(
                                isMastered
                                    ? LucideIcons.check
                                    : isInProgress
                                        ? LucideIcons.clock
                                        : LucideIcons.circleDashed,
                                color: discFg,
                                size: 26,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 168),
                            child: Text(
                              node.title,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (node.code != null || node.scorePercent != null)
                            Text(
                              [
                                if (node.code != null) node.code!,
                                if (node.scorePercent != null) '${node.scorePercent}%',
                              ].join(' · '),
                              style: textTheme.labelSmall?.copyWith(
                                color: node.scorePercent != null
                                    ? pallet.primary
                                    : pallet.mutedForeground,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (nextDx != null)
                      SizedBox(
                        width: 240,
                        height: 46,
                        child: CustomPaint(
                          painter: _PathConnectorPainter(
                            fromX: 120 + dx,
                            toX: 120 + nextDx,
                            color: isMastered
                                ? const Color(0xFF10B981).withValues(alpha: 0.45)
                                : isInProgress
                                    ? pallet.primary.withValues(alpha: 0.4)
                                    : pallet.border,
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _PathConnectorPainter extends CustomPainter {
  const _PathConnectorPainter({
    required this.fromX,
    required this.toX,
    required this.color,
  });

  final double fromX;
  final double toX;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(fromX, 0)
      ..cubicTo(
        fromX,
        size.height * 0.55,
        toX,
        size.height * 0.45,
        toX,
        size.height,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PathConnectorPainter oldDelegate) {
    return oldDelegate.fromX != fromX ||
        oldDelegate.toX != toX ||
        oldDelegate.color != color;
  }
}
