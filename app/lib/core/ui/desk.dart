import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'halftone.dart';

/// The objects on the desk; each one stands for an area of the app.
enum DeskItem { window, plant, calendar, phone, printer, paper, notebook, coffee }

/// A desk seen from above, drawn in ink and halftone: the window with today's sky,
/// a plant, the calendar, the phone, the printer with its receipt, today's paper, a
/// notebook, a coffee. The camera can glide to one object ([focus]) and back.
/// Shared by the setup and by the settings.
class Desk extends StatelessWidget {
  const Desk({
    super.key,
    this.focus,
    this.onTap,
    this.masthead = 'Chronicles',
    this.day = 30,
    this.weatherCode = 3,
    this.done = const {},
    this.labels = const {},
    this.tilt = true,
  });

  final DeskItem? focus;
  final ValueChanged<DeskItem>? onTap;
  final String masthead;
  final int day;
  final int weatherCode;

  /// Objects already set up: a small vermilion check.
  final Set<DeskItem> done;

  /// Optional captions shown under objects (settings).
  final Map<DeskItem, String> labels;

  /// A slight perspective, as if looking at the desk from a chair.
  final bool tilt;

  static const scene = Size(720, 540);

  static const rects = <DeskItem, Rect>{
    DeskItem.window: Rect.fromLTWH(24, 22, 250, 170),
    DeskItem.plant: Rect.fromLTWH(300, 34, 112, 112),
    DeskItem.calendar: Rect.fromLTWH(440, 34, 124, 150),
    DeskItem.phone: Rect.fromLTWH(600, 70, 92, 176),
    DeskItem.printer: Rect.fromLTWH(46, 250, 226, 176),
    DeskItem.paper: Rect.fromLTWH(306, 222, 210, 278),
    DeskItem.notebook: Rect.fromLTWH(546, 290, 148, 200),
    DeskItem.coffee: Rect.fromLTWH(196, 440, 86, 86),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final view = Size(box.maxWidth, box.maxHeight.isFinite ? box.maxHeight : box.maxWidth * scene.height / scene.width);
        final target = focus == null ? Offset.zero & scene : rects[focus]!.inflate(46);
        final scale = math.min(view.width / target.width, view.height / target.height).clamp(0.1, 3.2).toDouble();
        final dx = view.width / 2 - target.center.dx * scale, dy = view.height / 2 - target.center.dy * scale;
        return ClipRect(
          child: SizedBox(
            width: view.width,
            height: view.height,
            child: TweenAnimationBuilder<Matrix4>(
              tween: Matrix4Tween(end: Matrix4.identity()..translateByDouble(dx, dy, 0, 1)..scaleByDouble(scale, scale, 1, 1)),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOutCubic,
              builder: (context, m, child) => Transform(
                transform: (tilt ? (Matrix4.identity()..setEntry(3, 2, 0.0007)..rotateX(focus == null ? 0.12 : 0.04)) : Matrix4.identity()),
                alignment: Alignment.center,
                child: Transform(transform: m, child: child),
              ),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: scene.width,
                maxWidth: scene.width,
                minHeight: scene.height,
                maxHeight: scene.height,
                child: SizedBox.fromSize(size: scene, child: _scene(context)),
              ),
            ),
          ),
        );
      });

  Widget _scene(BuildContext context) {
    Widget place(DeskItem item, Widget child, {double angle = 0}) {
      final r = rects[item]!;
      final dim = focus != null && focus != item;
      return Positioned.fromRect(
        rect: r,
        child: GestureDetector(
          onTap: onTap == null ? null : () => onTap!(item),
          behavior: HitTestBehavior.opaque,
          child: AnimatedOpacity(
            opacity: dim ? 0.35 : 1,
            duration: const Duration(milliseconds: 500),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Transform.rotate(angle: angle, child: child)),
              if (done.contains(item))
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(color: _red, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, size: 17, color: Colors.white),
                  ),
                ),
              if (labels[item] != null)
                Positioned(
                  left: -20,
                  right: -20,
                  bottom: -26,
                  child: Text(labels[item]!, textAlign: TextAlign.center, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.6, color: _ink)),
                ),
            ]),
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: [
      // The desk top: warm paper with a faint halftone grain.
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFE6E0D3), borderRadius: BorderRadius.circular(28), boxShadow: const [
            BoxShadow(color: Color(0x2617150F), blurRadius: 40, spreadRadius: -10, offset: Offset(0, 24)),
          ]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Opacity(opacity: 0.22, child: Halftone(pitch: 9, density: (x, y, a) => 0.08 + 0.1 * math.sin(y * 9 + math.sin(x * 2.3) * 1.4).abs())),
          ),
        ),
      ),
      place(DeskItem.window, _Window(weatherCode: weatherCode)),
      place(DeskItem.plant, const _Plant()),
      place(DeskItem.calendar, _Calendar(day: day), angle: 0.04),
      place(DeskItem.phone, const _Phone(), angle: -0.12),
      place(DeskItem.printer, const _Printer()),
      place(DeskItem.paper, _Paper(masthead: masthead, weatherCode: weatherCode), angle: -0.06),
      place(DeskItem.notebook, const _Notebook(), angle: 0.07),
      place(DeskItem.coffee, const _Coffee()),
    ]);
  }
}

