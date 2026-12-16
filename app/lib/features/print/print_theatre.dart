import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/halftone.dart';
import '../../core/ui/settings_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_renderer.dart';
import '../../printing/document_printer.dart';
import '../../receipt/raster.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';
import '../settings/printers_sheet.dart';

/// Prints [source]: asks which printer when there is more than one, then the whole
/// screen becomes the printer and the paper coming out of it. No preview: what is on
/// the paper is decided in the settings.
Future<void> printWithTheatre(BuildContext context, WidgetRef ref, FutureProvider<RenderedEdition> source, {int copies = 1}) async {
  if (!await choosePrinter(context, ref) || !context.mounted) return;
  HapticFeedback.mediumImpact();
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, _, _) => PrintTheatre(source: source, copies: copies),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: child,
      ),
    ),
  );
}

/// Starts printing [source] on the selected printer.
Future<void> startPrint(WidgetRef ref, FutureProvider<RenderedEdition> source, {int copies = 1}) async {
  final controller = ref.read(printControllerProvider.notifier)..reset();
  try {
    final edition = await ref.read(source.future);
    await controller.print(edition.bitmap, copies: copies);
  } on Object catch (e) {
    controller.fail(e);
  }
}

/// The printer to use: none set up opens the printers; one is used directly; with more
/// the person picks one, and it stays the current printer.
Future<bool> choosePrinter(BuildContext context, WidgetRef ref) async {
  final state = ref.read(printersProvider);
  if (state.printers.isEmpty) {
    await showSheet<void>(context, const PrintersSheet());
    return false;
  }
  if (state.printers.length == 1) return true;
  final index = await showSheet<int>(context, const _PrinterChoice());
  if (index == null) return false;
  ref.read(printersProvider.notifier).select(index);
  return true;
}

String printerKindName(AppLocalizations l, PrinterKind kind) => switch (kind) {
  PrinterKind.receipt => l.kindReceipt,
  PrinterKind.pocket => l.kindPocket,
  PrinterKind.label => l.kindLabel,
  PrinterKind.office => l.kindOffice,
  PrinterKind.pdf => l.kindPdf,
};

