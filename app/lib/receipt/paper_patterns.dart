import 'dart:math' as math;
import 'dart:ui';

import 'package:chronicles_printing/chronicles_printing.dart';

/// How heavy a line is: on thermal paper there is no grey, so a light line is dotted.
enum Stroke { light, normal, bold }

/// What a pattern draws with, in millimetres from the top left of the paper. The same
/// pattern goes to the printer ([BitmapPen]) and to the screen ([CanvasPen]).
abstract interface class Pen {
  void line(Offset a, Offset b, [Stroke stroke = Stroke.normal]);
  void dot(Offset c);
  void circle(Offset c, double r, [Stroke stroke = Stroke.normal]);
}

/// Ruled papers for the blank piece: the plain one, school and technical ones.
enum PaperPattern {
  plain,
  lines,
  narrowLines,
  squares,
  bigSquares,
  dots,
  millimetre,
  hexagons,
  isometric,
  semiLog,
  logLog,
  polar,
  staff,
  handwriting,
  checklist;

  static PaperPattern byName(String? name) => values.where((p) => p.name == name).firstOrNull ?? plain;

  /// The spacing of the ruling in mm (line to line, square side, hexagon side, row of
  /// the checklist), for the rulings whose spacing can be chosen; null for the others.
  double? get defaultStep => switch (this) {
        lines => 7,
        narrowLines || squares || dots || isometric => 5,
        bigSquares => 10,
        hexagons => 4,
        checklist => 8,
        _ => null,
      };

  bool get adjustable => defaultStep != null;

  static const minStep = 3.0, maxStep = 20.0;

  /// Margin line from the left edge, as on school notebooks.
  static const marginMm = 9.0;

  /// Draws the pattern on a piece [w] × [h] mm, with [step] instead of the default
  /// spacing where it can be chosen, and a margin line on the left if [margin].
  void draw(Pen pen, double w, double h, {double? step, bool margin = false}) {
    final st = (step ?? defaultStep ?? 5).clamp(minStep, maxStep).toDouble();
    if (margin) pen.line(const Offset(marginMm, 0), Offset(marginMm, h), Stroke.bold);
    void rows(double step, {double from = 0, Stroke stroke = Stroke.normal, double left = 0, double? right}) {
      for (var y = from + step; y < h; y += step) {
        pen.line(Offset(left, y), Offset(right ?? w, y), stroke);
      }
    }

    // Vertical lines every [step], the grid centred across the width.
    void columns(double step, {Stroke stroke = Stroke.normal}) {
      for (var x = (w % step) / 2; x <= w; x += step) {
        pen.line(Offset(x, 0), Offset(x, h), stroke);
      }
    }

    switch (this) {
      case plain:
        break;
      case lines || narrowLines:
        rows(st);
      case squares || bigSquares:
        rows(st);
        columns(st);
      case dots:
        for (var y = st; y < h; y += st) {
          for (var x = (w % st) / 2; x <= w; x += st) {
            pen.dot(Offset(x, y));
          }
        }
      case millimetre:
        // Every millimetre light, every 5 mm normal, every centimetre bold.
        final x0 = (w % 10) / 2;
        for (var i = 0; x0 + i <= w; i++) {
          pen.line(Offset(x0 + i, 0), Offset(x0 + i, h), i % 10 == 0 ? Stroke.bold : (i % 5 == 0 ? Stroke.normal : Stroke.light));
        }
        for (var i = 1; i < h; i++) {
          pen.line(Offset(0, i.toDouble()), Offset(w, i.toDouble()), i % 10 == 0 ? Stroke.bold : (i % 5 == 0 ? Stroke.normal : Stroke.light));
        }
      case hexagons:
        // Pointy-top hexagons, edge to edge.
        final r = st;
        final dx = math.sqrt(3) * r, dy = 1.5 * r;
        for (var row = 0; row * dy < h + r; row++) {
          for (var col = -1; col * dx < w + dx; col++) {
            final c = Offset(col * dx + (row.isOdd ? dx / 2 : 0), row * dy);
            for (var k = 0; k < 6; k++) {
              final a = math.pi / 6 + k * math.pi / 3, b = a + math.pi / 3;
              pen.line(c + Offset(r * math.cos(a), r * math.sin(a)), c + Offset(r * math.cos(b), r * math.sin(b)));
            }
          }
        }
      case isometric:
        // Equilateral triangles.
        final s = st;
        final t = s * math.sqrt(3) / 2;
        for (var y = 0.0; y < h; y += t) {
          pen.line(Offset(0, y), Offset(w, y));
        }
        final slope = math.tan(math.pi / 3);
        for (var x = -h / slope; x < w + h / slope; x += s) {
          pen.line(Offset(x, 0), Offset(x + h / slope, h));
          pen.line(Offset(x, 0), Offset(x - h / slope, h));
        }
      case semiLog:
        _logColumns(pen, w, h);
        for (var y = 1.0; y < h; y++) {
          pen.line(Offset(0, y), Offset(w, y), y % 5 == 0 ? Stroke.normal : Stroke.light);
        }
      case logLog:
        _logColumns(pen, w, h);
        // Decades down the paper as tall as those across.
        final decade = w / 2;
        for (var top = 0.0; top < h; top += decade) {
          for (var k = 1; k <= 10; k++) {
            final y = top + decade * math.log(k) / math.ln10;
            if (y < h) pen.line(Offset(0, y), Offset(w, y), k == 1 || k == 10 ? Stroke.bold : Stroke.light);
          }
        }
      case polar:
        // One disc per width of paper: circles every 4 mm, rays every 15°.
        final radius = w / 2 - 1;
        for (var cy = w / 2; cy - radius < h; cy += w) {
          final c = Offset(w / 2, cy);
          for (var r = 4.0; r <= radius; r += 4) {
            pen.circle(c, r, r % 8 == 0 ? Stroke.normal : Stroke.light);
          }
          for (var k = 0; k < 24; k++) {
            final a = k * math.pi / 12;
            pen.line(c, c + Offset(radius * math.cos(a), radius * math.sin(a)), k % 6 == 0 ? Stroke.normal : Stroke.light);
          }
        }
      case staff:
        // Staves of five lines 1.8 mm apart, 7 mm between staves.
        for (var top = 6.0; top + 7.2 < h; top += 7.2 + 7) {
          for (var k = 0; k < 5; k++) {
            pen.line(Offset(1.5, top + k * 1.8), Offset(w - 1.5, top + k * 1.8));
          }
        }
      case handwriting:
        // Ascender line, a light middle line, the baseline; 4 mm between groups.
        for (var top = 5.0; top + 7 < h; top += 11) {
          pen
            ..line(Offset(0, top), Offset(w, top))
            ..line(Offset(0, top + 3.5), Offset(w, top + 3.5), Stroke.light)
            ..line(Offset(0, top + 7), Offset(w, top + 7), Stroke.bold);
        }
      case checklist:
        // A box and a line every row; the box grows with the row, up to 4 mm.
        final box = (st - 3).clamp(2.0, 4.0);
        for (var y = st; y < h; y += st) {
          pen
            ..line(Offset(2, y - 1 - box), Offset(2 + box, y - 1 - box))
            ..line(Offset(2 + box, y - 1 - box), Offset(2 + box, y - 1))
            ..line(Offset(2 + box, y - 1), Offset(2, y - 1))
            ..line(Offset(2, y - 1), Offset(2, y - 1 - box))
            ..line(Offset(box + 5, y), Offset(w - 1.5, y));
        }
    }
  }

