import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'halftone.dart';

/// The objects on the desk; each one stands for an area of the app.
enum DeskItem { window, plant, calendar, phone, printer, paper, notebook, coffee, radio, ticket, chart, stamp, lamp, scissors }

/// A desk seen from above, drawn in ink and halftone: the window with today's sky,
/// a plant, the calendar, the phone, the printer with its receipt, today's paper, a
/// notebook, a coffee; then a rubber stamp, a lamp, scissors on a ruler; further down a
/// radio, a train ticket and a note with a chart. The camera can glide to one object ([focus]) and back to [overview].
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
    this.overview,
    this.zoom = true,
    this.lamp = 'system',
    this.captions = true,
  });

  /// Whether the [labels] show under the objects; they fade when this changes (they
  /// still name the objects to screen readers).
  final bool captions;

  /// The app's look, shown by the lamp: `light` lit, `dark` off, `system` with a small
  /// solar panel (it follows the daylight of the system).
  final String lamp;

  /// Whether the camera moves to [focus]; when false the object in focus is only
  /// highlighted (the others dim), as on desktop where its section sits beside the desk.
  final bool zoom;

  /// What the camera frames when nothing is in focus; the whole desk by default.
  final Rect? overview;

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

  static const scene = Size(720, 1040);

  /// The upper part of the desk, the classic view (window to paper).
  static const top = Rect.fromLTWH(0, 0, 720, 540);

  static const rects = <DeskItem, Rect>{
    DeskItem.window: Rect.fromLTWH(24, 22, 250, 170),
    DeskItem.plant: Rect.fromLTWH(300, 34, 112, 112),
    DeskItem.calendar: Rect.fromLTWH(440, 34, 124, 150),
    DeskItem.phone: Rect.fromLTWH(600, 70, 92, 176),
    DeskItem.printer: Rect.fromLTWH(46, 250, 226, 236),
    DeskItem.paper: Rect.fromLTWH(306, 222, 210, 278),
    DeskItem.notebook: Rect.fromLTWH(546, 290, 148, 200),
    DeskItem.stamp: Rect.fromLTWH(58, 548, 132, 96),
    DeskItem.lamp: Rect.fromLTWH(262, 530, 150, 128),
    DeskItem.scissors: Rect.fromLTWH(452, 556, 244, 84),
    DeskItem.coffee: Rect.fromLTWH(590, 910, 86, 86),
    DeskItem.radio: Rect.fromLTWH(40, 760, 250, 150),
    DeskItem.ticket: Rect.fromLTWH(326, 778, 196, 104),
    DeskItem.chart: Rect.fromLTWH(560, 720, 136, 136),
  };

  /// How long the camera takes to glide between objects.
  static const glide = Duration(milliseconds: 650);
  static const glideCurve = Curves.easeInOutCubic;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final view = Size(box.maxWidth, box.maxHeight.isFinite ? box.maxHeight : box.maxWidth * scene.height / scene.width);
      final target = focus == null || !zoom ? (overview ?? Offset.zero & scene) : rects[focus]!.inflate(46);
      // The camera glides over the scene's own coordinates and is framed into the view
      // on every frame, so it stays smooth while the view itself changes size.
      Matrix4 frame(Rect r) {
        final scale = math.min(view.width / r.width, view.height / r.height).clamp(0.1, 3.2).toDouble();
        return Matrix4.identity()
          ..translateByDouble(view.width / 2 - r.center.dx * scale, view.height / 2 - r.center.dy * scale, 0, 1)
          ..scaleByDouble(scale, scale, 1, 1);
      }

      // The scene keeps its own size inside a Stack, so taps reach every object: a
      // scaled child larger than its box would only be hit inside the box.
      return ClipRect(
        child: SizedBox(
          width: view.width,
          height: view.height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: tilt ? (focus == null ? 0.12 : 0.04) : 0),
            duration: glide,
            curve: glideCurve,
            builder: (context, angle, child) => Transform(
              transform: angle == 0
                  ? Matrix4.identity()
                  : (Matrix4.identity()
                      ..setEntry(3, 2, 0.0007)
                      ..rotateX(angle)),
              alignment: Alignment.center,
              child: child,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: scene.width,
                  height: scene.height,
                  child: TweenAnimationBuilder<Rect?>(
                    tween: RectTween(end: target),
                    duration: glide,
                    curve: glideCurve,
                    builder: (context, r, child) => Transform(transform: frame(r ?? target), child: child),
                    child: SizedBox.fromSize(size: scene, child: _scene(context)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _scene(BuildContext context) {
    Widget place(DeskItem item, Widget child, {double angle = 0}) {
      final r = rects[item]!;
      final dim = focus != null && focus != item;
      return Positioned.fromRect(
        rect: r,
        child: Semantics(
          button: onTap != null && labels[item] != null,
          label: labels[item],
          excludeSemantics: true,
          onTap: onTap == null || labels[item] == null ? null : () => onTap!(item),
          child: GestureDetector(
            key: ValueKey('desk-${item.name}'),
            onTap: onTap == null ? null : () => onTap!(item),
            behavior: HitTestBehavior.opaque,
            child: AnimatedOpacity(
              opacity: dim ? 0.35 : 1,
              duration: glide,
              curve: glideCurve,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Transform.rotate(angle: angle, child: child),
                  ),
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
                      left: -40,
                      right: -40,
                      bottom: -40,
                      child: AnimatedOpacity(
                        opacity: captions ? 1 : 0,
                        duration: const Duration(milliseconds: 260),
                        child: Text(
                          labels[item]!.toUpperCase(),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: const TextStyle(fontFamily: Fonts.ui, fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: 2.4, color: _ink),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The desk top: warm paper with a faint halftone grain.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFE6E0D3),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [BoxShadow(color: Color(0x2617150F), blurRadius: 40, spreadRadius: -10, offset: Offset(0, 24))],
            ),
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
        place(DeskItem.stamp, const _Stamp(), angle: -0.05),
        place(DeskItem.lamp, _Lamp(state: lamp)),
        place(DeskItem.scissors, const _Scissors(), angle: 0.04),
        place(DeskItem.coffee, const _Coffee()),
        place(DeskItem.radio, const _Radio(), angle: 0.03),
        place(DeskItem.ticket, const _Ticket(), angle: -0.09),
        place(DeskItem.chart, const _Chart(), angle: 0.06),
      ],
    );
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
      decoration: BoxDecoration(
        border: Border.all(color: _ink, width: 1.2),
        color: const Color(0xFFF7F4EC),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Halftone(density: Skies.forCode(weatherCode), pitch: 6),
            ),
          ),
          const Align(
            alignment: Alignment.center,
            child: VerticalDivider(width: 2, thickness: 2, color: _ink),
          ),
        ],
      ),
    ),
  );
}

class _Plant extends StatelessWidget {
  const _Plant();

  @override
  Widget build(BuildContext context) => Stack(
    children: [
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
    ],
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.day});
  final int day;

  @override
  Widget build(BuildContext context) => Container(
    decoration: _object(),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 34,
          color: _red,
          alignment: Alignment.center,
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [_Ring(), SizedBox(width: 30), _Ring()]),
        ),
        Expanded(
          child: Center(
            child: Text(
              '$day',
              style: const TextStyle(fontFamily: Fonts.text, fontSize: 70, fontWeight: FontWeight.w700, height: 1, letterSpacing: -3, color: _ink, fontVariations: [FontVariation('opsz', 60)]),
            ),
          ),
        ),
        for (var i = 0; i < 3; i++) Container(height: 1, margin: const EdgeInsets.fromLTRB(14, 0, 14, 7), color: const Color(0x4017150F)),
      ],
    ),
  );
}

