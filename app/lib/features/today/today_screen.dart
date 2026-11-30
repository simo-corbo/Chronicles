import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoPageRoute, CupertinoSheetRoute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chronicles_sources/chronicles_sources.dart' show NewsSection;
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/layout.dart';
import '../../core/ui/settings_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/headline.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_screen.dart';
import '../print/print_screen.dart';
import '../settings/printers_sheet.dart';
import '../settings/settings_screen.dart';
import 'newspaper.dart';
import 'reader_page.dart';

/// Home. Today's paper, delivered in its plastic sleeve, and one command. One tap:
/// the sleeve tears off, the paper slides into the slot as the real one comes out of
/// the printer, the screen dims. The phone hands over to the paper.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> with TickerProviderStateMixin {
  /// 0 = wrapped, 1 = sleeve torn off and gone.
  late final _unwrap = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
  var _lastCm = 0;

  @override
  void dispose() {
    _unwrap.dispose();
    super.dispose();
  }

  Future<void> _print() async {
    if (ref.read(printersProvider).current == null) {
      await showSheet<void>(context, const PrintersSheet());
      return;
    }
    HapticFeedback.mediumImpact();
    _lastCm = 0;
    await _unwrap.forward();
    if (!mounted) return;
    await startPrint(ref, renderedEditionProvider);
  }

  void _finish() {
    ref.read(printControllerProvider.notifier).reset();
    _unwrap.reverse();
  }

  Future<void> _read() async {
    final printNow = await Navigator.of(context).push<bool>(CupertinoPageRoute(builder: (_) => const ReaderPage()));
    if (printNow == true && mounted) _print();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final settings = ref.watch(editionSettingsProvider);
    final data = ref.watch(editionDataProvider).value;
    final rendered = ref.watch(renderedEditionProvider).value;
    final status = ref.watch(printControllerProvider);
    final blocks = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)).length;
    final strings = ReceiptStrings.of(settings.receiptLanguage);
    final totalCm = rendered == null ? null : rendered.lengthMm / 10;

    ref.listen(printControllerProvider, (_, next) {
      // However printing started, the wrapper comes off first.
      if (next is PrintSending && _unwrap.value == 0) _unwrap.forward();
      if (next is PrintSending && totalCm != null) {
        final cm = (next.progress * totalCm).floor();
        if (cm > _lastCm) {
          _lastCm = cm;
          HapticFeedback.selectionClick();
        }
      } else if (next is PrintDone) {
        HapticFeedback.heavyImpact();
      }
    });

    final sending = status is PrintSending;
    final done = status is PrintDone;
    final failed = status is PrintFailed || status is PrintStopped;
    final progress = switch (status) {
      PrintSending(:final progress) => progress,
      PrintDone() => 1.0,
      _ => 0.0,
    };
    final now = DateTime.now();
    final headline = data == null ? null : buildHeadline(data, strings);
    String cm(double v) => '${v.toStringAsFixed(v < 10 ? 1 : 0).replaceAll('.', l.localeName == 'it' ? ',' : '.')} cm';

    final wide = isWide(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _paperSide(
              wide,
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          Expanded(child: Text(DateFormat('EEE d MMM · HH:mm', locale).format(now).toUpperCase(), style: TextStyles.kicker(p, size: 11))),
                          const _PrinterChip(),
                          // On desktop the settings are in the sidebar.
                          if (!wide) ...[
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: l.settings,
                              onPressed: () => Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => const SettingsScreen())),
                              icon: Icon(Icons.tune_rounded, color: p.ink, size: 22),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedOpacity(
                      opacity: sending || done ? 0 : 1,
                      duration: const Duration(milliseconds: 300),
                      child: Text(data == null ? l.paperPreparing : l.paperArrived, style: TextStyles.headline(p, size: 34)),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final paperW = math.max(0.0, [300.0, box.maxWidth - 70, (box.maxHeight - 56) / 1.42].reduce((a, b) => a < b ? a : b));
                          final paperH = paperW * 1.42;
                          final slotY = box.maxHeight - 14;
                          final top = ((slotY - paperH) / 2).clamp(14.0, 60.0);
                          final face = NewspaperFront(
                            width: paperW,
                            masthead: settings.title,
                            dateLine: '${strings.days[now.weekday - 1]} ${now.day} ${strings.months[now.month - 1]} ${now.year}'.toUpperCase(),
                            headline: headline?.title ?? '',
                            dek: headline?.dek ?? '',
                            weatherCode: data?.weather.firstOrNull?.code,
                            agenda: [for (final e in data?.events ?? const []) (e.allDay ? '—' : DateFormat('HH:mm').format(e.start), e.title)],
                            news: [
                              for (final s in data?.news ?? const <NewsSection>[])
                                for (final i in s.items) i.title,
                            ].take(2).toList(),
                            agendaLabel: strings['agenda'].toUpperCase(),
                            newsLabel: strings['news'].toUpperCase(),
                            photo: data?.coverPicture?.bytes,
                            showSky: data == null || data.skyPicture,
                          );
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Everything above the slot: the paper slides into it.
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                height: slotY + 1,
                                child: ClipRect(
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        left: (box.maxWidth - paperW) / 2,
                                        top: top,
                                        child: TweenAnimationBuilder<double>(
                                          tween: Tween(end: progress),
                                          duration: Duration(milliseconds: done ? 500 : 900),
                                          curve: Curves.linear,
                                          builder: (_, v, child) => Transform.translate(offset: Offset(0, v * (slotY - top + 8)), child: child),
                                          child: GestureDetector(onTap: sending || done ? null : _read, child: face),
                                        ),
                                      ),
                                      Positioned(
                                        left: (box.maxWidth - paperW) / 2 - 17,
                                        top: top - 14,
                                        child: AnimatedBuilder(
                                          animation: _unwrap,
                                          builder: (_, _) => PlasticSleeve(
                                            width: paperW + 34,
                                            height: paperH + 28,
                                            gone: _unwrap.value,
                                            bandTop: strings['morning'].toUpperCase(),
                                            bandBottom: '${now.day} · ${_roman(now.month)} · ${now.year}',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // The slot, towards the real printer.
                              Positioned(
                                left: 8,
                                right: 8,
                                top: slotY - 6,
                                child: AnimatedBuilder(
                                  animation: _unwrap,
                                  builder: (_, _) => Opacity(
                                    opacity: _unwrap.value,
                                    child: Transform.scale(
                                      scaleX: 0.6 + 0.4 * Curves.easeOutBack.transform(_unwrap.value.clamp(0.0, 1.0)),
                                      child: Container(
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0D0C09),
                                          borderRadius: BorderRadius.circular(7),
                                          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2))],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedOpacity(
                      opacity: sending || done ? 0 : 1,
                      duration: const Duration(milliseconds: 250),
                      child: IgnorePointer(
                        ignoring: sending || done,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (failed) ...[
                              Text(
                                status is PrintFailed ? l.printFailedShort : l.printStoppedShort,
                                textAlign: TextAlign.center,
                                style: TextStyles.body(p, size: 13.5, color: p.crimson),
                              ),
                              const SizedBox(height: 8),
                            ],
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(62)),
                              onPressed: rendered == null ? null : (failed ? () => _print() : _print),
                              child: Text(failed ? l.retryPrint : l.printThePaper, style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                Text(totalCm == null ? '…' : '${cm(totalCm)} · ${l.blocksCount(blocks)}${wide ? '' : ' · '}', style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                                // On desktop the page is already open beside the paper.
                                if (!wide)
                                  GestureDetector(
                                    onTap: _read,
                                    child: Text(
                                      l.browseFirst,
                                      style: TextStyles.body(p, size: 13, color: p.inkSoft).copyWith(decoration: TextDecoration.underline, decorationColor: p.inkSoft),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Desktop: the whole page beside the paper, to read before printing.
            if (wide) ...[
              Container(width: 1, color: p.ink),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(l.todaysPage.toUpperCase(), style: TextStyles.kicker(p, size: 11))),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(CupertinoSheetRoute<void>(showDragHandle: true, scrollableBuilder: (_, _) => const EditionScreen())),
                            child: Text(l.editHere),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Expanded(child: ReadingColumn(maxWidth: 560, child: TodayPage())),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),

        // The screen dims while the paper comes out: the phone gives way.
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: done ? 0.94 : (sending ? 0.3 + progress * 0.5 : 0),
            duration: Duration(milliseconds: done ? 1400 : 700),
            child: const ColoredBox(color: Color(0xFF0D0C09)),
          ),
        ),
        if (sending || done)
          Positioned(
            left: 24,
            right: 24,
            bottom: 30,
            child: Column(
              children: [
                Text(totalCm == null ? '' : cm(done ? totalCm : progress * totalCm), style: TextStyles.headline(p, size: 58, color: const Color(0xFFF4F1EA))),
                const SizedBox(height: 4),
                Text(done ? l.printedCaption : l.printingCaption(totalCm == null ? '' : cm(totalCm)), style: TextStyles.body(p, size: 13.5, color: const Color(0xCCF4F1EA))),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF4F1EA),
                    side: const BorderSide(color: Color(0x80F4F1EA), width: 1.5),
                    minimumSize: const Size(160, 48),
                  ),
                  onPressed: done ? _finish : () => ref.read(printControllerProvider.notifier).stop(),
                  child: Text(done ? l.done : l.stop),
                ),
              ],
            ),
          ),
        if (done)
          Positioned(
            left: 28,
            right: 28,
            top: 150,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1200),
              curve: const Interval(0.3, 1, curve: Curves.easeOut),
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child),
              ),
              child: Column(
                children: [
                  Text(
                    l.enjoyReading,
                    textAlign: TextAlign.center,
                    style: TextStyles.headline(p, size: 44, color: const Color(0xFFF4F1EA)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.putThePhoneDown,
                    textAlign: TextAlign.center,
                    style: TextStyles.italic(p, size: 18, color: const Color(0xB3F4F1EA)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static String _roman(int n) => const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'][n - 1];
}

/// Printer status: a dot and the name; opens the printers.
/// The paper column: a fixed width beside the page on desktop, the whole screen on phones.
Widget _paperSide(bool wide, Widget child) => wide ? SizedBox(width: 460, child: child) : Expanded(child: child);

class _PrinterChip extends ConsumerWidget {
  const _PrinterChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final current = ref.watch(printersProvider).current;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showSheet<void>(context, const PrintersSheet()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: current == null ? p.crimson : Palette.ok, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: Text(
                  current?.name ?? l.noPrinter,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.body(p, size: 12.5).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
