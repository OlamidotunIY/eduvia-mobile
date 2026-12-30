import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/board_canvas_tokens.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_canvas_controller.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas/board_smart_diagram_painter.dart';
import 'package:flutter/material.dart';

/// Ephemeral fading laser trail segment.
class BoardLaserPoint {
  const BoardLaserPoint(this.refOffset, this.timestamp);

  final Offset refOffset;
  final DateTime timestamp;
}

/// CustomPainter rendering notebook rulings, committed & active strokes,
/// selection bounding boxes, laser trail, and eraser duster cursor.
class BoardCanvasPainter extends CustomPainter {
  BoardCanvasPainter({
    required this.controller,
    required this.activeStroke,
    required this.eraserCursorRef,
    required this.laserTrail,
    required this.scale,
    required this.isDarkSurface,
  });

  final BoardCanvasController controller;
  final BoardCanvasStroke? activeStroke;
  final Offset? eraserCursorRef;
  final List<BoardLaserPoint> laserTrail;
  final double scale;
  final bool isDarkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.surfaceStyle.isNotebook) {
      _paintNotebookRulings(canvas, size);
    } else if (controller.surfaceStyle == BoardSurfaceStyle.grid) {
      _paintGridLines(canvas, size);
    }

    for (final stroke in controller.strokes) {
      _paintStroke(
        canvas,
        stroke,
        isSelected: stroke.id == controller.selectedStrokeId,
      );
    }
    if (activeStroke != null) {
      _paintStroke(canvas, activeStroke!, isSelected: false);
    }

    _paintLaser(canvas);
    _paintDusterCursor(canvas);
  }

  void _paintGridLines(Canvas canvas, Size size) {
    final step = 36.0 * scale;
    if (step < 8) return;
    final gridPaint = Paint()
      ..color = isDarkSurface
          ? Colors.white.withValues(alpha: 0.08)
          : const Color(0xFF94A3B8).withValues(alpha: 0.25)
      ..strokeWidth = 1.0;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  void _paintNotebookRulings(Canvas canvas, Size size) {
    final rulePaint = Paint()
      ..color = isDarkSurface
          ? BoardCanvasTokens.notebookRuleDark
          : BoardCanvasTokens.notebookRuleLight
      ..strokeWidth = math.max(1.0, 1.1 * scale);
    final marginPaint = Paint()
      ..color = isDarkSurface
          ? BoardCanvasTokens.notebookMarginDark
          : BoardCanvasTokens.notebookMarginLight
      ..strokeWidth = math.max(1.2, 1.5 * scale);
    final gapPaint = Paint()
      ..color = isDarkSurface
          ? BoardCanvasTokens.charcoalSurface.withValues(alpha: 0.9)
          : BoardCanvasTokens.coolSlateSurface
      ..style = PaintingStyle.fill;

    final pageH = BoardCanvasTokens.notebookPageHRef * scale;
    final pageGap = BoardCanvasTokens.notebookPageGapRef * scale;
    final step = 44.0 * scale;
    final marginX = 96.0 * scale;

    for (var page = 0; page < controller.notebookPages; page++) {
      final pageTop = page * (pageH + pageGap);
      final pageBottom = pageTop + pageH;

      // Vertical margin rule on each sheet.
      canvas.drawLine(
        Offset(marginX, pageTop + 28 * scale),
        Offset(marginX, pageBottom - 20 * scale),
        marginPaint,
      );

      for (var y = pageTop + 88 * scale; y < pageBottom - 24 * scale; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
      }

      // Page divider band between pages.
      if (page < controller.notebookPages - 1) {
        canvas.drawRect(
          Rect.fromLTWH(0, pageBottom, size.width, pageGap),
          gapPaint,
        );
      }
    }
  }

  void _paintStroke(
    Canvas canvas,
    BoardCanvasStroke stroke, {
    required bool isSelected,
  }) {
    if (stroke.points.isEmpty) return;

    final color = controller.resolveInkColor(
      colorIndex: stroke.colorIndex,
      customHex: stroke.colorHex,
    );
    final scaledWidth = math.max(1.0, stroke.strokeWidth * scale);

    if (stroke.kind == BoardStrokeKind.text &&
        stroke.text != null &&
        stroke.text!.isNotEmpty) {
      final fontSize = math.max(14.0, (16.0 + stroke.strokeWidth * 1.4) * scale);
      final tp = TextPainter(
        text: TextSpan(
          text: stroke.text,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(
        stroke.points.first.x * scale,
        stroke.points.first.y * scale - fontSize * 0.8,
      );
      tp.paint(canvas, pos);
      if (isSelected) {
        _paintSelectionBox(
          canvas,
          Rect.fromLTWH(pos.dx - 6, pos.dy - 4, tp.width + 12, tp.height + 8),
        );
      }
      return;
    }

    final pts = stroke.points
        .map((p) => Offset(p.x * scale, p.y * scale))
        .toList(growable: false);

    final paint = Paint()
      ..color = stroke.isHighlighter
          ? color.withValues(alpha: 0.36)
          : stroke.penStyle == BoardPenStyle.pencil
          ? color.withValues(alpha: 0.84)
          : color
      ..strokeWidth = scaledWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = stroke.fill ? PaintingStyle.fill : PaintingStyle.stroke;

    if (stroke.kind == BoardStrokeKind.line && pts.length >= 2) {
      canvas.drawLine(pts.first, pts.last, paint);
    } else if (stroke.kind == BoardStrokeKind.dashedLine && pts.length >= 2) {
      _drawDashedLine(canvas, pts.first, pts.last, paint);
    } else if ((stroke.kind == BoardStrokeKind.arrow ||
            stroke.kind == BoardStrokeKind.doubleArrow) &&
        pts.length >= 2) {
      final start = pts.first;
      final end = pts.last;
      canvas.drawLine(start, end, paint);
      _drawArrowHead(canvas, start, end, scaledWidth, paint);
      if (stroke.kind == BoardStrokeKind.doubleArrow) {
        _drawArrowHead(canvas, end, start, scaledWidth, paint);
      }
    } else if (stroke.kind == BoardStrokeKind.rect && pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      if (stroke.fill) {
        canvas.drawRect(
          rect,
          Paint()
            ..color = color.withValues(alpha: 0.16)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawRect(rect, paint..style = PaintingStyle.stroke);
    } else if (stroke.kind == BoardStrokeKind.roundedRect && pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      final r = math.min(18.0, math.min(rect.width, rect.height) * 0.22);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(r));
      if (stroke.fill) {
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = color.withValues(alpha: 0.16)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawRRect(rrect, paint..style = PaintingStyle.stroke);
    } else if (stroke.kind == BoardStrokeKind.ellipse && pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      if (stroke.fill) {
        canvas.drawOval(
          rect,
          Paint()
            ..color = color.withValues(alpha: 0.16)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawOval(rect, paint..style = PaintingStyle.stroke);
    } else if ((stroke.kind == BoardStrokeKind.triangle ||
            stroke.kind == BoardStrokeKind.rightTriangle) &&
        pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      final verts = stroke.kind == BoardStrokeKind.rightTriangle
          ? [
              Offset(rect.left, rect.top),
              Offset(rect.left, rect.bottom),
              Offset(rect.right, rect.bottom),
            ]
          : [
              Offset(rect.center.dx, rect.top),
              Offset(rect.right, rect.bottom),
              Offset(rect.left, rect.bottom),
            ];
      final path = Path()
        ..moveTo(verts[0].dx, verts[0].dy)
        ..lineTo(verts[1].dx, verts[1].dy)
        ..lineTo(verts[2].dx, verts[2].dy)
        ..close();
      if (stroke.fill) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: 0.16)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
      if (stroke.kind == BoardStrokeKind.rightTriangle) {
        BoardSmartDiagramPainter.renderRightTriangleAnnotations(
          canvas,
          verts,
          stroke.diagramMeta ??
              BoardDiagramMeta(
                diagramType: 'rightTriangle',
                contextId: stroke.id,
              ),
          color,
          scaledWidth,
          scale,
        );
      }
    } else if ((stroke.kind == BoardStrokeKind.diamond ||
            stroke.kind == BoardStrokeKind.pentagon ||
            stroke.kind == BoardStrokeKind.hexagon ||
            stroke.kind == BoardStrokeKind.star) &&
        pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      final sides = switch (stroke.kind) {
        BoardStrokeKind.diamond => 4,
        BoardStrokeKind.pentagon => 5,
        BoardStrokeKind.hexagon => 6,
        _ => 10,
      };
      final path = Path();
      final rx = rect.width / 2;
      final ry = rect.height / 2;
      final cx = rect.center.dx;
      final cy = rect.center.dy;
      for (var i = 0; i < sides; i++) {
        final a = -math.pi / 2 + (i * math.pi * 2) / sides;
        final factor =
            stroke.kind == BoardStrokeKind.star && i.isOdd ? 0.44 : 1.0;
        final x = cx + math.cos(a) * rx * factor;
        final y = cy + math.sin(a) * ry * factor;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      if (stroke.fill) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: 0.16)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
    } else if (stroke.kind == BoardStrokeKind.axes && pts.length >= 2) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      final midY = rect.center.dy;
      final midX = rect.center.dx;
      final axPaint = paint..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(rect.left, midY), Offset(rect.right, midY), axPaint);
      canvas.drawLine(Offset(midX, rect.bottom), Offset(midX, rect.top), axPaint);
      final head = math.max(8.0 * scale, scaledWidth * 3.2);
      canvas.drawLine(
        Offset(rect.right, midY),
        Offset(rect.right - head, midY - head * 0.55),
        axPaint,
      );
      canvas.drawLine(
        Offset(rect.right, midY),
        Offset(rect.right - head, midY + head * 0.55),
        axPaint,
      );
      canvas.drawLine(
        Offset(midX, rect.top),
        Offset(midX - head * 0.55, rect.top + head),
        axPaint,
      );
      canvas.drawLine(
        Offset(midX, rect.top),
        Offset(midX + head * 0.55, rect.top + head),
        axPaint,
      );
    } else if (stroke.kind == BoardStrokeKind.symbol &&
        (stroke.symbol ?? stroke.text ?? '').isNotEmpty) {
      final sym = stroke.symbol ?? stroke.text ?? '';
      final fontSize = math.max(18.0, scaledWidth * 5.0);
      final tp = TextPainter(
        text: TextSpan(
          text: sym,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            fontFamily: 'serif',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pts.first);
    } else if (stroke.penStyle == BoardPenStyle.fountain && pts.length >= 2) {
      // Variable velocity calligraphy width matching web fountain pen.
      for (var i = 1; i < pts.length; i++) {
        final a = pts[i - 1];
        final b = pts[i];
        final dist = (b - a).distance;
        final t = (1.0 - (dist / (32 * scale)).clamp(0.0, 0.72));
        final w = math.max(1.2, scaledWidth * (0.45 + 0.85 * t));
        canvas.drawLine(a, b, paint..strokeWidth = w);
      }
    } else {
      if (pts.length == 1) {
        canvas.drawCircle(
          pts.first,
          scaledWidth * 0.5,
          paint..style = PaintingStyle.fill,
        );
      } else {
        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (var i = 1; i < pts.length - 1; i++) {
          final mid = Offset(
            (pts[i].dx + pts[i + 1].dx) / 2,
            (pts[i].dy + pts[i + 1].dy) / 2,
          );
          path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
        }
        path.lineTo(pts.last.dx, pts.last.dy);
        canvas.drawPath(path, paint);
      }
    }

    if (isSelected && pts.isNotEmpty) {
      var minX = pts.first.dx;
      var maxX = pts.first.dx;
      var minY = pts.first.dy;
      var maxY = pts.first.dy;
      for (final p in pts) {
        minX = math.min(minX, p.dx);
        maxX = math.max(maxX, p.dx);
        minY = math.min(minY, p.dy);
        maxY = math.max(maxY, p.dy);
      }
      _paintSelectionBox(
        canvas,
        Rect.fromLTRB(minX - 10, minY - 10, maxX + 10, maxY + 10),
      );
    }
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset from,
    Offset to,
    double scaledWidth,
    Paint paint,
  ) {
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    final headLen = math.max(12.0, scaledWidth * 3.6);
    const spread = 0.45;
    canvas.drawLine(
      to,
      Offset(
        to.dx - headLen * math.cos(angle - spread),
        to.dy - headLen * math.sin(angle - spread),
      ),
      paint,
    );
    canvas.drawLine(
      to,
      Offset(
        to.dx - headLen * math.cos(angle + spread),
        to.dy - headLen * math.sin(angle + spread),
      ),
      paint,
    );
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
  ) {
    final total = (end - start).distance;
    if (total <= 0) return;
    final dir = (end - start) / total;
    final dash = 8.0 * scale;
    final gap = 6.0 * scale;
    var d = 0.0;
    while (d < total) {
      final next = math.min(d + dash, total);
      canvas.drawLine(start + dir * d, start + dir * next, paint);
      d = next + gap;
    }
  }

  void _paintSelectionBox(Canvas canvas, Rect rect) {
    final boxPaint = Paint()
      ..color = BoardCanvasTokens.selectionAccent
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      boxPaint,
    );
  }

  void _paintLaser(Canvas canvas) {
    if (laserTrail.length < 2) return;
    final now = DateTime.now();
    for (var i = 1; i < laserTrail.length; i++) {
      final a = laserTrail[i - 1];
      final b = laserTrail[i];
      final ageMs = now.difference(b.timestamp).inMilliseconds;
      final opacity = (1.0 - ageMs / 1400.0).clamp(0.0, 1.0);
      if (opacity <= 0) continue;

      final pA = Offset(a.refOffset.dx * scale, a.refOffset.dy * scale);
      final pB = Offset(b.refOffset.dx * scale, b.refOffset.dy * scale);
      canvas.drawLine(
        pA,
        pB,
        Paint()
          ..color = BoardCanvasTokens.laserGlow.withValues(alpha: opacity * 0.45)
          ..strokeWidth = 11 * scale
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        pA,
        pB,
        Paint()
          ..color = BoardCanvasTokens.laserCore.withValues(alpha: opacity)
          ..strokeWidth = 3.5 * scale
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintDusterCursor(Canvas canvas) {
    final cursor = eraserCursorRef;
    if (cursor == null) return;
    final radius =
        BoardCanvasTokens.eraserLevelToRadiusRef(controller.eraserSize) * scale;
    final center = Offset(cursor.dx * scale, cursor.dy * scale);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = BoardCanvasTokens.dusterFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = BoardCanvasTokens.dusterBorder
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant BoardCanvasPainter oldDelegate) => true;
}