class _PrinterChoice extends ConsumerWidget {
  const _PrinterChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(printersProvider);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(l.whichPrinter, style: TextStyles.headline(p, size: 30)),
        const SizedBox(height: 14),
        Container(height: 2, color: p.ink),
        for (final (i, printer) in state.printers.indexed)
          InkWell(
            key: ValueKey('choose-printer-$i'),
            onTap: () => Navigator.of(context).pop(i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.ruleSoft)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 44,
                    child: FittedBox(
                      child: SizedBox(width: 120, height: 96, child: PrinterArt(kind: printer.kind, progress: 0)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(printer.name, style: TextStyles.title(p, size: 19)),
                        Text('${printerKindName(l, printer.kind)} · ${printer.address.label}', style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                      ],
                    ),
                  ),
                  if (i == state.selected)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: p.crimson, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The print, full screen: the printer of the chosen kind and the real paper coming
/// out with the progress of the job, then "Buona lettura".
class PrintTheatre extends ConsumerStatefulWidget {
  const PrintTheatre({super.key, required this.source, this.copies = 1});
  final FutureProvider<RenderedEdition> source;

  /// Thermal printers print the paper this many times in a row.
  final int copies;

  @override
  ConsumerState<PrintTheatre> createState() => _PrintTheatreState();
}

class _PrintTheatreState extends ConsumerState<PrintTheatre> {
  ui.Image? _paper;
  double? _lengthMm;

  /// Pages of a page job (office printer, PDF), once laid out.
  int? _pages;
  var _lastCm = 0;

  static const _night = Color(0xFF0D0C09), _light = Color(0xFFF4F1EA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    _lastCm = 0;
    final setup = ref.read(printersProvider).current;
    if (setup != null && !setup.kind.thermal) return _startPages(setup);
    try {
      final edition = await ref.read(widget.source.future);
      final image = await monoToImage(edition.bitmap);
      if (!mounted) return;
      setState(() {
        _paper = image;
        _lengthMm = edition.lengthMm;
      });
    } on Object {
      // The job itself reports the failure.
    }
    if (mounted) await startPrint(ref, widget.source, copies: widget.copies);
  }

  /// Office printers and PDF get pages: today's paper as a newspaper page in A4, or a
  /// quick print centred on its page.
  Future<void> _startPages(PrinterSetup setup) async {
    final container = ProviderScope.containerOf(context);
    final edition = widget.source == renderedEditionProvider;
    final now = DateTime.now();
    final name = 'chronicles-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    ref.read(printControllerProvider.notifier).reset();
    await ref.read(printControllerProvider.notifier).printPages((progress) async {
      progress(0.04);
      final pages = edition ? await renderNewspaperPages(container) : await slicePages(await monoToImage((await ref.read(widget.source.future)).bitmap));
      if (mounted) {
        setState(() {
          _paper?.dispose();
          _paper = pages.first.clone();
          _pages = pages.length;
        });
      }
      progress(0.3);
      final pdf = await pagesToPdf(pages);
      for (final page in pages) {
        page.dispose();
      }
      progress(0.45);
      // The system takes the file at its own pace: the sheet keeps moving meanwhile.
      var p = 0.45;
      final pace = Timer.periodic(const Duration(milliseconds: 120), (_) => progress(p = math.min(0.96, p + 0.015)));
      try {
        await sendDocument(setup.address, pdf, name: name);
      } finally {
        pace.cancel();
      }
    });
  }

  void _close() {
    final controller = ref.read(printControllerProvider.notifier);
    if (controller.busy) controller.stop();
    controller.reset();
    // pop, not maybePop: the PopScope below routes system back gestures here.
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _paper?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final status = ref.watch(printControllerProvider);
    final kind = ref.watch(printersProvider).current?.kind ?? PrinterKind.receipt;
    final progress = switch (status) {
      PrintSending(:final progress) => progress,
      PrintDone() => 1.0,
      _ => 0.0,
    };
    final done = status is PrintDone;
    final failed = status is PrintFailed || status is PrintStopped;
    final totalCm = _lengthMm == null ? null : _lengthMm! / 10;
    final pages = _pages;
    String cm(double v) => '${v.toStringAsFixed(v < 10 ? 1 : 0).replaceAll('.', l.localeName == 'it' ? ',' : '.')} cm';

    ref.listen(printControllerProvider, (_, next) {
      if (next is PrintSending && totalCm != null) {
        final c = (next.progress * totalCm).floor();
        if (c > _lastCm) {
          _lastCm = c;
          HapticFeedback.selectionClick();
        }
      } else if (next is PrintDone) {
        HapticFeedback.heavyImpact();
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: _night,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 150,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  child: done
                      ? FittedBox(
                          key: const ValueKey('done'),
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l.enjoyReading,
                                textAlign: TextAlign.center,
                                style: TextStyles.headline(p, size: 44, color: _light),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                kind == PrinterKind.pdf ? l.pdfSaved : l.putThePhoneDown,
                                textAlign: TextAlign.center,
                                style: TextStyles.italic(p, size: 16, color: _light.withValues(alpha: 0.7)),
                              ),
                            ],
                          ),
                        )
                      : Center(
                          key: const ValueKey('printing'),
                          child: Text((ref.watch(printersProvider).current?.name ?? '').toUpperCase(), style: TextStyles.kicker(p, size: 11, color: _light.withValues(alpha: 0.55))),
                        ),
                ),
              ),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: Duration(milliseconds: done ? 500 : 900),
                  curve: Curves.linear,
                  builder: (_, v, _) => PrinterArt(kind: kind, progress: v, paper: _paper),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                child: Column(
                  children: [
                    Text(
                      failed
                          ? (status is PrintFailed ? l.printFailedShort : l.printStoppedShort)
                          : !kind.thermal
                              ? (pages == null ? '…' : l.pagesCount(pages))
                              : (totalCm == null ? '' : cm(done ? totalCm : progress * totalCm)),
                      textAlign: TextAlign.center,
                      style: failed ? TextStyles.body(p, size: 15, color: const Color(0xFFE8765F)) : TextStyles.headline(p, size: 52, color: _light),
                    ),
                    if (!failed && kind.thermal) Text(done ? l.printedCaption : l.printingCaption(totalCm == null ? '' : cm(totalCm)), style: TextStyles.body(p, size: 13.5, color: _light.withValues(alpha: 0.75))),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        if (failed)
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size(150, 48)),
                            onPressed: () {
                              ref.read(printControllerProvider.notifier).reset();
                              _start();
                            },
                            child: Text(l.retryPrint),
                          ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _light,
                            side: BorderSide(color: _light.withValues(alpha: 0.5), width: 1.5),
                            minimumSize: const Size(150, 48),
                          ),
                          onPressed: status is PrintSending ? () => ref.read(printControllerProvider.notifier).stop() : _close,
                          child: Text(status is PrintSending ? l.stop : (done ? l.done : l.close)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _ink = Color(0xFF17150F);
const _sheet = Color(0xFFFBFAF6);
const _body = Color(0xFFEDE8DC);
const _red = Color(0xFFC8321C);

BoxDecoration _shell({Color color = _body, double radius = 18}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: _ink, width: 2),
  boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 40, spreadRadius: -10, offset: Offset(0, 24))],
);