const _ink = Color(0xFF17150F);
const _sheet = Color(0xFFFBFAF6);
const _red = Color(0xFFC8321C);

BoxDecoration _object({Color color = _sheet, double radius = 6, double lift = 1}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _ink, width: 1.6),
      boxShadow: [
        BoxShadow(color: const Color(0x3317150F), blurRadius: 4 * lift, offset: Offset(0, 2 * lift)),
        BoxShadow(color: const Color(0x2617150F), blurRadius: 26 * lift, spreadRadius: -8, offset: Offset(6 * lift, 18 * lift)),
      ],
    );

class _Window extends StatelessWidget {
  const _Window({required this.weatherCode});
  final int weatherCode;

  @override
  Widget build(BuildContext context) => Container(
        decoration: _object(color: _sheet, radius: 10),
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.2), color: const Color(0xFFF7F4EC)),
          child: Stack(children: [
            Positioned.fill(child: Padding(padding: const EdgeInsets.all(6), child: Halftone(density: Skies.forCode(weatherCode), pitch: 6))),
            const Align(alignment: Alignment.center, child: VerticalDivider(width: 2, thickness: 2, color: _ink)),
          ]),
        ),
      );
}

class _Plant extends StatelessWidget {
  const _Plant();

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEFEBE2),
              border: Border.all(color: _ink, width: 1.6),
              boxShadow: const [BoxShadow(color: Color(0x2617150F), blurRadius: 24, spreadRadius: -6, offset: Offset(6, 16))],
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: ClipOval(
              child: Halftone(
                pitch: 5,
                density: (x, y, a) {
                  final dx = x - 0.5, dy = y - 0.5, angle = math.atan2(dy, dx), r = math.sqrt(dx * dx + dy * dy);
                  final leaf = (math.cos(angle * 5) * 0.5 + 0.5) * 0.5;
                  return r < 0.08 ? 0.2 : (r < 0.2 + leaf * 0.6 ? 0.85 - r : 0);
                },
              ),
            ),
          ),
        ),
      ]);
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.day});
  final int day;

  @override
  Widget build(BuildContext context) => Container(
        decoration: _object(),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 34,
            color: _red,
            alignment: Alignment.center,
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Ring(),
              SizedBox(width: 30),
              _Ring(),
            ]),
          ),
          Expanded(
            child: Center(
              child: Text('$day', style: const TextStyle(fontFamily: Fonts.text, fontSize: 70, fontWeight: FontWeight.w700, height: 1, letterSpacing: -3, color: _ink, fontVariations: [FontVariation('opsz', 60)])),
            ),
          ),
          for (var i = 0; i < 3; i++) Container(height: 1, margin: const EdgeInsets.fromLTRB(14, 0, 14, 7), color: const Color(0x4017150F)),
        ]),
      );
}

class _Ring extends StatelessWidget {
  const _Ring();

  @override
  Widget build(BuildContext context) =>
      Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: _sheet, border: Border.all(color: _ink, width: 1.4)));
}

class _Phone extends StatelessWidget {
  const _Phone();

  @override
  Widget build(BuildContext context) => Container(
        decoration: _object(color: _ink, radius: 16, lift: 1.2),
        padding: const EdgeInsets.all(6),
        child: Container(
          decoration: BoxDecoration(color: const Color(0xFF26231C), borderRadius: BorderRadius.circular(11)),
          child: Center(child: Container(width: 22, height: 4, decoration: BoxDecoration(color: const Color(0xFF4A463D), borderRadius: BorderRadius.circular(2)))),
        ),
      );
}