class _Ring extends StatelessWidget {
  const _Ring();

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _sheet,
      border: Border.all(color: _ink, width: 1.4),
    ),
  );
}

class _Phone extends StatelessWidget {
  const _Phone();

  @override
  Widget build(BuildContext context) => Container(
    decoration: _object(color: _ink, radius: 16, lift: 1.2),
    padding: const EdgeInsets.all(6),
    child: Container(
      decoration: BoxDecoration(color: const Color(0xFF26231C), borderRadius: BorderRadius.circular(11)),
      child: Center(
        child: Container(
          width: 22,
          height: 4,
          decoration: BoxDecoration(color: const Color(0xFF4A463D), borderRadius: BorderRadius.circular(2)),
        ),
      ),
    ),
  );
}

class _Printer extends StatelessWidget {
  const _Printer();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      // The receipt hanging out towards the viewer.
      Positioned(
        left: 58,
        right: 58,
        top: 34,
        height: 196,
        child: Container(
          decoration: BoxDecoration(
            color: _sheet,
            border: Border.all(color: _ink, width: 1.2),
            boxShadow: const [BoxShadow(color: Color(0x2217150F), blurRadius: 10, offset: Offset(3, 8))],
          ),
          padding: const EdgeInsets.fromLTRB(10, 120, 10, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in const [1.0, 0.8, 0.9, 0.55]) ...[
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: w,
                  child: Container(height: 3, color: const Color(0x9917150F)),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 130,
        child: Container(
          decoration: _object(color: const Color(0xFFF2EFE8), radius: 22, lift: 1.3),
          child: Stack(
            children: [
              Positioned(
                left: 40,
                right: 40,
                top: 30,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(4)),
                ),
              ),
              Positioned(
                right: 24,
                bottom: 22,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _ink, width: 1.6),
                    color: _sheet,
                  ),
                ),
              ),
              Positioned(
                left: 26,
                bottom: 32,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2F8F5B)),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            masthead,
            maxLines: 1,
            style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 26, height: 1, color: _ink),
          ),
        ),
        const SizedBox(height: 5),
        Container(height: 2, color: _ink),
        const SizedBox(height: 2),
        Container(height: 1, color: _ink),
        const SizedBox(height: 10),
        for (final w in const [0.9, 0.7]) ...[
          FractionallySizedBox(
            alignment: Alignment.center,
            widthFactor: w,
            child: Container(height: 9, color: _ink),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 4),
        SizedBox(height: 70, child: Halftone(density: Skies.forCode(weatherCode), pitch: 4.5)),
        const SizedBox(height: 10),
        for (var i = 0; i < 8; i++) ...[
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: i % 3 == 2 ? 0.6 : 1,
            child: Container(height: 3, color: const Color(0x8017150F)),
          ),
          const SizedBox(height: 6),
        ],
      ],
    ),
  );
}