/// A printer of [kind] drawn in ink, with the paper out by [progress] (0–1). Thermal
/// printers feed the receipt up out of the slot, first line first; the office printer
/// slides a page out of its front; a PDF is a page drawn line by line, then stamped.
class PrinterArt extends StatelessWidget {
  const PrinterArt({super.key, required this.kind, required this.progress, this.paper});
  final PrinterKind kind;
  final double progress;

  /// The receipt as printed, black on white; a plain sheet when null.
  final ui.Image? paper;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return ClipRect(
        child: SizedBox(
          width: w,
          height: h,
          child: switch (kind) {
            PrinterKind.receipt || PrinterKind.pocket || PrinterKind.label => _thermal(w, h),
            PrinterKind.office => _office(w, h),
            PrinterKind.pdf => _pdf(w, h),
          },
        ),
      );
    },
  );

  /// The receipt strip: [width] wide, its top [shown] pixels out of the slot.
  Widget _strip(double width, double shown, {bool labels = false}) {
    final image = paper;
    final total = image == null ? shown : width * image.height / image.width;
    return SizedBox(
      width: width,
      height: shown,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: math.max(total, shown),
          child: SizedBox(
            width: width,
            height: math.max(total, shown),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: _sheet,
                boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 6))],
              ),
              child: Stack(
                children: [
                  if (image != null)
                    Positioned.fill(
                      child: RawImage(image: image, fit: BoxFit.fitWidth, alignment: Alignment.topCenter, color: _sheet, colorBlendMode: BlendMode.multiply, filterQuality: FilterQuality.medium),
                    ),
                  if (labels) Positioned.fill(child: CustomPaint(painter: _LabelGaps(width * 0.62))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _thermal(double w, double h) {
    final pocket = kind == PrinterKind.pocket, label = kind == PrinterKind.label;
    final bodyW = math.min(w * (pocket ? 0.5 : 0.78), pocket ? 200.0 : 340.0);
    final bodyH = bodyW * (pocket ? 0.92 : 0.56);
    final paperW = bodyW * (pocket ? 0.66 : (label ? 0.6 : 0.74));
    final slotY = h - bodyH - 8 + bodyH * (pocket ? 0.22 : 0.2);
    final image = paper;
    final total = image == null ? slotY * 0.8 : paperW * image.height / image.width;
    final shown = total * progress;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: (w - bodyW) / 2,
          top: slotY - bodyH * (pocket ? 0.22 : 0.2),
          width: bodyW,
          height: bodyH,
          child: pocket ? _PocketBody(slotWidth: paperW) : _ReceiptBody(slotWidth: paperW, label: label),
        ),
        // The paper rises out of the slot, over the lid.
        Positioned(
          left: (w - paperW) / 2,
          top: slotY - shown,
          child: _strip(paperW, shown, labels: label),
        ),
      ],
    );
  }

  Widget _office(double w, double h) {
    final bodyW = math.min(w * 0.86, 420.0), bodyH = bodyW * 0.46;
    final top = h * 0.08;
    final slotY = top + bodyH * 0.62;
    final pageW = bodyW * 0.62, pageH = pageW * 1.414;
    final shown = (h - slotY - 6).clamp(0.0, pageH) * progress;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: (w - bodyW) / 2,
          top: top,
          width: bodyW,
          height: bodyH,
          child: _OfficeBody(slotWidth: pageW * 1.08),
        ),
        // The page slides out of the front slot, towards the desk.
        Positioned(
          left: (w - pageW) / 2,
          top: slotY,
          width: pageW,
          height: shown,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              minHeight: 0,
              maxHeight: pageH,
              child: SizedBox(
                width: pageW,
                height: pageH,
                child: _Page(paper: paper),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pdf(double w, double h) {
    final pageW = math.min(w * 0.62, 300.0), pageH = pageW * 1.414;
    final top = math.max(0.0, (h - pageH) / 2);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: (w - pageW) / 2,
          top: top,
          width: pageW,
          height: pageH,
          child: Stack(
            children: [
              // The page is drawn top to bottom as the file is written.
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    color: _sheet,
                    boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14))],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: pageH * progress,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    maxHeight: pageH,
                    child: SizedBox(
                      height: pageH,
                      child: _Page(paper: paper),
                    ),
                  ),
                ),
              ),
              // The stamp, once written.
              Positioned(
                right: 16,
                bottom: 18,
                child: AnimatedScale(
                  scale: progress >= 1 ? 1 : 2.4,
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  child: AnimatedOpacity(
                    opacity: progress >= 1 ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Transform.rotate(
                      angle: -0.18,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: _red, width: 3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'PDF',
                          style: TextStyle(fontFamily: Fonts.ui, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 3, color: _red),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// An A4 page: the paper when given, otherwise columns of grey lines.
class _Page extends StatelessWidget {
  const _Page({this.paper});
  final ui.Image? paper;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: _sheet,
      boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 8))],
    ),
    child: paper != null ? RawImage(image: paper, fit: BoxFit.contain, alignment: Alignment.topCenter, color: _sheet, colorBlendMode: BlendMode.multiply) : CustomPaint(painter: _Columns()),
  );
}

