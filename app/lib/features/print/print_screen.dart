import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_renderer.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';

/// Opens printing as a sheet over the current page (from Scrivi, Giochi, Edizione):
/// the page behind steps back, the printer prints [source].
Future<void> showPrintSheet(BuildContext context, FutureProvider<RenderedEdition> source) =>
    Navigator.of(context).push(CupertinoSheetRoute<void>(showDragHandle: true, scrollableBuilder: (_, _) => PrintSheet(source: source)));

/// Starts printing [source] on the selected printer.
Future<void> startPrint(WidgetRef ref, FutureProvider<RenderedEdition> source) async {
  final controller = ref.read(printControllerProvider.notifier)..reset();
  try {
    final edition = await ref.read(source.future);
    await controller.print(edition.bitmap);
  } on Object catch (e) {
    controller.fail(e);
  }
}

class PrintSheet extends ConsumerStatefulWidget {
  const PrintSheet({super.key, required this.source});
  final FutureProvider<RenderedEdition> source;

  @override
  ConsumerState<PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends ConsumerState<PrintSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => startPrint(ref, widget.source));
  }

  void _close() {
    ref.read(printControllerProvider.notifier).stop();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final status = ref.watch(printControllerProvider);
    final printer = ref.watch(printersProvider).current;
    final l = AppLocalizations.of(context);
    return Material(
      color: p.paper,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            PageHeader(title: printTitle(l, status), overline: printer?.name ?? l.noPrinter, onClose: _close),
            Expanded(child: _PaperFeed(progress: printProgress(status) ?? 0)),
            PrintPanel(source: widget.source, onDone: _close, onStart: () => startPrint(ref, widget.source)),
          ]),
        ),
      ),
    );
  }
}

/// Title for each print state.
String printTitle(AppLocalizations l, PrintStatus s) => switch (s) {
      PrintIdle() => l.printTitle,
      PrintSending() => l.printing,
      PrintDone() => l.printDone,
      PrintStopped() => l.printStopped,
      PrintFailed() => l.printFailed,
    };

/// Paper out for the stage: null when the printer is at rest.
double? printProgress(PrintStatus s) => switch (s) {
      PrintSending(:final progress) => progress,
      PrintDone() => 1.0,
      _ => null,
    };

/// The print command and its states: a button that becomes the progress bar while
/// printing, then the outcome. Shared by the home scene and the print sheet.
class PrintPanel extends ConsumerWidget {
  const PrintPanel({super.key, required this.source, required this.onStart, this.onDone, this.idleLabel, this.idleNote});
  final FutureProvider<RenderedEdition> source;
  final VoidCallback onStart;

  /// After a finished print; resets to idle when null.
  final VoidCallback? onDone;
  final String? idleLabel;
  final String? idleNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final status = ref.watch(printControllerProvider);
    final controller = ref.read(printControllerProvider.notifier);
    final total = ref.watch(source).whenOrNull(data: (e) => e.lengthMm.round());

    final note = switch (status) {
      PrintIdle() => idleNote ?? '',
      PrintSending(:final remaining) => remaining == null ? l.keepOpen : '${l.aboutSeconds(remaining.inSeconds + 1)} · ${l.keepOpen}',
      PrintDone() => l.printedHint,
      PrintStopped() => '',
      PrintFailed() => l.printerConnectionFailed,
    };

    final Widget main = switch (status) {
      PrintSending(:final progress) => _ProgressBar(progress: progress, total: total ?? 0, onStop: controller.stop),
      PrintDone() => FilledButton(onPressed: onDone ?? controller.reset, child: Text(l.done)),
      PrintStopped() || PrintFailed() => FilledButton(onPressed: onStart, child: Text(l.retry)),
      PrintIdle() => FilledButton(
          onPressed: onStart,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.print_outlined, size: 19),
            const SizedBox(width: 10),
            Flexible(child: Text(idleLabel ?? l.printTitle, overflow: TextOverflow.ellipsis)),
          ]),
        ),
    };

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        transitionBuilder: (child, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(a), child: child)),
        child: KeyedSubtree(key: ValueKey(status.runtimeType), child: main),
      ),
      SizedBox(
        height: 36,
        child: Center(
          child: Text(note,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyles.body(p, size: 12.5, color: status is PrintFailed ? p.crimson : p.inkSoft)),
        ),
      ),
    ]);
  }
}

/// The button turned into a bar: cobalt fills it as the paper comes out.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress, required this.total, required this.onStop});
  final double progress;
  final int total;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.printing,
      value: '${(progress * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 52,
          child: Stack(fit: StackFit.expand, children: [
            ColoredBox(color: p.tint),
            TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: const Duration(milliseconds: 220),
              builder: (_, v, _) => FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: v, child: ColoredBox(color: p.cobalt)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 18, right: 6),
              child: Row(children: [
                Expanded(
                  child: Text(l.printingProgress((progress * total).round(), total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.body(p, size: 15, color: progress > 0.45 ? Colors.white : p.ink).copyWith(fontWeight: FontWeight.w600)),
                ),
                TextButton(
                  onPressed: onStop,
                  style: TextButton.styleFrom(foregroundColor: progress > 0.93 ? Colors.white : p.ink, minimumSize: const Size(64, 40)),
                  child: Text(l.stop, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// A sheet of paper sliding into the slot as the receipt comes out of the printer.
class _PaperFeed extends StatelessWidget {
  const _PaperFeed({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final w = (box.maxWidth * 0.5).clamp(120.0, 200.0), h = w * 1.3, slot = box.maxHeight * 0.78;
        final top = slot - h - 10;
        return Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: slot,
            child: ClipRect(
              child: Stack(children: [
                Positioned(
                  left: (box.maxWidth - w) / 2,
                  top: top,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: const Duration(milliseconds: 700),
                    builder: (_, v, child) => Transform.translate(offset: Offset(0, v * (h + 20)), child: child),
                    child: Container(
                      width: w,
                      height: h,
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
                      decoration: const BoxDecoration(color: Color(0xFFFBFAF6), boxShadow: [BoxShadow(color: Color(0x3317150F), blurRadius: 24, spreadRadius: -8, offset: Offset(0, 14))]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (final f in const [0.7, 1.0, 0.9, 1.0, 0.6, 0.95, 0.8, 1.0, 0.5])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: f, child: Container(height: 4, color: const Color(0x8017150F))),
                          ),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          Positioned(
            left: box.maxWidth * 0.12,
            right: box.maxWidth * 0.12,
            top: slot - 6,
            child: Container(height: 12, decoration: BoxDecoration(color: const Color(0xFF0D0C09), borderRadius: BorderRadius.circular(6))),
          ),
        ]);
      });
}