class _Notebook extends StatelessWidget {
  const _Notebook();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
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
            decoration: BoxDecoration(
              color: _ink,
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(color: Color(0x3317150F), blurRadius: 10, offset: Offset(4, 10))],
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: 26,
                decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(6)),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _Coffee extends StatelessWidget {
  const _Coffee();

  @override
  Widget build(BuildContext context) => Stack(
    children: [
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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _ink, width: 1.2),
            ),
            child: ClipOval(child: Halftone(pitch: 4, density: (x, y, a) => 0.75 - 0.4 * math.max(0, 1 - ((x - 0.35) * (x - 0.35) + (y - 0.35) * (y - 0.35)) * 12))),
          ),
        ),
      ),
    ],
  );
}

/// A small radio for the news: speaker grille in dots, a tuning scale, two knobs.
class _Radio extends StatelessWidget {
  const _Radio();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      // The antenna.
      Positioned(
        right: 30,
        top: -46,
        child: Transform.rotate(angle: 0.5, child: Container(width: 4, height: 90, color: _ink)),
      ),
      Positioned.fill(
        child: Container(
          decoration: _object(color: const Color(0xFFF2EFE8), radius: 18, lift: 1.2),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _ink, width: 1.6),
                    color: _sheet,
                  ),
                  padding: const EdgeInsets.all(6),
                  child: ClipOval(child: Halftone(pitch: 7, density: (x, y, a) => 0.55)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: _sheet,
                        border: Border.all(color: _ink, width: 1.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(child: CustomPaint(painter: _Scale())),
                          const Positioned(
                            left: 38,
                            top: 4,
                            bottom: 4,
                            child: SizedBox(width: 2.5, child: ColoredBox(color: _red)),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_Knob(), _Knob()]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Knob extends StatelessWidget {
  const _Knob();

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _ink,
      border: Border.all(color: _ink, width: 1.4),
    ),
    alignment: Alignment.topCenter,
    child: Container(width: 3, height: 11, margin: const EdgeInsets.only(top: 3), color: _sheet),
  );
}

class _Scale extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _ink
      ..strokeWidth = 1.2;
    for (var i = 0; i <= 12; i++) {
      final x = 8 + (size.width - 16) * i / 12;
      canvas.drawLine(Offset(x, size.height - 8), Offset(x, size.height - (i.isEven ? 20 : 14)), paint);
    }
  }

  @override
  bool shouldRepaint(_Scale old) => false;
}

