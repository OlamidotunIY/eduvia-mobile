/// Purpose:
///   Pure-Dart interactive math graph builder & plotter modal for Eduvia Mobile boards.
///
/// Responsibilities:
///   - Safely parse and evaluate real equations in `x` (`+ - * / ^`, `sin`, `cos`, `tan`,
///     `sqrt`, `abs`, `log`, `exp`, `pi`, `e`, implicit multiplication like `2x` or `2(x+1)`).
///   - Render a live multi-curve Cartesian preview with grid and axes.
///   - Emit crisp vector [BoardCanvasStroke] geometry (axes + sampled curves) that syncs
///     directly to both Web and Mobile boards without requiring a schema change.
library;

import 'dart:math' as math;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';

const _plotPalette = <String>[
  '#2563EB',
  '#10B981',
  '#F59E0B',
  '#EC4899',
  '#9333EA',
];

/// Safe recursive-descent evaluator for single-variable expressions in `x`.
double? evalMathExpr(String raw, double xVal) {
  final cleaned = _normalizeMathExpr(raw);
  if (cleaned.isEmpty) return null;
  try {
    final parser = _MathParser(cleaned, xVal);
    final value = parser.parseExpression();
    if (parser.pos != parser.src.length || !value.isFinite) return null;
    return value;
  } catch (_) {
    return null;
  }
}

String _normalizeMathExpr(String raw) {
  var s = raw.trim().toLowerCase();
  if (s.isEmpty) return '';
  s = s.replaceFirst(RegExp(r'^(?:y|f\s*\(\s*x\s*\))\s*=\s*'), '');
  s = s
      .replaceAll(' ', '')
      .replaceAll('**', '^')
      .replaceAll('×', '*')
      .replaceAll('÷', '/')
      .replaceAll('π', 'pi');
  // Insert explicit multiplication for common implicit forms (`2x`, `2(`, `)x`, `)(`).
  s = s.replaceAllMapped(RegExp(r'(\d)([a-z(])'), (m) => '${m[1]}*${m[2]}');
  s = s.replaceAllMapped(RegExp(r'\)([a-z\d(])'), (m) => ')*${m[1]}');
  s = s.replaceAllMapped(RegExp(r'(x|\))(\()'), (m) => '${m[1]}*${m[2]}');
  return s;
}

class _MathParser {
  _MathParser(this.src, this.xVal);

  final String src;
  final double xVal;
  int pos = 0;

  double parseExpression() {
    var val = parseTerm();
    while (pos < src.length && (src[pos] == '+' || src[pos] == '-')) {
      final op = src[pos++];
      final rhs = parseTerm();
      val = op == '+' ? val + rhs : val - rhs;
    }
    return val;
  }

  double parseTerm() {
    var val = parsePower();
    while (pos < src.length && (src[pos] == '*' || src[pos] == '/')) {
      final op = src[pos++];
      final rhs = parsePower();
      val = op == '*' ? val * rhs : val / rhs;
    }
    return val;
  }

  double parsePower() {
    var base = parseUnary();
    if (pos < src.length && src[pos] == '^') {
      pos++;
      final exp = parsePower();
      base = math.pow(base, exp).toDouble();
    }
    return base;
  }

  double parseUnary() {
    if (pos < src.length && src[pos] == '-') {
      pos++;
      return -parseUnary();
    }
    if (pos < src.length && src[pos] == '+') {
      pos++;
      return parseUnary();
    }
    return parsePrimary();
  }

  double parsePrimary() {
    if (pos >= src.length) throw FormatException('Unexpected end');
    if (src[pos] == '(') {
      pos++;
      final v = parseExpression();
      if (pos >= src.length || src[pos++] != ')') {
        throw FormatException('Unclosed parenthesis');
      }
      return v;
    }

    final numMatch = RegExp(r'^\d+(?:\.\d+)?').firstMatch(src.substring(pos));
    if (numMatch != null) {
      pos += numMatch.end;
      return double.parse(numMatch.group(0)!);
    }

    final idMatch = RegExp(r'^[a-z]+').firstMatch(src.substring(pos));
    if (idMatch != null) {
      final id = idMatch.group(0)!;
      pos += id.length;
      if (id == 'x') return xVal;
      if (id == 'pi') return math.pi;
      if (id == 'e') return math.e;
      if (pos < src.length && src[pos] == '(') {
        pos++;
        final arg = parseExpression();
        if (pos >= src.length || src[pos++] != ')') {
          throw FormatException('Missing ) after $id');
        }
        return switch (id) {
          'sin' => math.sin(arg),
          'cos' => math.cos(arg),
          'tan' => math.tan(arg),
          'sqrt' => math.sqrt(arg),
          'abs' => arg.abs(),
          'log' || 'ln' => math.log(arg),
          'exp' => math.exp(arg),
          _ => throw FormatException('Unknown function $id'),
        };
      }
      throw FormatException('Unknown identifier $id');
    }

    throw FormatException('Unexpected char ${src[pos]}');
  }
}

