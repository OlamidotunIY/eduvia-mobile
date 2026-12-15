import 'dart:math' as math;

import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';

/// Renders smart geometric diagram annotations (90° right-angle corner square,
/// acute angle arcs in degrees, rotated edge values, and trig role labels)
/// matching `eduvia-web`'s `smart-diagram-renderer.ts`.
abstract final class BoardSmartDiagramPainter {
  static ({double x, double y, double len}) _unitVec(Offset from, Offset to) {
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1e-4) return (x: 1, y: 0, len: 0);
    return (x: dx / len, y: dy / len, len: len);
  }

  static void _drawLabel(
    Canvas canvas,
    String text,
    double x,
    double y,
    Color color, {
    double fontSize = 13,
    double alpha = 1.0,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: alpha),
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          fontFamily: 'serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  static void _drawRotatedEdgeLabel(
    Canvas canvas,
    String text,
    Offset p,
    Offset q,
    Offset centroid,
    double offsetOutward,
    Color color, {
    double fontSize = 13,
    double alpha = 1.0,
    bool italic = false,
    double t = 0.5,
  }) {
    final u = _unitVec(p, q);
    if (u.len < 28) return;

    final mx = p.dx + (q.dx - p.dx) * t;
    final my = p.dy + (q.dy - p.dy) * t;

    var nx = -u.y;
    var ny = u.x;
    if (nx * (mx - centroid.dx) + ny * (my - centroid.dy) < 0) {
      nx = -nx;
      ny = -ny;
    }

    var angle = math.atan2(q.dy - p.dy, q.dx - p.dx);
    if (angle > math.pi / 2) angle -= math.pi;
    if (angle < -math.pi / 2) angle += math.pi;

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: alpha),
          fontSize: fontSize,
          fontWeight: italic ? FontWeight.w500 : FontWeight.w600,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          fontFamily: 'serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    canvas.save();
    canvas.translate(mx + nx * offsetOutward, my + ny * offsetOutward);
    canvas.rotate(angle);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  static String _formatAngleDisplay(String symbol, Map<String, String> vars) {
    final raw = vars[symbol]?.trim();
    if (raw == null || raw.isEmpty) return symbol;
    final cleaned = raw.replaceAll(
      RegExp(r'\s*(degrees?|deg|°)\s*$', caseSensitive: false),
      '',
    ).trim();
    return cleaned.isNotEmpty ? '$cleaned°' : symbol;
  }

  static String _formatLengthDisplay(
    String symbol,
    Map<String, String> vars,
    String defaultUnit,
  ) {
    final raw = vars[symbol]?.trim();
    if (raw == null || raw.isEmpty) return symbol;
    if (RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(raw)) {
      return defaultUnit.isNotEmpty ? '$raw $defaultUnit' : raw;
    }
    return raw;
  }

  static void renderRightTriangleAnnotations(
    Canvas canvas,
    List<Offset> vertices,
    BoardDiagramMeta meta,
    Color color,
    double strokeWidth,
    double scale,
  ) {
    if (vertices.length < 3) return;
    final rIdx = meta.rightAngleVertexIndex.clamp(0, 2);
    final r = vertices[rIdx];
    final a = vertices[(rIdx + 1) % 3];
    final b = vertices[(rIdx + 2) % 3];

    final uA = _unitVec(r, a);
    final uB = _unitVec(r, b);
    final minLeg = math.min(uA.len, uB.len);
    if (minLeg < 20 * scale) return;

    final annoPaint = Paint()
      ..color = color
      ..strokeWidth = math.max(1.1, strokeWidth * 0.72)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 1. 90-degree right-angle corner square at R
    final sq = math.max(8.0 * scale, math.min(18.0 * scale, minLeg * 0.17));
    final p1 = Offset(r.dx + uA.x * sq, r.dy + uA.y * sq);
    final p2 = Offset(r.dx + (uA.x + uB.x) * sq, r.dy + (uA.y + uB.y) * sq);
    final p3 = Offset(r.dx + uB.x * sq, r.dy + uB.y * sq);
    final sqPath = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy);
    canvas.drawPath(sqPath, annoPaint);

    // 2. Acute angle arcs + values at A and B
    final symA = meta.angleSymbols.isNotEmpty ? meta.angleSymbols[0] : 'θ';
    final symB = meta.angleSymbols.length > 1 ? meta.angleSymbols[1] : 'φ';
    if (meta.showLabels) {
      void drawAngleArc(Offset vertex, Offset other1, Offset other2, String sym) {
        final v1 = _unitVec(vertex, other1);
        final v2 = _unitVec(vertex, other2);
        final arcR = math.max(
          12.0 * scale,
          math.min(24.0 * scale, math.min(v1.len, v2.len) * 0.24),
        );
        final a1 = math.atan2(v1.y, v1.x);
        final a2 = math.atan2(v2.y, v2.x);
        var delta = a2 - a1;
        while (delta > math.pi) {
          delta -= math.pi * 2;
        }
        while (delta < -math.pi) {
          delta += math.pi * 2;
        }
        canvas.drawArc(
          Rect.fromCircle(center: vertex, radius: arcR),
          a1,
          delta,
          false,
          annoPaint,
        );
        final midAngle = a1 + delta / 2;
        final labelDist = arcR + 14.0 * scale;
        _drawLabel(
          canvas,
          _formatAngleDisplay(sym, meta.variables),
          vertex.dx + math.cos(midAngle) * labelDist,
          vertex.dy + math.sin(midAngle) * labelDist,
          color,
          fontSize: math.max(11.0, 13.0 * scale),
        );
      }

      drawAngleArc(a, r, b, symA);
      drawAngleArc(b, r, a, symB);
    }

    // 3. Side values & trig role labels
    final centroid = Offset(
      (r.dx + a.dx + b.dx) / 3,
      (r.dy + a.dy + b.dy) / 3,
    );
    final edges = [
      (p: r, q: a, sym: 'a', role: 'Adjacent', roleT: 0.22),
      (p: r, q: b, sym: 'b', role: 'Opposite', roleT: 0.78),
      (p: b, q: a, sym: 'c', role: 'Hypotenuse', roleT: 0.78),
    ];

    for (final edge in edges) {
      final edgeLen = _unitVec(edge.p, edge.q).len;
      if (meta.showLabels) {
        _drawRotatedEdgeLabel(
          canvas,
          _formatLengthDisplay(edge.sym, meta.variables, meta.defaultUnit),
          edge.p,
          edge.q,
          centroid,
          13.0 * scale,
          color,
          fontSize: math.max(11.0, 13.0 * scale),
          t: 0.5,
        );
      }
      if (meta.showTrigRoles && edgeLen >= 56.0 * scale) {
        _drawRotatedEdgeLabel(
          canvas,
          edge.role,
          edge.p,
          edge.q,
          centroid,
          12.0 * scale,
          color,
          fontSize: math.max(8.5, 9.5 * scale),
          alpha: 0.74,
          italic: true,
          t: edge.roleT,
        );
      }
    }
  }
}