/// A train ticket for the strikes: a stub behind a perforation, a punched hole.
class _Ticket extends StatelessWidget {
  const _Ticket();

  @override
  Widget build(BuildContext context) => Container(
    decoration: _object(radius: 4),
    clipBehavior: Clip.antiAlias,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 52,
          color: _red,
          alignment: Alignment.center,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE6E0D3),
              border: Border.all(color: _ink, width: 1.2),
            ),
          ),
        ),
        CustomPaint(size: const Size(2, double.infinity), painter: _Perforation()),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(height: 9, color: _ink),
                const SizedBox(height: 8),
                for (final w in const [0.8, 0.55]) ...[
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: w,
                    child: Container(height: 3, color: const Color(0x9917150F)),
                  ),
                  const SizedBox(height: 6),
                ],
                const Spacer(),
                // A barcode.
                SizedBox(
                  height: 18,
                  child: Row(
                    children: [
                      for (var i = 0; i < 22; i++)
                        Expanded(
                          flex: 1 + (i * 7 % 3),
                          child: Container(color: i.isEven ? _ink : null),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Perforation extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _ink
      ..strokeWidth = 1.6;
    for (var y = 4.0; y < size.height; y += 9) {
      canvas.drawLine(Offset(1, y), Offset(1, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(_Perforation old) => false;
}

/// A note with a market line, for rates and markets.
class _Chart extends StatelessWidget {
  const _Chart();

  @override
  Widget build(BuildContext context) => Container(
    decoration: _object(color: const Color(0xFFF6F2E8), radius: 3),
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 7, color: _ink)),
            const SizedBox(width: 10),
            const Text('▲', style: TextStyle(fontSize: 16, height: 1, color: _red)),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(child: CustomPaint(painter: _MarketLine())),
      ],
    ),
  );
}

class _MarketLine extends CustomPainter {
  static const _points = [0.62, 0.7, 0.55, 0.6, 0.42, 0.5, 0.35, 0.4, 0.22, 0.3, 0.12];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0x3317150F)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      canvas.drawLine(Offset(0, size.height * i / 4), Offset(size.width, size.height * i / 4), grid);
    }
    Offset at(int i) => Offset(size.width * i / (_points.length - 1), size.height * _points[i]);
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < _points.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = _ink,
    );
    canvas.drawCircle(at(_points.length - 1), 5, Paint()..color = _red);
  }

  @override
  bool shouldRepaint(_MarketLine old) => false;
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