/// Converts plotted equations into crisp vector [BoardCanvasStroke]s anchored at `(originX, originY)`.
List<BoardCanvasStroke> buildGraphBoardStrokes({
  required List<String> equations,
  required double originX,
  required double originY,
  required bool isDarkSurface,
  double width = 360,
  double height = 260,
  double xMin = -6,
  double xMax = 6,
  double yMin = -6,
  double yMax = 6,
  String? workspaceKey,
}) {
  const uuid = Uuid();
  final axisColor = isDarkSurface ? '#CBD5E1' : '#334155';
  final strokes = <BoardCanvasStroke>[
    BoardCanvasStroke(
      id: uuid.v4(),
      kind: BoardStrokeKind.axes,
      points: [
        BoardCanvasPoint(x: originX, y: originY),
        BoardCanvasPoint(x: originX + width, y: originY + height),
      ],
      colorIndex: 0,
      colorHex: axisColor,
      strokeWidth: 1.8,
      workspaceKey: workspaceKey,
    ),
  ];

  final xSpan = xMax - xMin;
  final ySpan = yMax - yMin;

  for (var i = 0; i < equations.length; i++) {
    final expr = equations[i].trim();
    if (expr.isEmpty) continue;
    final color = _plotPalette[i % _plotPalette.length];
    final currentPts = <BoardCanvasPoint>[];
    const samples = 120;

    void flush() {
      if (currentPts.length >= 2) {
        strokes.add(
          BoardCanvasStroke(
            id: uuid.v4(),
            kind: BoardStrokeKind.freehand,
            penStyle: BoardPenStyle.handwriting,
            points: List<BoardCanvasPoint>.from(currentPts),
            colorIndex: (i + 1) % 6,
            colorHex: color,
            strokeWidth: 2.6,
            workspaceKey: workspaceKey,
          ),
        );
      }
      currentPts.clear();
    }

    for (var s = 0; s <= samples; s++) {
      final xv = xMin + (xSpan * s) / samples;
      final yv = evalMathExpr(expr, xv);
      if (yv == null || yv < yMin - 2 || yv > yMax + 2) {
        flush();
        continue;
      }
      final clampedY = yv.clamp(yMin, yMax);
      final px = originX + ((xv - xMin) / xSpan) * width;
      final py = originY + height - ((clampedY - yMin) / ySpan) * height;
      currentPts.add(BoardCanvasPoint(x: px, y: py));
    }
    flush();
  }

  return strokes;
}

class BoardGraphInsertSheet extends StatefulWidget {
  const BoardGraphInsertSheet({
    super.key,
    required this.isDarkSurface,
    required this.onInsert,
  });

  final bool isDarkSurface;
  final ValueChanged<List<String>> onInsert;

  @override
  State<BoardGraphInsertSheet> createState() => _BoardGraphInsertSheetState();
}

class _BoardGraphInsertSheetState extends State<BoardGraphInsertSheet> {
  final List<TextEditingController> _controllers = [
    TextEditingController(text: 'y = x^2 - 2'),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _equations =>
      _controllers.map((c) => c.text.trim()).where((e) => e.isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final eqs = _equations;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.chartLine, size: 18),
                  const SizedBox(width: 8),
                  Text('Insert graph', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: widget.isDarkSurface
                      ? const Color(0xFF0F172A)
                      : pallet.card,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: pallet.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: CustomPaint(
                    painter: _GraphPreviewPainter(
                      equations: eqs,
                      isDarkSurface: widget.isDarkSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < _controllers.length; i++) ...[
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(
                          int.parse(_plotPalette[i % _plotPalette.length].replaceFirst('#', '0xFF')),
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controllers[i],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'e.g. y = sin(x) or y = 2x + 1',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                      ),
                    ),
                    if (_controllers.length > 1)
                      IconButton(
                        onPressed: () => setState(() {
                          final removed = _controllers.removeAt(i);
                          removed.dispose();
                        }),
                        icon: const Icon(LucideIcons.trash2, size: 16),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _controllers.length >= 5
                        ? null
                        : () => setState(
                              () => _controllers.add(TextEditingController()),
                            ),
                    icon: const Icon(LucideIcons.plus, size: 15),
                    label: const Text('Add equation'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: eqs.isEmpty
                        ? null
                        : () {
                            widget.onInsert(eqs);
                            Navigator.of(context).pop();
                          },
                    icon: const Icon(LucideIcons.check, size: 16),
                    label: const Text('Insert on board'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GraphPreviewPainter extends CustomPainter {
  const _GraphPreviewPainter({
    required this.equations,
    required this.isDarkSurface,
  });

  final List<String> equations;
  final bool isDarkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = isDarkSurface
          ? Colors.white.withValues(alpha: 0.08)
          : const Color(0xFF94A3B8).withValues(alpha: 0.25)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = isDarkSurface ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
      ..strokeWidth = 1.6;

    const divisions = 12;
    for (var i = 1; i < divisions; i++) {
      final dx = size.width * i / divisions;
      final dy = size.height * i / divisions;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axisPaint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      axisPaint,
    );

    const xMin = -6.0;
    const xMax = 6.0;
    const yMin = -6.0;
    const yMax = 6.0;

    for (var i = 0; i < equations.length; i++) {
      final color = Color(
        int.parse(_plotPalette[i % _plotPalette.length].replaceFirst('#', '0xFF')),
      );
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final path = Path();
      var penDown = false;
      for (var s = 0; s <= 120; s++) {
        final xv = xMin + ((xMax - xMin) * s) / 120;
        final yv = evalMathExpr(equations[i], xv);
        if (yv == null || yv < yMin - 2 || yv > yMax + 2) {
          penDown = false;
          continue;
        }
        final px = ((xv - xMin) / (xMax - xMin)) * size.width;
        final py = size.height - ((yv.clamp(yMin, yMax) - yMin) / (yMax - yMin)) * size.height;
        if (!penDown) {
          path.moveTo(px, py);
          penDown = true;
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPreviewPainter oldDelegate) => true;
}
