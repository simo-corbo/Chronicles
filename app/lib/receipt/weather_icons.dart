import 'dart:math' as math;
import 'dart:ui';

/// Weather icons from geometric primitives, ported from the Python edition. Black on
/// white only, with strokes thick enough to survive the thermal head.
void drawWeatherIcon(Canvas c, int code, Offset o, double s, {bool isDay = true}) {
  final x = o.dx, y = o.dy;
  final lw = math.max(2.0, s / 18);
  final ink = Paint()..color = const Color(0xFF000000);
  final stroke = Paint()
    ..color = const Color(0xFF000000)
    ..strokeWidth = lw
    ..strokeCap = StrokeCap.round;

  if (code == 0) {
    _sun(c, Offset(x + s / 2, y + s / 2), s * 0.45, isDay);
  } else if (code == 1 || code == 2) {
    _sun(c, Offset(x + s * 0.64, y + s * 0.34), s * 0.32, isDay);
    _cloud(c, x + s * 0.02, y + s * 0.40, s * 0.72, s * 0.50);
  } else if (code == 3) {
    _cloud(c, x + s * 0.30, y + s * 0.12, s * 0.62, s * 0.42, solid: true);
    _cloud(c, x, y + s * 0.30, s * 0.86, s * 0.60);
  } else if (code == 45 || code == 48) {
    _cloud(c, x + s * 0.1, y + s * 0.05, s * 0.8, s * 0.5);
    for (var i = 0; i < 3; i++) {
      final yy = y + s * (0.68 + i * 0.13);
      final inset = 0.08 * (i % 2);
      c.drawLine(Offset(x + s * (0.08 + inset), yy), Offset(x + s * (0.92 - inset), yy), stroke);
    }
  } else {
    final storm = code >= 95;
    final snow = const {71, 73, 75, 77, 85, 86}.contains(code);
    final drizzle = const {51, 53, 55, 56, 57}.contains(code);
    _cloud(c, x + s * 0.04, y + s * 0.02, s * 0.92, s * 0.58, solid: storm || const {65, 67, 82}.contains(code));
    if (storm) {
      const bolt = [(0.55, 0.58), (0.36, 0.82), (0.50, 0.82), (0.40, 1.0), (0.66, 0.74), (0.52, 0.74), (0.62, 0.58)];
      c.drawPath(Path()..addPolygon([for (final (px, py) in bolt) Offset(x + s * px, y + s * py)], true), ink);
    } else if (snow) {
      for (final (px, py) in const [(0.28, 0.75), (0.52, 0.88), (0.74, 0.74)]) {
        final r = s * 0.06, cx = x + s * px, cy = y + s * py;
        c
          ..drawLine(Offset(cx - r, cy), Offset(cx + r, cy), stroke)
          ..drawLine(Offset(cx, cy - r), Offset(cx, cy + r), stroke)
          ..drawLine(Offset(cx - r * .7, cy - r * .7), Offset(cx + r * .7, cy + r * .7), stroke)
          ..drawLine(Offset(cx - r * .7, cy + r * .7), Offset(cx + r * .7, cy - r * .7), stroke);
      }
    } else if (drizzle) {
      for (final (px, py) in const [(0.30, 0.74), (0.52, 0.86), (0.72, 0.74), (0.42, 0.97), (0.64, 0.97)]) {
        c.drawCircle(Offset(x + s * px, y + s * py), s * 0.035, ink);
      }
    } else {
      final rain = Paint()
        ..color = const Color(0xFF000000)
        ..strokeWidth = lw + 1
        ..strokeCap = StrokeCap.round;
      for (final px in const [0.30, 0.50, 0.70]) {
        c.drawLine(Offset(x + s * px, y + s * 0.70), Offset(x + s * (px - 0.1), y + s * 0.98), rain);
      }
    }
  }
}

/// A raindrop, for rain probability.
void drawDrop(Canvas c, Offset o, double s) {
  final ink = Paint()..color = const Color(0xFF000000);
  c
    ..drawPath(Path()..addPolygon([Offset(o.dx + s / 2, o.dy), Offset(o.dx + s * 0.15, o.dy + s * 0.6), Offset(o.dx + s * 0.85, o.dy + s * 0.6)], true), ink)
    ..drawOval(Rect.fromLTRB(o.dx + s * 0.15, o.dy + s * 0.3, o.dx + s * 0.85, o.dy + s), ink);
}

void _cloudShape(Canvas c, double x, double y, double w, double h, Paint p) {
  c
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x, y + h * 0.42, x + w, y + h), Radius.circular(h * 0.29)), p)
    ..drawOval(Rect.fromLTRB(x + w * 0.10, y + h * 0.22, x + w * 0.50, y + h * 0.88), p)
    ..drawOval(Rect.fromLTRB(x + w * 0.34, y, x + w * 0.86, y + h * 0.84), p);
}

void _cloud(Canvas c, double x, double y, double w, double h, {bool solid = false}) {
  final t = math.max(2.0, (h / 11).roundToDouble());
  _cloudShape(c, x, y, w, h, Paint()..color = const Color(0xFF000000));
  if (!solid) _cloudShape(c, x + t, y + t, w - 2 * t, h - 2 * t, Paint()..color = const Color(0xFFFFFFFF));
}

void _sun(Canvas c, Offset center, double r, bool isDay) {
  final ink = Paint()..color = const Color(0xFF000000);
  if (!isDay) {
    c
      ..drawCircle(center, r * 0.7, ink)
      ..drawOval(Rect.fromLTRB(center.dx - r * 0.35, center.dy - r * 0.95, center.dx + r * 0.95, center.dy + r * 0.45), Paint()..color = const Color(0xFFFFFFFF));
    return;
  }
  c.drawCircle(center, r * 0.48, ink);
  final ray = Paint()
    ..color = const Color(0xFF000000)
    ..strokeWidth = math.max(2.0, r / 7)
    ..strokeCap = StrokeCap.round;
  for (var k = 0; k < 8; k++) {
    final a = k * math.pi / 4;
    c.drawLine(center + Offset(math.cos(a), math.sin(a)) * r * 0.66, center + Offset(math.cos(a), math.sin(a)) * r, ray);
  }
}
