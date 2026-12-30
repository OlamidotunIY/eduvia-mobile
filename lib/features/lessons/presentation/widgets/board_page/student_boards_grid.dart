/// Purpose:
///   Web-parity classroom-wide grid showing each enrolled student's isolated
///   Classwork or Assignment board to teachers/managers.
///
/// Responsibilities:
///   - Render a responsive grid of rectangular student board preview cards with
///     surface background, scaled stroke thumbnail, student initials/name, and item badge.
///   - Notify parent via `onSelectStudent` when a card is tapped to expand that board full screen.
///
/// Non-responsibilities:
///   - Does not fetch students or mutate board state directly.
///   - Does not render teacher controls or the bottom action dock.
///
/// Collaborators:
///   - `LessonBoardPage` mounts this widget in Classwork/Assignment mode when no student is expanded.
///   - Mirrors `eduvia-web/src/features/board/presentation/components/classwork/student-boards-grid.tsx`.
library;

import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class StudentBoardEntry {
  const StudentBoardEntry({
    required this.studentId,
    required this.displayName,
    this.email,
    this.imageUrl,
  });

  final String studentId;
  final String displayName;
  final String? email;
  final String? imageUrl;
}

class StudentBoardsGrid extends StatelessWidget {
  const StudentBoardsGrid({
    super.key,
    required this.mode,
    required this.students,
    required this.allStrokes,
    required this.isDarkSurface,
    required this.surfaceColor,
    required this.onSelectStudent,
    this.isLoading = false,
  });

  final BoardMode mode;
  final List<StudentBoardEntry> students;
  final List<BoardCanvasStroke> allStrokes;
  final bool isDarkSurface;
  final Color surfaceColor;
  final ValueChanged<String> onSelectStudent;
  final bool isLoading;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, math.min(2, parts.first.length)).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final modeLabel = mode == BoardMode.assignment ? 'Assignment' : 'Classwork';

    return Container(
      color: pallet.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final crossAxisCount = width >= 1120
              ? 4
              : width >= 800
                  ? 3
                  : width >= 540
                      ? 2
                      : 1;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 64, 20, 112),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Student $modeLabel Boards',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: pallet.foreground,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: pallet.secondary,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            '${students.length} student${students.length == 1 ? '' : 's'}',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: pallet.secondaryForeground,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap any student\'s board card to open their ${modeLabel.toLowerCase()} canvas full screen.',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (students.isEmpty)
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 220),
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
                              LucideIcons.penLine,
                              size: 26,
                              color: pallet.mutedForeground.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No active students enrolled yet',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: pallet.foreground,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Enrolled students will automatically appear here with their own isolated ${modeLabel.toLowerCase()} board.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.18,
                        ),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          final name = student.displayName;
                          final wsPrefix = '${mode.apiValue}:${student.studentId}';
                          final studentStrokes = allStrokes.where((stroke) {
                            final ws = stroke.workspaceKey ?? 'shared';
                            return ws == wsPrefix || ws.startsWith('$wsPrefix:');
                          }).toList(growable: false);
                          final hasActivity = studentStrokes.isNotEmpty;

                          return InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                            onTap: () => onSelectStudent(student.studentId),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: pallet.card,
                                borderRadius: BorderRadius.circular(AppRadius.xl),
                                border: Border.all(color: pallet.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(AppRadius.lg),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: surfaceColor,
                                          border: Border.all(
                                            color: pallet.border.withValues(alpha: 0.6),
                                          ),
                                          borderRadius: BorderRadius.circular(AppRadius.lg),
                                        ),
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: CustomPaint(
                                                painter: _MiniBoardPreviewPainter(
                                                  strokes: studentStrokes,
                                                  isDarkSurface: isDarkSurface,
                                                ),
                                              ),
                                            ),
                                            if (!hasActivity)
                                              Center(
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: pallet.background.withValues(alpha: 0.85),
                                                    borderRadius: BorderRadius.circular(AppRadius.full),
                                                  ),
                                                  child: Text(
                                                    'Blank board',
                                                    style: textTheme.labelSmall?.copyWith(
                                                      color: pallet.mutedForeground,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: pallet.primary.withValues(alpha: 0.12),
                                        child: Text(
                                          _initials(name),
                                          style: textTheme.labelSmall?.copyWith(
                                            color: pallet.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: pallet.foreground,
                                              ),
                                            ),
                                            if ((student.email ?? '').isNotEmpty)
                                              Text(
                                                student.email!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.labelSmall?.copyWith(
                                                  color: pallet.mutedForeground,
                                                  fontSize: 10,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: hasActivity
                                              ? pallet.primary.withValues(alpha: 0.12)
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(AppRadius.full),
                                          border: hasActivity
                                              ? null
                                              : Border.all(color: pallet.border),
                                        ),
                                        child: Text(
                                          hasActivity
                                              ? '${studentStrokes.length} item${studentStrokes.length == 1 ? '' : 's'}'
                                              : 'Empty',
                                          style: textTheme.labelSmall?.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: hasActivity
                                                ? pallet.primary
                                                : pallet.mutedForeground,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiniBoardPreviewPainter extends CustomPainter {
  const _MiniBoardPreviewPainter({
    required this.strokes,
    required this.isDarkSurface,
  });

  final List<BoardCanvasStroke> strokes;
  final bool isDarkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    if (strokes.isEmpty) return;

    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final s in strokes) {
      for (final p in s.points) {
        if (p.x < minX) minX = p.x;
        if (p.y < minY) minY = p.y;
        if (p.x > maxX) maxX = p.x;
        if (p.y > maxY) maxY = p.y;
      }
    }
    if (!minX.isFinite || !minY.isFinite) return;

    const pad = 24.0;
    final contentW = math.max(80.0, (maxX - minX) + pad * 2);
    final contentH = math.max(80.0, (maxY - minY) + pad * 2);
    final scale = math.min(size.width / contentW, size.height / contentH);
    final dx = (size.width - contentW * scale) / 2;
    final dy = (size.height - contentH * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);
    canvas.translate(-(minX - pad), -(minY - pad));

    for (final s in strokes) {
      if (s.points.length < 2) continue;
      final raw = s.colorHex != null && s.colorHex!.isNotEmpty
          ? BoardCanvasTokens.colorFromHex(s.colorHex!)
          : (isDarkSurface
              ? const Color(0xFFF8FAFC)
              : const Color(0xFF0F172A));
      final lum = raw.computeLuminance();
      final color = (isDarkSurface && lum < 0.14)
          ? const Color(0xFFF8FAFC)
          : (!isDarkSurface && lum > 0.86)
              ? const Color(0xFF0F172A)
              : raw;
      final paint = Paint()
        ..color = color
        ..strokeWidth = math.max(1.5, s.strokeWidth)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path()..moveTo(s.points.first.x, s.points.first.y);
      for (var i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].x, s.points[i].y);
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniBoardPreviewPainter oldDelegate) {
    return oldDelegate.strokes.length != strokes.length ||
        oldDelegate.isDarkSurface != isDarkSurface;
  }
}