class _Columns extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final m = size.width * 0.07;
    canvas.drawRect(Rect.fromLTWH(m, m, size.width - 2 * m, size.height * 0.05), Paint()..color = _ink);
    final colW = (size.width - 2 * m - 2 * 8) / 3;
    final line = Paint()..color = const Color(0x6617150F);
    for (var c = 0; c < 3; c++) {
      final x = m + c * (colW + 8);
      for (var y = m + size.height * 0.1; y < size.height - m; y += 7) {
        canvas.drawRect(Rect.fromLTWH(x, y, colW * (((y * 7 + c * 13) % 10) < 1 ? 0.6 : 1), 2.5), line);
      }
    }
  }

  @override
  bool shouldRepaint(_Columns old) => false;
}

/// The gaps between labels on their backing.
class _LabelGaps extends CustomPainter {
  _LabelGaps(this.pitch);
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    final backing = Paint()..color = const Color(0xFFE2D9C2);
    for (var y = pitch; y < size.height; y += pitch) {
      canvas.drawRect(Rect.fromLTWH(0, y - 3, size.width, 6), backing);
    }
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, 4, size.height), backing)
      ..drawRect(Rect.fromLTWH(size.width - 4, 0, 4, size.height), backing);
  }

  @override
  bool shouldRepaint(_LabelGaps old) => old.pitch != pitch;
}

