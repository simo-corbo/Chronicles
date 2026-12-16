import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/settings_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_data.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/print_state.dart';
import '../../state/paper_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../print/print_theatre.dart';
import '../settings/printers_sheet.dart';
import 'newspaper.dart';
import 'newspaper_reader.dart';

/// Home. Today's paper lies open on the screen, to be leafed through right there. It
/// arrives in its plastic sleeve the first time it is seen each day: a tap tears the
/// sleeve off. Through the day, and with every page turned, it shows more handling.
/// One command prints it: the whole screen becomes the printer and the paper comes out.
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

  /// The open page and the number of pages, for the line under the command.
  (int, int) _pages = (0, 1);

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
    await printWithTheatre(context, ref, renderedEditionProvider, copies: ref.read(extrasProvider).printCopies);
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
    String cm(double v) => '${v.toStringAsFixed(v < 10 ? 1 : 0).replaceAll('.', l.localeName == 'it' ? ',' : '.')} cm';
    final (page, pages) = _pages;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Padding(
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
              const SizedBox(height: 6),
              Text(data == null ? l.paperPreparing : l.paperArrived, style: TextStyles.headline(p, size: 28)),
              const SizedBox(height: 16),
              // The paper itself, open: its pages turn where it lies.
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: NewspaperReader(
                        onPages: (page, count) {
                          if (mounted) setState(() => _pages = (page, count));
                        },
                      ),
                    ),
                    // Still in its sleeve: a tap tears it off.
                    Positioned(
                      left: -17,
                      right: -17,
                      top: -14,
                      bottom: -14,
                      child: AnimatedBuilder(
                        animation: _unwrap,
                        builder: (_, _) => _unwrap.value == 1
                            ? const SizedBox.shrink()
                            : GestureDetector(
                                key: const ValueKey('today-paper'),
                                behavior: HitTestBehavior.opaque,
                                onTap: _tearSleeve,
                                child: LayoutBuilder(
                                  builder: (_, box) => PlasticSleeve(
                                    width: box.maxWidth,
                                    height: box.maxHeight,
                                    gone: _unwrap.value,
                                    bandTop: strings['morning'].toUpperCase(),
                                    bandBottom: '${now.day} · ${_roman(now.month)} · ${now.year}',
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PrintChoices(),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        key: const ValueKey('print-paper'),
                        style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(60)),
                        onPressed: rendered == null ? null : _print,
                        icon: const Icon(Icons.print_rounded, size: 22),
                        label: Text(l.printThePaper, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${totalCm == null ? '…' : '${cm(totalCm)} · ${l.blocksCount(blocks)}'}${pages > 1 ? '  ·  ${page + 1} / $pages' : ''}',
                        key: const ValueKey('paper-line'),
                        textAlign: TextAlign.center,
                        style: TextStyles.body(p, size: 13, color: p.inkSoft),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _roman(int n) => const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'][n - 1];
}

/// How the paper is printed this time: full or short, and how many copies.
class _PrintChoices extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    return Row(children: [
      Expanded(
        child: SegmentedButton<bool>(
          key: const ValueKey('paper-version'),
          segments: [ButtonSegment(value: false, label: Text(l.paperFull)), ButtonSegment(value: true, label: Text(l.paperShort))],
          selected: {extras.printShort},
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          onSelectionChanged: (v) => x.update((e) => e.copyWith(printShort: v.first)),
        ),
      ),
      const SizedBox(width: 10),
      IconButton(
        key: const ValueKey('copies-fewer'),
        visualDensity: VisualDensity.compact,
        tooltip: '−1',
        onPressed: extras.printCopies > 1 ? () => x.update((e) => e.copyWith(printCopies: e.printCopies - 1)) : null,
        icon: const Icon(Icons.remove_rounded),
      ),
      Text(l.copiesCount(extras.printCopies), key: const ValueKey('copies'), style: TextStyles.body(p, size: 14).copyWith(fontWeight: FontWeight.w600)),
      IconButton(
        key: const ValueKey('copies-more'),
        visualDensity: VisualDensity.compact,
        tooltip: '+1',
        onPressed: extras.printCopies < 9 ? () => x.update((e) => e.copyWith(printCopies: e.printCopies + 1)) : null,
        icon: const Icon(Icons.add_rounded),
      ),
    ]);
  }
}

/// Printer status: a dot and the name; opens the printers.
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