  /// Two decades across the width, 1 to 100: a line for every unit of each.
  static void _logColumns(Pen pen, double w, double h) {
    final decade = w / 2;
    for (var d = 0; d < 2; d++) {
      for (var k = 1; k <= 10; k++) {
        if (d == 1 && k == 1) continue;
        final x = decade * (d + math.log(k) / math.ln10);
        pen.line(Offset(x, 0), Offset(x, h), k == 1 || k == 10 ? Stroke.bold : Stroke.light);
      }
    }
  }
}

/// Draws a pattern into a print: one dot for a normal line, two for a bold one, every
/// other dot for a light one.
class BitmapPen implements Pen {
  BitmapPen(this.bitmap, this.dotsPerMm);
  final MonoBitmap bitmap;
  final double dotsPerMm;

  void _plot(int x, int y) {
    if (x >= 0 && y >= 0 && x < bitmap.width && y < bitmap.height) bitmap.set(x, y, true);
  }

  @override
  void line(Offset a, Offset b, [Stroke stroke = Stroke.normal]) {
    final x0 = a.dx * dotsPerMm, y0 = a.dy * dotsPerMm, x1 = b.dx * dotsPerMm, y1 = b.dy * dotsPerMm;
    final steps = math.max((x1 - x0).abs(), (y1 - y0).abs()).ceil();
    final across = (x1 - x0).abs() >= (y1 - y0).abs(); // thicken across the line
    for (var i = 0; i <= steps; i++) {
      if (stroke == Stroke.light && i.isOdd) continue;
      final t = steps == 0 ? 0.0 : i / steps;
      final x = (x0 + (x1 - x0) * t).round(), y = (y0 + (y1 - y0) * t).round();
      _plot(x, y);
      if (stroke == Stroke.bold) across ? _plot(x, y + 1) : _plot(x + 1, y);
    }
  }

  @override
  void dot(Offset c) {
    final x = (c.dx * dotsPerMm).round(), y = (c.dy * dotsPerMm).round();
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx.abs() + dy.abs() < 2) _plot(x + dx, y + dy);
      }
    }
  }

  @override
  void circle(Offset c, double r, [Stroke stroke = Stroke.normal]) {
    final n = (2 * math.pi * r * dotsPerMm).ceil().clamp(8, 1 << 14);
    for (var i = 0; i < n; i++) {
      if (stroke == Stroke.light && i.isOdd) continue;
      final a = 2 * math.pi * i / n;
      _plot(((c.dx + r * math.cos(a)) * dotsPerMm).round(), ((c.dy + r * math.sin(a)) * dotsPerMm).round());
    }
  }
}

/// Draws a pattern on screen at [scale] points per millimetre, in [color]; light lines
/// fade rather than dot, and vanish when they would be closer than the eye can tell.
class CanvasPen implements Pen {
  CanvasPen(this.canvas, this.scale, this.color);
  final Canvas canvas;
  final double scale;
  final Color color;

  Paint _paint(Stroke s) => Paint()
    ..color = color.withValues(alpha: switch (s) { Stroke.light => 0.35, Stroke.normal => 0.75, Stroke.bold => 1 })
    ..strokeWidth = switch (s) { Stroke.bold => 1.4, _ => 0.7 }
    ..style = PaintingStyle.stroke;

  bool _skip(Stroke s) => s == Stroke.light && scale < 2.2;

  @override
  void line(Offset a, Offset b, [Stroke stroke = Stroke.normal]) {
    if (!_skip(stroke)) canvas.drawLine(a * scale, b * scale, _paint(stroke));
  }

  @override
  void dot(Offset c) => canvas.drawCircle(c * scale, math.max(0.7, 0.2 * scale), Paint()..color = color);

  @override
  void circle(Offset c, double r, [Stroke stroke = Stroke.normal]) {
    if (!_skip(stroke)) canvas.drawCircle(c * scale, r * scale, _paint(stroke));
  }
}
