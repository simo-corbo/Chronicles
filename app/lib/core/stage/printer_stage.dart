import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// A model rendered in Blender as two frame sequences:
/// `turn_XX` — turning by a few degrees, scrubbed by the phone's tilt or a horizontal
/// drag, swaying slowly on its own when left alone;
/// an action sequence driven by progress (the paper coming out, the newspaper opening).
/// The middle turn frame and the first action frame share the same angle, so the
/// model turns to face the viewer before the action and the switch is seamless.
class StageModel {
  const StageModel({required this.folder, required this.action, required this.actionFrames, this.turnFrames = 25, this.restScale = 1.22, this.actionScale = 1.0, this.anchor = const Alignment(0, 0.75), this.label = ''});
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

  String turnAsset(int i) => '$folder/turn_${i.toString().padLeft(2, '0')}.webp';
  String actionAsset(int i) => '$folder/${action}_${i.toString().padLeft(2, '0')}.webp';

  /// tools/blender/newspaper.py — the home.
  static const newspaper = StageModel(folder: 'assets/newspaper', action: 'open', actionFrames: 30, restScale: 1.72, actionScale: 1.22, anchor: Alignment.center, label: 'Il giornale del mattino');

  /// tools/blender/animate.py — the print sheet.
  static const printer = StageModel(folder: 'assets/printer', action: 'print', actionFrames: 40, label: 'Stampante');
}

class PrinterStage extends StatefulWidget {
  const PrinterStage({super.key, this.progress, this.interactive = true, this.dragToTurn = true, this.model = StageModel.printer});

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
        child: Image.asset(asset, fit: BoxFit.contain, alignment: m.anchor == Alignment.center ? Alignment.center : Alignment.bottomCenter, gaplessPlayback: true, excludeFromSemantics: true),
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
}