/// A rubber stamp for the masthead: the wooden knob on its block, and beside it the
/// red imprint of the paper's name.
class _Stamp extends StatelessWidget {
  const _Stamp();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      // The imprint, slightly crooked, as stamps are.
      Positioned(
        left: 0,
        top: 6,
        width: 74,
        height: 58,
        child: Transform.rotate(
          angle: -0.14,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: _red, width: 2.4),
              borderRadius: BorderRadius.circular(3),
            ),
            padding: const EdgeInsets.all(4),
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: _red, width: 1)),
              alignment: Alignment.center,
              child: const Text(
                'C',
                style: TextStyle(fontFamily: Fonts.masthead, fontSize: 30, height: 1, color: _red),
              ),
            ),
          ),
        ),
      ),
      // The stamp: a block with its knob, seen from above.
      Positioned(
        right: 0,
        top: 20,
        width: 66,
        height: 66,
        child: Container(
          decoration: _object(color: const Color(0xFFD9C7A4), radius: 8, lift: 1.4),
          alignment: Alignment.center,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF8C5A33),
              border: Border.all(color: _ink, width: 1.6),
              boxShadow: const [BoxShadow(color: Color(0x4017150F), blurRadius: 6, offset: Offset(2, 4))],
            ),
            child: ClipOval(
              child: Opacity(opacity: 0.35, child: Halftone(pitch: 4, density: (x, y, a) => 0.6 * (1 - (x + y) / 2))),
            ),
          ),
        ),
      ),
    ],
  );
}

/// A desk lamp from above, for light and dark: an arm on a heavy base, the shade
/// tilted down, a warm pool of light on the desk.
class _Lamp extends StatelessWidget {
  const _Lamp({required this.state});
  final String state;

  @override
  Widget build(BuildContext context) {
    final lit = state != 'dark';
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The pool of light on the desk; when the lamp is off, a faint shadow.
        Positioned(
          left: -34,
          top: 4,
          width: 150,
          height: 130,
          child: AnimatedOpacity(
            opacity: lit ? 1 : 0,
            duration: const Duration(milliseconds: 400),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [const Color(0xFFFFF7DC), const Color(0xFFFFF7DC).withValues(alpha: 0.55), const Color(0x00FFF7DC)], stops: const [0, 0.55, 1]),
              ),
            ),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _LampArm())),
        // The base.
        Positioned(
          right: 4,
          bottom: 2,
          width: 46,
          height: 46,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _ink,
              boxShadow: const [BoxShadow(color: Color(0x4017150F), blurRadius: 8, offset: Offset(3, 5))],
            ),
            alignment: Alignment.center,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lit ? _red : const Color(0xFF3A372F),
                border: Border.all(color: _sheet, width: 1.2),
              ),
            ),
          ),
        ),
        // Following the system: a small solar panel wired to the base.
        if (state == 'system')
          Positioned(
            right: -22,
            top: 4,
            width: 46,
            height: 34,
            child: Transform.rotate(
              angle: 0.18,
              child: Container(
                decoration: _object(color: const Color(0xFF2C3A55), radius: 2, lift: 0.8),
                padding: const EdgeInsets.all(3),
                // Twelve cells in a grid.
                child: Column(
                  children: [
                    for (var row = 0; row < 3; row++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: row == 0 ? 0 : 1.5),
                          child: Row(
                            children: [
                              for (var col = 0; col < 4; col++)
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: col == 0 ? 0 : 1.5),
                                    child: const ColoredBox(color: Color(0xFF4F6489)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        // The shade: a dome, lit from inside at its rim when on.
        Positioned(
          left: 4,
          top: 26,
          width: 76,
          height: 64,
          child: Transform.rotate(
            angle: -0.5,
            child: CustomPaint(painter: _Shade(lit: lit)),
          ),
        ),
      ],
    );
  }
}

class _LampArm extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset(size.width - 27, size.height - 25), elbow = Offset(size.width - 8, 26), head = const Offset(58, 40);
    final arm = Path()
      ..moveTo(base.dx, base.dy)
      ..lineTo(elbow.dx, elbow.dy)
      ..lineTo(head.dx, head.dy);
    canvas
      ..drawPath(
        arm,
        Paint()
          ..color = _ink
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      )
      ..drawPath(
        arm,
        Paint()
          ..color = const Color(0xFF5E5A51)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      )
      ..drawCircle(elbow, 6.5, Paint()..color = _ink)
      ..drawCircle(elbow, 2.5, Paint()..color = _sheet);
  }

  @override
  bool shouldRepaint(_LampArm old) => false;
}

class _Shade extends CustomPainter {
  _Shade({required this.lit});
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final dome = Path()
      ..moveTo(r.left, r.bottom * 0.78)
      ..quadraticBezierTo(r.left, r.top, r.center.dx, r.top)
      ..quadraticBezierTo(r.right, r.top, r.right, r.bottom * 0.78)
      ..close();
    canvas.drawShadow(dome, _ink, 6, false);
    canvas.drawPath(dome, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE04A30), _red, Color(0xFF8E2213)]).createShader(r));
    // The rim and the bulb's glow inside it.
    final rim = Rect.fromLTRB(r.left, r.bottom * 0.62, r.right, r.bottom);
    canvas
      ..drawOval(rim, Paint()..color = lit ? const Color(0xFFFFF4D6) : const Color(0xFF3A372F))
      ..drawOval(rim.deflate(7), Paint()..color = lit ? const Color(0xFFFFE7A8) : const Color(0xFF17150F))
      ..drawOval(
        rim,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      )
      ..drawPath(
        dome,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
  }

  @override
  bool shouldRepaint(_Shade old) => old.lit != lit;
}