/// A counter receipt printer: a lid with the slot and its serrated tear bar, a status
/// light and the feed button. The label printer has a window on its roll.
class _ReceiptBody extends StatelessWidget {
  const _ReceiptBody({required this.slotWidth, this.label = false});
  final double slotWidth;
  final bool label;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Container(
        decoration: _shell(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The lid, darker, with the slot near its front edge.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: h * 0.46,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFDCD5C5),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  border: const Border(bottom: BorderSide(color: _ink, width: 2)),
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE6E0D3), Color(0xFFD3CBB9)]),
                ),
              ),
            ),
            // The slot and its tear bar.
            Positioned(
              left: (w - slotWidth * 1.06) / 2,
              top: h * 0.2 - 4,
              width: slotWidth * 1.06,
              height: 8,
              child: Container(
                decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            Positioned(
              left: (w - slotWidth * 1.1) / 2,
              top: h * 0.2 + 4,
              width: slotWidth * 1.1,
              height: 7,
              child: CustomPaint(painter: _Serration()),
            ),
            if (label)
              Positioned(
                right: w * 0.08,
                top: h * 0.56,
                width: w * 0.3,
                height: h * 0.32,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2822),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _ink, width: 2),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _sheet,
                      border: Border.all(color: _ink, width: 1.5),
                    ),
                    child: Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: _ink),
                      ),
                    ),
                  ),
                ),
              ),
            // Status light and feed button.
            Positioned(
              left: w * 0.08,
              bottom: h * 0.18,
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3FA66B),
                      shape: BoxShape.circle,
                      border: Border.all(color: _ink, width: 1.2),
                      boxShadow: const [BoxShadow(color: Color(0xAA3FA66B), blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 26,
                    height: 14,
                    decoration: BoxDecoration(
                      color: _sheet,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: _ink, width: 1.6),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: label ? w * 0.44 : w * 0.08,
              bottom: h * 0.16,
              child: const Text(
                'CHRONICLES',
                style: TextStyle(fontFamily: Fonts.ui, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 2.4, color: Color(0x9917150F)),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// A small portable printer: a rounded body in red, the slot on top, a power key.
class _PocketBody extends StatelessWidget {
  const _PocketBody({required this.slotWidth});
  final double slotWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Container(
        decoration: _shell(color: _red, radius: w * 0.22),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(w * 0.22),
                child: Opacity(opacity: 0.18, child: Halftone(pitch: 5, density: (x, y, a) => 0.5 * (x + y) / 2)),
              ),
            ),
            Positioned(
              left: (w - slotWidth * 1.08) / 2,
              top: h * 0.22 - 4,
              width: slotWidth * 1.08,
              height: 8,
              child: Container(
                decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            // The face: a round window and the power key.
            Positioned(
              left: w * 0.3,
              right: w * 0.3,
              top: h * 0.42,
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _sheet,
                    border: Border.all(color: _ink, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: w * 0.12,
                    height: w * 0.12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _ink, width: 2.4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// An office printer: a wide box, the control panel, the front slot and its tray.
class _OfficeBody extends StatelessWidget {
  const _OfficeBody({required this.slotWidth});
  final double slotWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Container(
        decoration: _shell(color: const Color(0xFFE4E1DA), radius: 10),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Top: the scanner lid.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: h * 0.3,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFD2CEC5),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                  border: Border(bottom: BorderSide(color: _ink, width: 2)),
                ),
              ),
            ),
            // Control panel: a small screen and three keys.
            Positioned(
              right: w * 0.06,
              top: h * 0.36,
              child: Row(
                children: [
                  Container(
                    width: w * 0.16,
                    height: h * 0.12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B3A33),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: _ink, width: 1.6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  for (final c in const [Color(0xFF3FA66B), _sheet, _sheet])
                    Container(
                      width: 11,
                      height: 11,
                      margin: const EdgeInsets.only(left: 5),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: _ink, width: 1.4),
                      ),
                    ),
                ],
              ),
            ),
            // The front slot the page comes out of.
            Positioned(
              left: (w - slotWidth) / 2,
              top: h * 0.62 - 5,
              width: slotWidth,
              height: 10,
              child: Container(
                decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            // Paper drawer.
            Positioned(
              left: w * 0.12,
              right: w * 0.12,
              bottom: h * 0.08,
              height: h * 0.14,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: _ink, width: 1.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.center,
                child: Container(width: w * 0.16, height: 4, color: _ink),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Serration extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, 0);
    const tooth = 7.0;
    for (var x = 0.0; x < size.width; x += tooth) {
      path
        ..lineTo(x + tooth / 2, size.height)
        ..lineTo(math.min(x + tooth, size.width), 0);
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = const Color(0xFF8E8778))
      ..drawPath(
        path,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
  }

  @override
  bool shouldRepaint(_Serration old) => false;
}
