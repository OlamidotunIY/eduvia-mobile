import 'dart:math' as math;
import 'dart:ui';

enum SmartInkShape { none, line, circle, rectangle }

class SmartInkResult {
  const SmartInkResult({required this.points, required this.shape});

  final List<Offset> points;
  final SmartInkShape shape;
}

class SmartInkService {
  const SmartInkService._();

  static double _pointToLineDist(Offset p, Offset a, Offset b) {
    final len = (b - a).distance;
    if (len == 0) return (p - a).distance;
    return ((b.dy - a.dy) * p.dx -
                (b.dx - a.dx) * p.dy +
                b.dx * a.dy -
                b.dy * a.dx)
            .abs() /
        len;
  }

  static List<Offset> _smoothCatmullRom(List<Offset> pts) {
    if (pts.length < 3) return pts;
    final out = <Offset>[pts.first];
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[math.max(0, i - 1)];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[math.min(pts.length - 1, i + 2)];
      final midX =
          0.5 *
          (2 * p1.dx +
              (-p0.dx + p2.dx) * 0.5 +
              (2 * p0.dx - 5 * p1.dx + 4 * p2.dx - p3.dx) * 0.25 +
              (-p0.dx + 3 * p1.dx - 3 * p2.dx + p3.dx) * 0.125);
      final midY =
          0.5 *
          (2 * p1.dy +
              (-p0.dy + p2.dy) * 0.5 +
              (2 * p0.dy - 5 * p1.dy + 4 * p2.dy - p3.dy) * 0.25 +
              (-p0.dy + 3 * p1.dy - 3 * p2.dy + p3.dy) * 0.125);
      out.add(Offset(midX, midY));
      out.add(p2);
    }
    return out;
  }

  static SmartInkResult apply(List<Offset> points) {
    if (points.length < 4) {
      return SmartInkResult(points: points, shape: SmartInkShape.none);
    }

    final first = points.first;
    final last = points.last;
    final directLen = (last - first).distance;

    if (directLen > 0.025) {
      var maxDev = 0.0;
      for (final p in points) {
        final d = _pointToLineDist(p, first, last);
        if (d > maxDev) maxDev = d;
      }
      if (maxDev / directLen < 0.045) {
        return SmartInkResult(points: [first, last], shape: SmartInkShape.line);
      }
    }

    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final p in points) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }

    final w = maxX - minX;
    final h = maxY - minY;
    final diag = math.sqrt(w * w + h * h);

    if (diag > 0.04 && (last - first).distance / diag < 0.22) {
      final cx = (minX + maxX) / 2;
      final cy = (minY + maxY) / 2;
      final radii = points
          .map((p) => math.sqrt((p.dx - cx) * (p.dx - cx) + (p.dy - cy) * (p.dy - cy)))
          .toList();
      final meanR = radii.reduce((a, b) => a + b) / radii.length;
      final variance =
          radii.map((r) => (r - meanR).abs()).reduce((a, b) => a + b) /
          radii.length;
      final aspect = w > 0 && h > 0 ? math.min(w, h) / math.max(w, h) : 0.0;

      if (meanR > 0 && variance / meanR < 0.14 && aspect > 0.72) {
        const segments = 36;
        final circlePts = List<Offset>.generate(segments + 1, (i) {
          final theta = (i / segments) * math.pi * 2;
          return Offset(
            cx + meanR * math.cos(theta),
            cy + meanR * math.sin(theta),
          );
        });
        return SmartInkResult(points: circlePts, shape: SmartInkShape.circle);
      }

      var edgeMisses = 0;
      final tol = diag * 0.08;
      for (final p in points) {
        final near =
            (p.dx - minX).abs() < tol ||
            (p.dx - maxX).abs() < tol ||
            (p.dy - minY).abs() < tol ||
            (p.dy - maxY).abs() < tol;
        if (!near) edgeMisses++;
      }
      if (edgeMisses / points.length < 0.15) {
        return SmartInkResult(
          points: [
            Offset(minX, minY),
            Offset(maxX, minY),
            Offset(maxX, maxY),
            Offset(minX, maxY),
            Offset(minX, minY),
          ],
          shape: SmartInkShape.rectangle,
        );
      }
    }

    return SmartInkResult(
      points: _smoothCatmullRom(points),
      shape: SmartInkShape.none,
    );
  }
}
