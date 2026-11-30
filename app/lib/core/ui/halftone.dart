import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Density 0..1 at a point. Coordinates are in units of the height: y runs 0..1 down,
/// x runs 0..[aspect] right, so circles stay round whatever the box.
typedef Density = double Function(double x, double y, double aspect);

/// A halftone illustration: a staggered grid of dots whose size follows [density],
/// like a photo printed on newsprint or on thermal paper. Drawn as vectors, so it is
/// sharp at any size; the dots keep a constant pitch ([pitch] logical pixels).
class Halftone extends StatelessWidget {
  const Halftone({super.key, required this.density, this.color, this.pitch = 7, this.semanticLabel});
  final Density density;
  final Color? color;
  final double pitch;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final paint = CustomPaint(painter: _HalftonePainter(density, color ?? const Color(0xFF17150F), pitch), size: Size.infinite);
    return semanticLabel == null ? ExcludeSemantics(child: paint) : Semantics(image: true, label: semanticLabel, child: paint);
  }
}

class _HalftonePainter extends CustomPainter {
  _HalftonePainter(this.density, this.color, this.pitch);
  final Density density;
  final Color color;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = Path();
    final rMax = pitch * 0.56;
    var row = 0;
    for (var y = pitch / 2; y < size.height; y += pitch * 0.87, row++) {
      for (var x = row.isOdd ? pitch : pitch / 2; x < size.width; x += pitch) {
        final v = density(x / size.height, y / size.height, size.width / size.height).clamp(0.0, 1.0);
        if (v < 0.04) continue;
        path.addOval(Rect.fromCircle(center: Offset(x, y), radius: rMax * math.sqrt(v)));
      }
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HalftonePainter old) => old.color != color || old.pitch != pitch || old.density != density;
}

double _blob(double x, double y, double cx, double cy, double r, double soft) {
  final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
  return ((r - d) / soft + 0.5).clamp(0.0, 1.0);
}

/// Today's sky as a halftone, from the weather code (WMO), for any box shape.
abstract final class Skies {
  static final _cache = <(int, bool), Density>{};

  /// A row of cumulus puffs across the box, centred at height [cy].
  static double _cloud(double x, double y, double a, {double cy = 0.42, double scale = 1}) {
    final w = math.min(a, 2.6);
    final left = (a - w) / 2;
    double puff(double fx, double dy, double r) => _blob(x, y, left + w * fx, cy + dy * scale, r * scale, 0.07);
    return [
      puff(0.18, 0.10, 0.20),
      puff(0.34, -0.04, 0.27),
      puff(0.52, -0.10, 0.31),
      puff(0.70, 0.0, 0.25),
      puff(0.84, 0.10, 0.18),
      // flat base
      (y > cy + 0.02 * scale && y < cy + 0.28 * scale && x > left + w * 0.12 && x < left + w * 0.9) ? 1.0 : 0.0,
    ].reduce(math.max);
  }

  static double _rain(double x, double y, double a, {double from = 0.72}) {
    if (y < from) return 0;
    final phase = (x * 9 + y * 4) % 1;
    return phase < 0.18 ? 0.85 * (1 - (y - from) / (1.1 - from)) : 0;
  }

  static double _sun(double x, double y, double cx, double cy, double r) {
    final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
    if (d < r) return 1;
    // Rays: denser along 12 directions.
    final angle = math.atan2(y - cy, x - cx);
    final ray = (math.cos(angle * 12).abs() > 0.92) ? 0.55 : 0.0;
    return math.max(0, math.max(ray, 0.55 - (d - r) * 1.6) * (1 - (d - r) / 0.9).clamp(0.0, 1.0));
  }

  static Density forCode(int code, {bool day = true}) => _cache.putIfAbsent((code, day), () => _scene(code, day));

  static Density _scene(int code, bool day) {
    if (code >= 95) {
      return (x, y, a) {
        final bolt = _bolt(x - a / 2, y);
        return math.max(math.max(_cloud(x, y, a, cy: 0.34) * (0.55 + 0.45 * y), _rain(x, y, a, from: 0.66)), bolt ? 1.0 : 0.0);
      };
    }
    if (const {71, 73, 75, 77, 85, 86}.contains(code)) {
      return (x, y, a) {
        final flake = y > 0.66 && (((x * 13).floor() * 7 + (y * 11).floor() * 3) % 5 == 0) ? 0.9 : 0.0;
        return math.max(_cloud(x, y, a, cy: 0.34) * 0.8, flake);
      };
    }
    if (const {51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82}.contains(code)) {
      return (x, y, a) => math.max(_cloud(x, y, a, cy: 0.36) * (0.5 + 0.5 * y), _rain(x, y, a));
    }
    if (code == 45 || code == 48) {
      return (x, y, a) => ((y * 8).floor().isEven ? 0.5 : 0.1) * (0.35 + 0.65 * y);
    }
    if (code >= 2) {
      // Overcast or partly cloudy: the sun behind the clouds.
      return (x, y, a) => math.max(_cloud(x, y, a, cy: 0.5) * 0.9, day && code < 3 ? _sun(x, y, a * 0.72, 0.32, 0.2) * 0.7 : 0.0);
    }
    return (x, y, a) => day ? math.max(_sun(x, y, a / 2, 0.62, 0.26), _horizon(y)) : _moon(x - a / 2, y);
  }

  static bool _bolt(double dx, double y) {
    if (y < 0.55 || y > 0.98) return false;
    final t = (y - 0.55) / 0.43;
    final cx = t < 0.5 ? -0.12 * t : -0.06 + 0.16 * (t - 0.5);
    return (dx - cx).abs() < 0.035;
  }

  static double _horizon(double y) => y > 0.86 ? (((y * 50).floor().isEven) ? 0.5 : 0.08) : 0;

  static double _moon(double dx, double y) {
    final lit = _blob(dx, y, 0, 0.48, 0.3, 0.02);
    final shadow = _blob(dx, y, 0.12, 0.40, 0.28, 0.02);
    return math.max(lit - shadow, 0) + 0.05;
  }

  /// Sunrise over a horizon: the cover of the morning edition.
  static double dawn(double x, double y, double a) {
    if (y > 0.72) return math.max(0, 0.55 - (y - 0.72)) * ((y * 46).floor().isEven ? 1 : 0.15);
    return _sun(x, y, a / 2, 0.72, 0.3);
  }
}
