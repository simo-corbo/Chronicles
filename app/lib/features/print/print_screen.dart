import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_renderer.dart';
import '../../receipt/raster.dart';
import '../../state/edition_state.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';

/// The print screen: exact 1-bit preview of what comes out, its length, what was
/// shortened to fit, the printer in use, and print / stop with progress.
class PrintScreen extends ConsumerWidget {
  const PrintScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final rendered = ref.watch(renderedEditionProvider);
    final status = ref.watch(printControllerProvider);
    final printer = ref.watch(printersProvider).current;

    final title = switch (status) {
      PrintSending() => l.printing,
      PrintDone() => l.printDone,
      PrintStopped() => l.printStopped,
      _ => l.printTitle,
    };

    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: PageTitle(
              title,
              folioLeft: TextButton.icon(
                onPressed: status is PrintSending ? null : () => Navigator.of(context).maybePop(),
                icon: Icon(Icons.chevron_left, color: p.ink, size: 18),
                label: Text(l.tabToday.toUpperCase(), style: TextStyles.kicker(p, color: p.ink)),
              ),
              folioRight: Row(mainAxisSize: MainAxisSize.min, children: [
                if (status is PrintSending) ...[
                  Container(width: 7, height: 7, decoration: BoxDecoration(color: p.crimson, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                ],
                Text((printer?.name ?? l.noPrinter).toUpperCase(), style: TextStyles.kicker(p)),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ColoredBox(
              color: p.desk,
              child: rendered.when(
                loading: () => Center(child: Text(l.preparing, style: TextStyles.body(p, color: p.inkSoft))),
                error: (e, _) => Center(child: Text(l.printFailed, style: TextStyles.body(p, color: p.crimson))),
                data: (edition) => _Preview(edition: edition),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: rendered.maybeWhen(
              data: (edition) => _Controls(edition: edition, status: status, hasPrinter: printer != null),
              orElse: () => const SizedBox(height: 120),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Preview extends StatefulWidget {
  const _Preview({required this.edition});
  final RenderedEdition edition;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_Preview old) {
    super.didUpdateWidget(old);
    if (old.edition != widget.edition) _load();
  }

  Future<void> _load() async {
    final image = await monoToImage(widget.edition.bitmap);
    if (!mounted) return image.dispose();
    setState(() {
      _image?.dispose();
      _image = image;
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image == null) return const SizedBox.expand();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, box) {
      // Whole screen pixels per printer dot: with a fractional scale some dots come out
      // wider than others and the edges look ragged. 3 px per dot on a 3x phone.
      final factor = ((box.maxWidth - 16) * dpr / image.width).floorToDouble().clamp(1.0, 8.0);
      final width = image.width * factor / dpr;
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 2, offset: const Offset(0, 1)),
              BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 16, offset: const Offset(0, 8)),
            ]),
            child: Semantics(
              image: true,
              label: 'Anteprima dello scontrino',
              child: RawImage(image: image, width: width, height: width * image.height / image.width, filterQuality: FilterQuality.none),
            ),
          ),
        ),
      );
    });
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.edition, required this.status, required this.hasPrinter});
  final RenderedEdition edition;
  final PrintStatus status;
  final bool hasPrinter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final controller = ref.read(printControllerProvider.notifier);
    final maxMm = ref.watch(editionLayoutProvider).maxLengthMm;
    final total = edition.lengthMm.round();

    final note = !edition.fits
        ? l.tooLong(maxMm)
        : edition.reductions.isEmpty
            ? ''
            : '${l.reducedTo(maxMm)}: ${{for (final r in edition.reductions) r.blockId: r}.values.map((r) => r.removed ? l.blockRemoved(l.blockName(r.blockId)) : l.blockShortened(l.blockName(r.blockId))).join(' · ')}';

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text(status is PrintSending ? '${((status as PrintSending).progress * total).round()}' : '$total', style: TextStyles.title(p, size: 30)),
        const SizedBox(width: 6),
        Text(status is PrintSending ? l.progressMm(((status as PrintSending).progress * total).round(), total).replaceFirst(RegExp(r'^\d+ '), '') : 'mm ${l.lengthLimit(maxMm)}',
            style: TextStyles.body(p, size: 14)),
      ]),
      if (note.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(note, style: TextStyles.body(p, size: 12.5, color: edition.fits ? p.inkSoft : p.crimson)),
      ],
      const SizedBox(height: 12),
      if (status is PrintSending) _Ruler(progress: (status as PrintSending).progress, totalMm: total) else const Rule(),
      const SizedBox(height: 12),
      if (status is PrintSending)
        OutlinedButton(onPressed: controller.stop, child: Text(l.stopPrint.toUpperCase()))
      else if (!hasPrinter)
        OutlinedButton(onPressed: null, child: Text(l.addPrinter.toUpperCase()))
      else
        FilledButton(
          onPressed: () => controller.print(edition.bitmap),
          child: Text((status is PrintDone || status is PrintStopped ? l.printAgain : l.printTitle).toUpperCase()),
        ),
    ]);
  }
}

/// Progress as a millimetre ruler, filled in cobalt.
class _Ruler extends StatelessWidget {
  const _Ruler({required this.progress, required this.totalMm});
  final double progress;
  final int totalMm;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      value: '${(progress * 100).round()}%',
      child: SizedBox(height: 22, child: CustomPaint(painter: _RulerPainter(progress, totalMm, p.ink, p.cobalt), size: Size.infinite)),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.progress, this.totalMm, this.ink, this.fill);
  final double progress;
  final int totalMm;
  final Color ink;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * progress, size.height), Paint()..color = fill);
    final line = Paint()
      ..color = ink
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), line..strokeWidth = 1.5);
    if (totalMm <= 0) return;
    for (var mm = 0; mm <= totalMm; mm += 10) {
      final x = size.width * mm / totalMm;
      final tall = mm % 50 == 0;
      canvas.drawLine(Offset(x, size.height), Offset(x, size.height - (tall ? 14 : 8)), line..strokeWidth = tall ? 1.5 : 1);
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.progress != progress || old.totalMm != totalMm;
}
