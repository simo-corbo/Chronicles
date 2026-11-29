import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../theme/tokens.dart';

/// A model rendered in Blender as two frame sequences:
/// `turn_XX` — turning by a few degrees, scrubbed by the phone's tilt or a horizontal
/// drag, swaying slowly on its own when left alone;
/// an action sequence driven by progress (the paper coming out, the newspaper opening).
/// The middle turn frame and the first action frame share the same angle, so the
/// model turns to face the viewer before the action and the switch is seamless.
class StageModel {
  const StageModel({required this.folder, required this.action, required this.actionFrames, this.turnFrames = 25, this.restScale = 1.22, this.actionScale = 1.0, this.anchor = const Alignment(0, 0.75), this.label = '', this.mastheadCorners});
  final String folder;
  final String action;
  final int actionFrames;
  final int turnFrames;

  /// Camera closer at rest; it pulls back to 1.0 for the action.
  final double restScale;

  /// Camera for the action (wider shot: the paper grows, the newspaper opens).
  final double actionScale;

  /// Where the frame sits in its box and the point the camera zooms on: the printer
  /// stands on the bottom (paper grows upwards), the newspaper lies in the middle.
  final Alignment anchor;
  final String label;

  /// Per-frame screen corners of the blank masthead box (exported by newspaper.py),
  /// where the user's own title is drawn in perspective.
  final String? mastheadCorners;

  String turnAsset(int i) => '$folder/turn_${i.toString().padLeft(2, '0')}.webp';
  String actionAsset(int i) => '$folder/${action}_${i.toString().padLeft(2, '0')}.webp';

  /// tools/blender/newspaper.py — the home.
  static const newspaper = StageModel(folder: 'assets/newspaper', action: 'open', actionFrames: 30, restScale: 1.72, actionScale: 1.22, anchor: Alignment.center, label: 'Il giornale del mattino', mastheadCorners: 'assets/newspaper/masthead.json');

  /// tools/blender/animate.py — the print sheet.
  static const printer = StageModel(folder: 'assets/printer', action: 'print', actionFrames: 40, label: 'Stampante');
}

class PrinterStage extends StatefulWidget {
  const PrinterStage({super.key, this.progress, this.interactive = true, this.dragToTurn = true, this.model = StageModel.printer, this.masthead});

  /// Title printed on the 3D newspaper's front page.
  final String? masthead;

  /// When false, horizontal drags are left to the parent (the home uses them to open the newspaper).
  final bool dragToTurn;

  final StageModel model;

  /// Position in the action sequence, 0..1 (paper out, newspaper open); null at rest.
  final double? progress;
  final bool interactive;

  /// Where the tilt comes from: the accelerometer's x axis. Tests replace it.
  static Stream<double> Function() tiltSource =
      () => accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).map((e) => e.x);

  /// Decodes every frame ahead of time: switching frames must never flash.
  static Future<void> precache(BuildContext context, StageModel m) => Future.wait([
        for (var i = 0; i < m.turnFrames; i++) precacheImage(AssetImage(m.turnAsset(i)), context),
        for (var i = 0; i < m.actionFrames; i++) precacheImage(AssetImage(m.actionAsset(i)), context),
      ]);

  @override
  State<PrinterStage> createState() => _PrinterStageState();
}

