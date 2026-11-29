import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// The printer, rendered in Blender as two frame sequences (tools/blender/animate.py):
/// `turn_XX` — the printer turning by a few degrees, scrubbed by the phone's tilt or a
/// horizontal drag, swaying slowly on its own when left alone;
/// `print_XX` — the paper coming out, driven by the real print progress.
/// The middle turn frame and the first print frame share the same angle, so the
/// printer turns to face the viewer before printing and the switch is seamless.
class PrinterStage extends StatefulWidget {
  const PrinterStage({super.key, this.progress, this.interactive = true});

  /// Paper out so far, 0..1; null while not printing.
  final double? progress;
  final bool interactive;

  /// Where the tilt comes from: the accelerometer's x axis. Tests replace it.
  static Stream<double> Function() tiltSource =
      () => accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).map((e) => e.x);

  static const turnFrames = 25;
  static const printFrames = 40;
  static String turnAsset(int i) => 'assets/printer/turn_${i.toString().padLeft(2, '0')}.webp';
  static String printAsset(int i) => 'assets/printer/print_${i.toString().padLeft(2, '0')}.webp';

  /// Decodes every frame ahead of time: switching frames must never flash.
  static Future<void> precache(BuildContext context) => Future.wait([
        for (var i = 0; i < turnFrames; i++) precacheImage(AssetImage(turnAsset(i)), context),
        for (var i = 0; i < printFrames; i++) precacheImage(AssetImage(printAsset(i)), context),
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
      PrinterStage.precache(context);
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
    // Print frames only once the printer faces the viewer.
    final showPrint = progress != null && _turn.abs() < 0.04;
    final asset = showPrint
        ? PrinterStage.printAsset((progress.clamp(0.0, 1.0) * (PrinterStage.printFrames - 1)).round())
        : PrinterStage.turnAsset(((_turn + 1) / 2 * (PrinterStage.turnFrames - 1)).round());

    // The render's shadow reaches the frame edges: a radial fade hides the rectangle.
    final image = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => const RadialGradient(
        center: Alignment(0, 0.35),
        radius: 0.72,
        colors: [Colors.white, Colors.white, Colors.transparent],
        stops: [0, 0.62, 1],
      ).createShader(r),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0, 0.8, 1],
        ).createShader(r),
        child: Image.asset(asset, fit: BoxFit.contain, alignment: Alignment.bottomCenter, gaplessPlayback: true, excludeFromSemantics: true),
      ),
    );
    // At rest the camera is closer; it pulls back when the paper starts to come out.
    final framed = AnimatedScale(
      scale: progress == null ? 1.22 : 1.0,
      alignment: const Alignment(0, 0.75),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
      child: image,
    );
    if (!widget.interactive) return framed;
    return GestureDetector(
      onHorizontalDragUpdate: (d) {
        _lastInput = _elapsed;
        _drag = (_drag + d.delta.dx / 160).clamp(-1.0, 1.0);
      },
      onHorizontalDragEnd: (_) => _drag = 0,
      child: Semantics(image: true, label: 'Stampante', child: framed),
    );
  }
}