/// Scissors on a ruler: cutting and ordering the paper, and its length.
class _Scissors extends StatelessWidget {
  const _Scissors();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: 0,
        right: 0,
        top: 22,
        height: 46,
        child: Container(
          decoration: _object(color: const Color(0xFFEFE6CF), radius: 3),
          child: CustomPaint(painter: _RulerMarks()),
        ),
      ),
      Positioned(left: 46, top: -6, width: 150, height: 96, child: CustomPaint(painter: _ScissorsPainter())),
    ],
  );
}

class _RulerMarks extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _ink
      ..strokeWidth = 1.2;
    final step = (size.width - 16) / 40;
    for (var i = 0; i <= 40; i++) {
      final x = 8 + i * step;
      canvas.drawLine(Offset(x, 0), Offset(x, i % 10 == 0 ? 18 : (i % 5 == 0 ? 12 : 7)), paint);
      if (i % 10 == 0) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${i ~/ 10 * 5}',
            style: const TextStyle(fontFamily: Fonts.ui, fontSize: 9, fontWeight: FontWeight.w700, color: _ink),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 2, 18));
      }
    }
  }

  @override
  bool shouldRepaint(_RulerMarks old) => false;
}

class _ScissorsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = _ink
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final steel = Paint()..color = const Color(0xFFB9B5AC);
    final pivot = Offset(size.width * 0.52, size.height * 0.5);
    // Two blades, slightly open, crossing at the pivot.
    for (final sign in const [-1.0, 1.0]) {
      final tip = Offset(size.width, size.height * 0.5 + sign * 9);
      final back = Offset(size.width * 0.3, size.height * 0.5 - sign * 12);
      final blade = Path()
        ..moveTo(back.dx, back.dy)
        ..quadraticBezierTo(pivot.dx, pivot.dy - sign * 9, tip.dx, tip.dy)
        ..quadraticBezierTo(pivot.dx + 10, pivot.dy + sign * 2, back.dx + 6, back.dy + sign * 8)
        ..close();
      canvas
        ..drawPath(blade, steel)
        ..drawPath(blade, ink);
      // The handle loop, in red.
      final loop = Rect.fromCenter(center: Offset(size.width * 0.15, size.height * 0.5 - sign * 22), width: 40, height: 30);
      canvas
        ..drawOval(loop, Paint()..color = _red)
        ..drawOval(loop, ink)
        ..drawOval(loop.deflate(8), Paint()..color = const Color(0xFFEFE6CF))
        ..drawOval(loop.deflate(8), ink)
        ..drawLine(Offset(loop.right - 4, loop.center.dy + sign * 4), back, ink..strokeWidth = 5)
        ..drawLine(
          Offset(loop.right - 4, loop.center.dy + sign * 4),
          back,
          Paint()
            ..color = _red
            ..strokeWidth = 2.5,
        );
      ink.strokeWidth = 1.8;
    }
    canvas
      ..drawCircle(pivot, 4.5, Paint()..color = _sheet)
      ..drawCircle(pivot, 4.5, ink);
  }

  @override
  bool shouldRepaint(_ScissorsPainter old) => false;
}
