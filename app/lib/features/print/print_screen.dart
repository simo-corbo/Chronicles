import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_renderer.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';

/// Printing, as drawn on the "Stampa" board: the printer lit on a dark stage, then the
/// state, a millimetre ruler filling in cobalt and a single command. Opening the
/// screen starts the job: there is no intermediate preview step.
class PrintScreen extends ConsumerStatefulWidget {
  const PrintScreen({super.key, this.source});

  /// What to print; the morning edition by default.
  final FutureProvider<RenderedEdition>? source;

  @override
  ConsumerState<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends ConsumerState<PrintScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  FutureProvider<RenderedEdition> get _source => widget.source ?? renderedEditionProvider;

  Future<void> _start() async {
    final controller = ref.read(printControllerProvider.notifier)..reset();
    try {
      final edition = await ref.read(_source.future);
      if (mounted) await controller.print(edition.bitmap);
    } on Object catch (e) {
      controller.fail(e);
    }
  }

  void _leave() {
    ref.read(printControllerProvider.notifier).stop();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final status = ref.watch(printControllerProvider);
    final printer = ref.watch(printersProvider).current;
    final totalMm = ref.watch(_source).whenOrNull(data: (e) => e.lengthMm.round());
    final day = DateTime.now();
    final number = day.difference(DateTime(day.year)).inDays + 1;

    final sending = status is PrintSending;
    final progress = switch (status) {
      PrintSending(:final progress) => progress,
      PrintDone() => 1.0,
      _ => 0.0,
    };
    final (kicker, kickerColor, dot) = switch (status) {
      PrintIdle() => (l.preparingKicker, p.inkSoft, false),
      PrintSending() => (l.printingKicker, p.crimson, true),
      PrintDone() => (l.doneKicker, p.ink, false),
      PrintStopped() => (l.stoppedKicker, p.crimson, false),
      PrintFailed() => (l.failedKicker, p.crimson, false),
    };
    final title = switch (status) {
      PrintIdle() => l.preparingTitle,
      PrintSending() => l.printing,
      PrintDone() => l.printDone,
      PrintStopped() => l.printStopped,
      PrintFailed() => l.printFailed,
    };
    final remaining = status is PrintSending ? status.remaining : null;
    final doneMm = ((totalMm ?? 0) * progress).round();
    final note = switch (status) {
      PrintFailed() => l.printerConnectionFailed,
      PrintDone() => l.tearHint,
      _ => l.keepOpen,
    };
    const onStage = Color(0xFFD9D2C4);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: !sending,
        child: Scaffold(
          body: LayoutBuilder(builder: (context, box) {
            final insets = MediaQuery.paddingOf(context);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // The stage: the printer in full tone on dark, with the folio over it.
              SizedBox(
                height: (box.maxHeight * 0.6).clamp(0.0, box.maxHeight - 360),
                child: Stack(fit: StackFit.expand, children: [
                  const ColoredBox(color: Color(0xFF121110)),
                  Image.asset('assets/images/printer_stage.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.4),
                      semanticLabel: 'La stampante mentre lo scontrino esce'),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment(0, -0.45), colors: [Color(0xC0121110), Color(0x00121110)]),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    top: insets.top + 10,
                    child: Container(
                      height: 30,
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x73D9D2C4)))),
                      child: Row(children: [
                        if (!sending)
                          Semantics(
                            button: true,
                            label: l.backToToday,
                            child: GestureDetector(
                              onTap: _leave,
                              behavior: HitTestBehavior.opaque,
                              child: const SizedBox(width: 26, height: 30, child: Icon(Icons.chevron_left, size: 18, color: onStage)),
                            ),
                          ),
                        Text('N. $number', style: TextStyles.kicker(p, size: 10.5, color: onStage)),
                        const Spacer(),
                        Text((printer?.name ?? l.noPrinter).toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: onStage)),
                      ]),
                    ),
                  ),
                ]),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(18, 18, 18, insets.bottom + 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      if (dot) ...[
                        _Pulse(color: kickerColor),
                        const SizedBox(width: 8),
                      ],
                      Text(kicker.toUpperCase(), style: TextStyles.kicker(p, color: kickerColor)),
                    ]),
                    const SizedBox(height: 4),
                    Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                      Expanded(child: Text(title, style: TextStyles.headline(p, size: 38))),
                      if (remaining != null) Text(l.aboutSeconds(remaining.inSeconds + 1), style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                    ]),
                    const SizedBox(height: 18),
                    _Ruler(progress: progress, totalMm: totalMm ?? 0),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(children: [
                        if (totalMm != null && status is! PrintFailed) ...[
                          TextSpan(text: '$doneMm', style: TextStyles.title(p, size: 26)),
                          TextSpan(text: '  ${l.ofMm(totalMm)} · ', style: TextStyles.body(p, size: 14)),
                        ],
                        TextSpan(text: note, style: TextStyles.body(p, size: 14, color: status is PrintFailed ? p.crimson : p.ink)),
                      ]),
                    ),
                    const Spacer(),
                    switch (status) {
                      PrintIdle() || PrintSending() => OutlinedButton(onPressed: _leave, child: Text(l.stopPrint.toUpperCase())),
                      PrintStopped() || PrintFailed() => Row(children: [
                          OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 18)), onPressed: _leave, child: Text(l.backToToday.toUpperCase())),
                          const SizedBox(width: 10),
                          Expanded(child: FilledButton(onPressed: _start, child: Text(l.retry.toUpperCase()))),
                        ]),
                      PrintDone() => FilledButton(onPressed: _leave, child: Text(l.backToToday.toUpperCase())),
                    },
                  ]),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}

/// The "in stampa" dot, breathing slowly while the head is working.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.color});
  final Color color;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 0.35, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: Container(width: 7, height: 7, decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle)),
      );
}

/// Paper printed so far, as a millimetre ruler: minor ticks every 10 mm, major every 50.
class _Ruler extends StatelessWidget {
  const _Ruler({required this.progress, required this.totalMm});
  final double progress;
  final int totalMm;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final scaleMm = totalMm <= 0 ? 200 : ((totalMm + 49) ~/ 50) * 50;
    return Semantics(
      label: l.ofMm(totalMm),
      value: '${(progress * totalMm).round()} mm',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 22,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: totalMm <= 0 ? 0 : progress * totalMm / scaleMm),
            duration: const Duration(milliseconds: 250),
            builder: (_, fill, _) => CustomPaint(painter: _RulerPainter(fill, scaleMm, p.ink, p.cobalt), size: Size.infinite),
          ),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (var mm = 0; mm <= scaleMm; mm += 50)
            Text(mm == scaleMm ? '$mm mm' : '$mm', style: TextStyles.kicker(p, size: 9).copyWith(letterSpacing: 0.9)),
        ]),
      ]),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.fill, this.scaleMm, this.ink, this.cobalt);
  final double fill;
  final int scaleMm;
  final Color ink;
  final Color cobalt;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = ink;
    for (var mm = 0; mm <= scaleMm; mm += 10) {
      final x = (size.width - 1.5) * mm / scaleMm;
      final major = mm % 50 == 0;
      canvas.drawRect(Rect.fromLTWH(x, size.height - (major ? 14 : 8), major ? 1.5 : 1, major ? 14 : 8), line);
    }
    canvas.drawRect(Rect.fromLTWH(0, size.height - 1.5, size.width, 1.5), line);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * fill, size.height), Paint()
      ..color = cobalt
      ..blendMode = BlendMode.multiply);
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.fill != fill || old.scaleMm != scaleMm || old.cobalt != cobalt;
}