class _PrinterStageState extends State<PrinterStage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick)..start();
  StreamSubscription<double>? _tilt;

  /// Current and target turn, -1..1 (0 = facing, the print angle).
  double _turn = 0, _tiltTarget = 0, _drag = 0;
  Duration _elapsed = Duration.zero, _lastInput = Duration.zero;
  bool _precached = false;
  Map<String, ({List<Offset> quad, bool visible})>? _corners;

  @override
  void initState() {
    super.initState();
    if (widget.interactive) {
      _tilt = PrinterStage.tiltSource().listen(
        (x) {
          // Phone rolled left/right: gravity moves along x. ±4 m/s² covers the range.
          final t = (x / 4).clamp(-1.0, 1.0);
          if ((t - _tiltTarget).abs() > 0.02) _lastInput = _elapsed;
          _tiltTarget = t;
        },
        onError: (_) {},
        cancelOnError: true,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      PrinterStage.precache(context, widget.model);
      final asset = widget.model.mastheadCorners;
      if (asset != null) {
        DefaultAssetBundle.of(context).loadString(asset).then((raw) {
          final json = jsonDecode(raw) as Map<String, Object?>;
          final parsed = {
            for (final e in json.entries)
              e.key: (
                quad: [for (final p in ((e.value! as Map)['quad']! as List)) Offset(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble())],
                visible: (e.value! as Map)['visible'] == true,
              ),
          };
          if (mounted) setState(() => _corners = parsed);
        }, onError: (_) {});
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _tilt?.cancel();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    _elapsed = elapsed;
    final printing = widget.progress != null;
    final idleFor = (elapsed - _lastInput).inMilliseconds / 1000;
    // Left alone for a while, the printer sways slowly, as if on a turntable.
    final sway = printing || idleFor < 2.5 ? 0.0 : 0.35 * math.sin((elapsed.inMilliseconds / 1000) * 0.6);
    final target = printing ? 0.0 : (_tiltTarget + _drag + sway).clamp(-1.0, 1.0);
    final next = _turn + (target - _turn) * 0.12;
    if ((next - _turn).abs() > 0.0005) setState(() => _turn = next);
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    // Action frames only once the model faces the viewer.
    final m = widget.model;
    final showAction = progress != null && _turn.abs() < 0.04;
    final asset = showAction
        ? m.actionAsset((progress.clamp(0.0, 1.0) * (m.actionFrames - 1)).round())
        : m.turnAsset(((_turn + 1) / 2 * (m.turnFrames - 1)).round());

    // The render's shadow reaches the frame edges: a radial fade hides the rectangle.
    final image = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => RadialGradient(
        center: m.anchor == Alignment.center ? const Alignment(0, 0.05) : const Alignment(0, 0.35),
        radius: 0.72,
        colors: const [Colors.white, Colors.white, Colors.transparent],
        stops: const [0, 0.62, 1],
      ).createShader(r),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0, 0.8, 1],
        ).createShader(r),
        child: _withMasthead(
          asset,
          Image.asset(asset, fit: BoxFit.contain, alignment: m.anchor == Alignment.center ? Alignment.center : Alignment.bottomCenter, gaplessPlayback: true, excludeFromSemantics: true),
        ),
      ),
    );
    // At rest the camera is closer; it pulls back when the paper starts to come out.
    final framed = AnimatedScale(
      scale: progress == null ? m.restScale : m.actionScale,
      alignment: m.anchor,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
      child: image,
    );
    if (!widget.interactive || !widget.dragToTurn) return Semantics(image: true, label: m.label, child: framed);
    return GestureDetector(
      onHorizontalDragUpdate: (d) {
        _lastInput = _elapsed;
        _drag = (_drag + d.delta.dx / 160).clamp(-1.0, 1.0);
      },
      onHorizontalDragEnd: (_) => _drag = 0,
      child: Semantics(image: true, label: m.label, child: framed),
    );
  }

  /// Draws the title over the blank masthead box of the current frame, warped onto its
  /// four corners (frames are square and drawn with BoxFit.contain).
  Widget _withMasthead(String asset, Widget image) {
    final title = widget.masthead;
    final frame = asset.split('/').last.split('.').first;
    final c = _corners?[frame];
    if (title == null || c == null || !c.visible) return image;
    final centred = widget.model.anchor == Alignment.center;
    return LayoutBuilder(builder: (context, box) {
      final side = math.min(box.maxWidth, box.maxHeight);
      final origin = Offset((box.maxWidth - side) / 2, centred ? (box.maxHeight - side) / 2 : box.maxHeight - side);
      final quad = [for (final p in c.quad) origin + p * side];
      const w = 1100.0, h = 174.0; // the box in texture pixels: keeps the type's proportions
      return Stack(fit: StackFit.expand, children: [
        image,
        Positioned(
          left: 0,
          top: 0,
          child: Transform(
            transform: _homography(quad)..multiply(Matrix4.diagonal3Values(1 / w, 1 / h, 1)),
            child: SizedBox(
              width: w,
              height: h,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(title, maxLines: 1, style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 128, height: 1.1, color: Color(0xD93A3733))),
                ),
              ),
            ),
          ),
        ),
      ]);
    });
  }
}

/// Projective transform taking the unit square (0,0) (1,0) (1,1) (0,1) to [q] = tl, tr, br, bl.
Matrix4 _homography(List<Offset> q) {
  final (x0, y0, x1, y1, x2, y2, x3, y3) = (q[0].dx, q[0].dy, q[1].dx, q[1].dy, q[2].dx, q[2].dy, q[3].dx, q[3].dy);
  final dx1 = x1 - x2, dx2 = x3 - x2, dx3 = x0 - x1 + x2 - x3;
  final dy1 = y1 - y2, dy2 = y3 - y2, dy3 = y0 - y1 + y2 - y3;
  final den = dx1 * dy2 - dx2 * dy1;
  final g = den == 0 ? 0.0 : (dx3 * dy2 - dx2 * dy3) / den;
  final hh = den == 0 ? 0.0 : (dx1 * dy3 - dx3 * dy1) / den;
  final a = x1 - x0 + g * x1, b = x3 - x0 + hh * x3, c = x0;
  final d = y1 - y0 + g * y1, e = y3 - y0 + hh * y3, f = y0;
  // Column-major: x' = (a u + b v + c) / w, y' = (d u + e v + f) / w, w = g u + h v + 1.
  return Matrix4(a, d, 0, g, b, e, 0, hh, 0, 0, 1, 0, c, f, 0, 1);
}
