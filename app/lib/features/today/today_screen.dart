import 'dart:async';
import 'dart:math' as math;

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
import '../../state/paper_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../print/print_theatre.dart';
import '../settings/printers_sheet.dart';
import 'newspaper.dart';
import 'newspaper_reader.dart';
import 'reader_page.dart';

/// Home. Today's paper, delivered in its plastic sleeve the first time it is opened
/// each day: a tap tears the sleeve off, then the paper opens in the hand to be leafed
/// through. Through the day, and with every page turned, it shows more handling. One
/// command prints it: the whole screen becomes the printer and the paper comes out.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> with TickerProviderStateMixin {
  /// 0 = wrapped, 1 = sleeve torn off and gone. Starts open when today's paper has
  /// already been unwrapped.
  late final _unwrap = AnimationController(vsync: this, duration: const Duration(milliseconds: 750), value: ref.read(paperDayProvider).wrapped ? 0 : 1);

  /// The wear follows the clock: a quiet refresh every few minutes.
  late final Timer _tick = Timer.periodic(const Duration(minutes: 5), (_) {
    if (mounted) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    _unwrap.dispose();
    super.dispose();
  }

  /// Tears the sleeve off, once a day.
  Future<void> _tearSleeve() async {
    if (_unwrap.value == 1) return;
    HapticFeedback.mediumImpact();
    ref.read(paperDayProvider.notifier).unwrap();
    await _unwrap.forward();
  }

  Future<void> _print() async {
    if (ref.read(printersProvider).printers.isEmpty) {
      await showSheet<void>(context, const PrintersSheet());
      return;
    }
    await _tearSleeve();
    if (!mounted) return;
    await printWithTheatre(context, ref, renderedEditionProvider);
  }

  /// Opens the paper: out of its sleeve the first time, then in the hand to leaf
  /// through. On desktop it already lies open beside.
  Future<void> _read() async {
    final wrapped = _unwrap.value < 1;
    await _tearSleeve();
    if (!mounted || isWide(context)) return;
    // A moment with the bare paper before it opens.
    if (wrapped) await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    final printNow = await Navigator.of(context).push<bool>(ReaderPage.route());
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
    final blocks = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)).length;
    final strings = ReceiptStrings.of(settings.receiptLanguage);
    final totalCm = rendered == null ? null : rendered.lengthMm / 10;

    final now = ref.watch(clockProvider)();
    // A new day brings a new paper, wrapped.
    final day = ref.watch(paperDayProvider);
    if (day.wrapped && _unwrap.value == 1 && !_unwrap.isAnimating) _unwrap.value = 0;
    final wear = day.wearAt(now);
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(data == null ? l.paperPreparing : l.paperArrived, style: TextStyles.headline(p, size: 34)),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final paperW = math.max(0.0, [300.0, box.maxWidth - 70, (box.maxHeight - 56) / 1.42].reduce((a, b) => a < b ? a : b));
                          final paperH = paperW * 1.42;
                          final top = ((box.maxHeight - paperH) / 2).clamp(14.0, 60.0);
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
                            wear: wear,
                          );
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                left: (box.maxWidth - paperW) / 2,
                                top: top,
                                // Handled papers sit a little askew.
                                child: Transform.rotate(
                                  angle: -0.012 + 0.02 * wear,
                                  child: GestureDetector(
                                    key: const ValueKey('today-paper'),
                                    onTap: _read,
                                    child: wide ? face : Hero(tag: ReaderPage.heroTag, flightShuttleBuilder: paperFlight, child: face),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: (box.maxWidth - paperW) / 2 - 17,
                                top: top - 14,
                                child: AnimatedBuilder(
                                  animation: _unwrap,
                                  builder: (_, _) => _unwrap.value == 1
                                      ? const SizedBox.shrink()
                                      : GestureDetector(
                                          onTap: _read,
                                          child: PlasticSleeve(
                                            width: paperW + 34,
                                            height: paperH + 28,
                                            gone: _unwrap.value,
                                            bandTop: strings['morning'].toUpperCase(),
                                            bandBottom: '${now.day} · ${_roman(now.month)} · ${now.year}',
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
                    Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton.icon(
                              key: const ValueKey('print-paper'),
                              style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(64)),
                              onPressed: rendered == null ? null : _print,
                              icon: const Icon(Icons.print_rounded, size: 22),
                              label: Text(l.printThePaper, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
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
                      SizedBox(height: 48, child: Align(alignment: Alignment.centerLeft, child: Text(l.todaysPage.toUpperCase(), style: TextStyles.kicker(p, size: 11)))),
                      const SizedBox(height: 6),
                      const Expanded(child: Padding(padding: EdgeInsets.fromLTRB(8, 8, 8, 28), child: NewspaperReader())),
                    ],
                  ),
                ),
              ),
            ],
          ],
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
