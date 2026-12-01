import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/theme/tokens.dart';

/// The sheet's colour after [wear] (0–1) of handling: newsprint warms as the day goes.
Color wornSheet(Color sheet, double wear) => Color.lerp(sheet, const Color(0xFFEBE1C9), 0.7 * wear)!;

/// The traces of a day of reading, drawn over a page: the fold across the middle, the
/// edges darkening, a thumb mark and, later, a dog-eared corner. [k] scales them with
/// the page (1 for a page 300 wide); [corner] leaves the dog-ear out; [crease] softens
/// the fold where it crosses text to read.
class WearPainter extends CustomPainter {
  WearPainter(this.wear, this.k, {this.corner = true, this.crease = 1});
  final bool corner;
  final double crease;
  final double wear;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    // The fold across the middle: a soft shadow under a thin highlight.
    final y = size.height * 0.5;
    final fold = (0.06 + 0.14 * wear) * crease;
    canvas
      ..drawRect(
        Rect.fromLTRB(0, y - 10 * k, size.width, y + 10 * k),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0x0017150F), Color.fromRGBO(23, 21, 15, fold), Color.fromRGBO(255, 255, 255, fold * 1.6), const Color(0x00FFFFFF)],
            stops: const [0, 0.48, 0.52, 1],
          ).createShader(Rect.fromLTRB(0, y - 10 * k, size.width, y + 10 * k)),
      )
      // The edges darken a little with handling.
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * k
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * k)
          ..color = Color.fromRGBO(120, 96, 52, 0.12 * wear),
      );
    // A thumb mark near the lower left edge, after a few hours.
    if (wear > 0.3) {
      final c = Offset(size.width * 0.08, size.height * 0.78);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 26 * k, height: 34 * k),
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * k)
          ..color = Color.fromRGBO(60, 52, 40, 0.09 * (wear - 0.3) / 0.7),
      );
    }
    // The lower right corner folds over, more as the day goes on.
    final ear = corner ? (wear - 0.15).clamp(0.0, 1.0) * 18 * k : 0.0;
    if (ear > 1) {
      final w = size.width, h = size.height;
      canvas
        ..drawPath(Path()..moveTo(w - ear, h)..lineTo(w, h - ear)..lineTo(w, h)..close(), Paint()..color = const Color(0xFFE6E0D3))
        ..drawPath(
          Path()..moveTo(w - ear, h)..lineTo(w, h - ear)..lineTo(w - ear, h - ear)..close(),
          Paint()..color = const Color(0xFFE9E1CD),
        )
        ..drawLine(Offset(w - ear, h), Offset(w, h - ear), Paint()
          ..color = const Color(0x3317150F)
          ..strokeWidth = 0.8);
    }
  }

  @override
  bool shouldRepaint(WearPainter old) => old.wear != wear || old.k != k || old.corner != corner || old.crease != crease;
}

/// The transparent sleeve the paper is delivered in: glossy streaks, crimped ends and
/// the vermilion band of the edition. [gone] 0 = on the paper, 1 = torn off and away.
class PlasticSleeve extends StatelessWidget {
  const PlasticSleeve({super.key, required this.width, required this.height, required this.gone, required this.bandTop, required this.bandBottom});
  final double width;
  final double height;
  final double gone;
  final String bandTop;
  final String bandBottom;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    // The short top piece flies up and left, the body drops down and right.
    final t = Curves.easeInCubic.transform(gone.clamp(0.0, 1.0));
    final fade = (1 - gone * 1.4).clamp(0.0, 1.0);
    const top = 0.15;
    Widget piece({required bool upper}) => _Gloss(
          width: width,
          height: height * (upper ? top : 1 - top),
          radius: upper ? const BorderRadius.vertical(top: Radius.circular(18)) : const BorderRadius.vertical(bottom: Radius.circular(18)),
          crimpTop: upper,
          crimpBottom: !upper,
          streaks: !upper,
        );
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            child: Opacity(
              opacity: fade,
              child: Transform(
                transform: Matrix4.identity()
                  ..translateByDouble(-40 * t, -height * 1.1 * t, 0, 1)
                  ..rotateZ(-0.3 * t),
                child: piece(upper: true),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: height * top,
            child: Opacity(
              opacity: fade,
              child: Transform(
                transform: Matrix4.identity()
                  ..translateByDouble(30 * t, height * 1.4 * t, 0, 1)
                  ..rotateZ(0.16 * t),
                child: Stack(clipBehavior: Clip.none, children: [
                  piece(upper: false),
                  // The edition's band, printed on the plastic.
                  Positioned(
                    right: 16,
                    bottom: 26,
                    child: Transform.rotate(
                      angle: 0.07,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
                        decoration: BoxDecoration(color: p.crimson, boxShadow: const [BoxShadow(color: Color(0x5517150F), blurRadius: 14, spreadRadius: -6, offset: Offset(0, 6))]),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          Text(bandTop, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.8, color: Colors.white)),
                          Text(bandBottom, style: TextStyle(fontFamily: Fonts.text, fontSize: 17, fontWeight: FontWeight.w700, height: 1.15, color: Colors.white, fontVariations: const [FontVariation('opsz', 17)])),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          // Perforated tear line between the two pieces.
          if (gone == 0)
            Positioned(left: 0, right: 0, top: height * top - 1, child: CustomPaint(size: Size(width, 2), painter: _Dashes(p.ink.withValues(alpha: 0.35)))),
        ]),
      ),
    );
  }
}

class _Gloss extends StatelessWidget {
  const _Gloss({required this.width, required this.height, required this.radius, this.crimpTop = false, this.crimpBottom = false, this.streaks = false});
  final double width;
  final double height;
  final BorderRadius radius;
  final bool crimpTop;
  final bool crimpBottom;
  final bool streaks;

  @override
  Widget build(BuildContext context) {
    Widget crimp() => Container(
          height: 12,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xC0FFFFFF), Color(0x30FFFFFF)], stops: [0.4, 0.4], tileMode: TileMode.repeated, end: Alignment(-0.985, 0)),
          ),
        );
    Widget streak(double left, double top, double w, double angle, double alpha) => Positioned(
          left: left,
          top: top,
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: w,
              height: 2.2,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: alpha), borderRadius: BorderRadius.circular(2), boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: alpha * 0.6), blurRadius: 4)]),
            ),
          ),
        );
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: const Color(0x99FFFFFF)),
          gradient: const LinearGradient(
            begin: Alignment(-1, -1),
            end: Alignment(1, 0.6),
            colors: [Color(0x9EFFFFFF), Color(0x14FFFFFF), Color(0x70FFFFFF), Color(0x0AFFFFFF), Color(0x52FFFFFF), Color(0x10FFFFFF)],
            stops: [0, 0.22, 0.38, 0.55, 0.74, 0.92],
          ),
        ),
        child: Stack(children: [
          if (crimpTop) Positioned(left: 0, right: 0, top: 0, child: crimp()),
          if (crimpBottom) Positioned(left: 0, right: 0, bottom: 0, child: crimp()),
          if (streaks) ...[
            streak(width * 0.08, height * 0.12, width * 0.45, -0.42, 0.8),
            streak(width * 0.55, height * 0.48, width * 0.36, -0.52, 0.65),
            streak(width * 0.16, height * 0.74, width * 0.26, 0.3, 0.7),
          ],
        ]),
      ),
    );
  }
}

class _Dashes extends CustomPainter {
  _Dashes(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = 8.0; x < size.width - 8; x += 9) {
      canvas.drawLine(Offset(x, 1), Offset(math.min(x + 5, size.width - 8), 1), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}