class _Printer extends StatelessWidget {
  const _Printer();

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        // The receipt hanging out towards the viewer.
        Positioned(
          left: 58,
          right: 58,
          top: 34,
          height: 196,
          child: Container(
            decoration: BoxDecoration(color: _sheet, border: Border.all(color: _ink, width: 1.2), boxShadow: const [BoxShadow(color: Color(0x2217150F), blurRadius: 10, offset: Offset(3, 8))]),
            padding: const EdgeInsets.fromLTRB(10, 120, 10, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final w in const [1.0, 0.8, 0.9, 0.55]) ...[
                FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: w, child: Container(height: 3, color: const Color(0x9917150F))),
                const SizedBox(height: 6),
              ],
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 130,
          child: Container(
            decoration: _object(color: const Color(0xFFF2EFE8), radius: 22, lift: 1.3),
            child: Stack(children: [
              Positioned(left: 40, right: 40, top: 30, child: Container(height: 8, decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(4)))),
              Positioned(
                right: 24,
                bottom: 22,
                child: Container(width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _ink, width: 1.6), color: _sheet)),
              ),
              Positioned(left: 26, bottom: 32, child: Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2F8F5B)))),
            ]),
          ),
        ),
      ]);
}

class _Paper extends StatelessWidget {
  const _Paper({required this.masthead, required this.weatherCode});
  final String masthead;
  final int weatherCode;

  @override
  Widget build(BuildContext context) => Container(
        decoration: _object(radius: 2, lift: 1.1),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        clipBehavior: Clip.hardEdge,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(masthead, maxLines: 1, style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 26, height: 1, color: _ink))),
          const SizedBox(height: 5),
          Container(height: 2, color: _ink),
          const SizedBox(height: 2),
          Container(height: 1, color: _ink),
          const SizedBox(height: 10),
          for (final w in const [0.9, 0.7]) ...[
            FractionallySizedBox(alignment: Alignment.center, widthFactor: w, child: Container(height: 9, color: _ink)),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 4),
          SizedBox(height: 70, child: Halftone(density: Skies.forCode(weatherCode), pitch: 4.5)),
          const SizedBox(height: 10),
          for (var i = 0; i < 8; i++) ...[
            FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: i % 3 == 2 ? 0.6 : 1, child: Container(height: 3, color: const Color(0x8017150F))),
            const SizedBox(height: 6),
          ],
        ]),
      );
}

class _Notebook extends StatelessWidget {
  const _Notebook();

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: Container(
            decoration: _object(color: const Color(0xFFF6F2E8), radius: 6),
            child: CustomPaint(painter: _Lines()),
          ),
        ),
        Positioned(left: 12, top: 0, bottom: 0, child: Container(width: 1.5, color: const Color(0x99C8321C))),
        // The pen.
        Positioned(
          right: -24,
          top: 40,
          child: Transform.rotate(
            angle: 0.5,
            child: Container(
              width: 12,
              height: 150,
              decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(6), boxShadow: const [BoxShadow(color: Color(0x3317150F), blurRadius: 10, offset: Offset(4, 10))]),
              child: Align(alignment: Alignment.topCenter, child: Container(height: 26, decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(6)))),
            ),
          ),
        ),
      ]);
}

class _Coffee extends StatelessWidget {
  const _Coffee();

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _sheet,
              border: Border.all(color: _ink, width: 1.6),
              boxShadow: const [BoxShadow(color: Color(0x2617150F), blurRadius: 20, spreadRadius: -4, offset: Offset(5, 12))],
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _ink, width: 1.2)),
              child: ClipOval(child: Halftone(pitch: 4, density: (x, y, a) => 0.75 - 0.4 * math.max(0, 1 - ((x - 0.35) * (x - 0.35) + (y - 0.35) * (y - 0.35)) * 12))),
            ),
          ),
        ),
      ]);
}

class _Lines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x5517150F)
      ..strokeWidth = 1;
    for (var y = 30.0; y < size.height - 8; y += 18) {
      canvas.drawLine(Offset(20, y), Offset(size.width - 12, y), paint);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => false;
}
