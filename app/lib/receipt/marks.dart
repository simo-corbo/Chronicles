import 'dart:math' as math;
import 'dart:ui';

/// Marks that tell the calendars apart in the agenda, drawn as shapes so they print
/// the same on any paper, whatever the font.
enum CalendarMark {
  dot,
  ring,
  square,
  triangle,
  diamond,
  star,
  plus,
  heart;

  static CalendarMark? byName(String? name) => values.where((m) => m.name == name).firstOrNull;

  /// Draws the mark filling [box].
  void paint(Canvas canvas, Rect box, Color color) {
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, box.width * 0.14);
    final c = box.center, r = box.shortestSide / 2;
    switch (this) {
      case dot:
        canvas.drawCircle(c, r * 0.8, fill);
      case ring:
        canvas.drawCircle(c, r * 0.72, stroke);
      case square:
        canvas.drawRect(Rect.fromCenter(center: c, width: r * 1.5, height: r * 1.5), fill);
      case triangle:
        canvas.drawPath(Path()..moveTo(c.dx, c.dy - r * 0.9)..lineTo(c.dx + r * 0.95, c.dy + r * 0.75)..lineTo(c.dx - r * 0.95, c.dy + r * 0.75)..close(), fill);
      case diamond:
        canvas.drawPath(Path()..moveTo(c.dx, c.dy - r)..lineTo(c.dx + r * 0.8, c.dy)..lineTo(c.dx, c.dy + r)..lineTo(c.dx - r * 0.8, c.dy)..close(), fill);
      case star:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5, rr = i.isEven ? r : r * 0.42;
          final p = c + Offset(rr * math.cos(a), rr * math.sin(a));
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path..close(), fill);
      case plus:
        final t = r * 0.42;
        canvas
          ..drawRect(Rect.fromCenter(center: c, width: r * 1.8, height: t), fill)
          ..drawRect(Rect.fromCenter(center: c, width: t, height: r * 1.8), fill);
      case heart:
        final path = Path()
          ..moveTo(c.dx, c.dy + r * 0.85)
          ..cubicTo(c.dx - r * 1.3, c.dy - r * 0.1, c.dx - r * 0.55, c.dy - r * 1.05, c.dx, c.dy - r * 0.35)
          ..cubicTo(c.dx + r * 0.55, c.dy - r * 1.05, c.dx + r * 1.3, c.dy - r * 0.1, c.dx, c.dy + r * 0.85)
          ..close();
        canvas.drawPath(path, fill);
    }
  }
}

/// A small ink drawing beside the masthead, chosen by the reader.
enum MastheadLogo {
  star,
  sun,
  moon,
  heart,
  diamond,
  plus,
  ring;

  static MastheadLogo? byName(String? name) => values.where((m) => m.name == name).firstOrNull;

  void paint(Canvas canvas, Rect box, Color color) {
    final c = box.center, r = box.shortestSide / 2;
    final fill = Paint()..color = color;
    switch (this) {
      case sun:
        canvas.drawCircle(c, r * 0.42, fill);
        final ray = Paint()
          ..color = color
          ..strokeWidth = math.max(1, r * 0.14)
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r * 0.6, c + Offset(math.cos(a), math.sin(a)) * r * 0.95, ray);
        }
      case moon:
        canvas.drawPath(
          Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: c, radius: r * 0.85)), Path()..addOval(Rect.fromCircle(center: c + Offset(r * 0.38, -r * 0.2), radius: r * 0.72))),
          fill,
        );
      case star:
        CalendarMark.star.paint(canvas, box, color);
      case heart:
        CalendarMark.heart.paint(canvas, box, color);
      case diamond:
        CalendarMark.diamond.paint(canvas, box, color);
      case plus:
        CalendarMark.plus.paint(canvas, box, color);
      case ring:
        CalendarMark.ring.paint(canvas, box, color);
    }
  }
}
