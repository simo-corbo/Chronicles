import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/stage/printer_stage.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../dev/dev_start.dart' show devStart;
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_data.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_screen.dart';
import '../edition/edition_view.dart';
import '../print/print_screen.dart';
import '../settings/printers_sheet.dart';
import '../settings/settings_screen.dart';

/// Home. One object: today's newspaper, large, in the middle of the page. Under it a
/// one-line summary and two commands, Leggi and Stampa. Opening the newspaper (drag
/// it like a page, or Leggi) turns the whole screen into the page; printing folds it
/// back while the paper comes out.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> with SingleTickerProviderStateMixin {
  /// How open the newspaper is, 0 closed .. 1 open; follows the finger.
  late final _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  var _lastTick = 0;
  var _dragging = false;

  /// Reading: fully open and at rest, the page fills the screen.
  var _reading = false;

  @override
  void initState() {
    super.initState();
    // Debug shortcut for simulator screenshots (CHRONICLES_START=open).
    if (kDebugMode && devStart == 'open') {
      _open.value = 1;
      _reading = true;
    }
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  Future<void> _openPaper() async {
    await _open.animateTo(1, curve: Curves.easeInOutCubic);
    HapticFeedback.lightImpact();
    if (mounted) setState(() => _reading = true);
  }

  Future<void> _foldPaper() async {
    setState(() => _reading = false);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    await _open.animateTo(0, curve: Curves.easeInOutCubic);
  }

  void _settle({double velocity = 0}) {
    final toOpen = velocity < -300 || (velocity <= 300 && _open.value > 0.5);
    if (toOpen) {
      _openPaper();
    } else {
      _open.animateTo(0, curve: Curves.easeOutCubic);
    }
  }

  Future<void> _print() async {
    if (_reading) setState(() => _reading = false);
    // The edition opens, then folds back while it prints.
    if (_open.value < 1) await _open.animateTo(1, duration: const Duration(milliseconds: 450), curve: Curves.easeInOutCubic);
    HapticFeedback.lightImpact();
    _lastTick = 0;
    await startPrint(ref, renderedEditionProvider);
  }

  void _editEdition() => Navigator.of(context).push(CupertinoSheetRoute<void>(showDragHandle: true, scrollableBuilder: (_, _) => const EditionScreen()));

  /// "Oggi 9° e nebbia a Milano, nessun impegno, 5 notizie e il sudoku."
  String _dek(AppLocalizations l, EditionData? d) {
    if (d == null) return l.dekLoading;
    final words = ReceiptStrings.of(Localizations.localeOf(context).languageCode);
    final w = d.weather.firstOrNull;
    final news = d.news.fold<int>(0, (n, s) => n + s.items.length);
    final parts = [
      if (w != null) l.dekWeather(w.maxTemperature, words.weatherName(w.code).toLowerCase(), w.place.name),
      l.chipEvents(d.events.length).toLowerCase(),
      if (d.reminders.isNotEmpty) l.chipReminders(d.reminders.length),
      if (news > 0) l.chipNews(news),
      if (d.sudoku != null) l.dekGame,
    ];
    final list = parts.length < 2 ? parts.join() : '${parts.sublist(0, parts.length - 1).join(', ')} ${l.dekAnd} ${parts.last}';
    return '${l.dekToday} $list.';
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final settings = ref.watch(editionSettingsProvider);
    final status = ref.watch(printControllerProvider);
    final data = ref.watch(editionDataProvider).value;
    final rendered = ref.watch(renderedEditionProvider).value;
    final idle = status is PrintIdle;

    // A light tick every tenth of the paper, a firmer one when it is done.
    ref.listen(printControllerProvider, (_, next) {
      if (next is PrintSending) {
        final tenth = (next.progress * 10).floor();
        if (tenth > _lastTick) {
          _lastTick = tenth;
          HapticFeedback.selectionClick();
        }
      } else if (next is PrintDone) {
        HapticFeedback.mediumImpact();
        _open.value = 0;
      } else if (next is PrintIdle) {
        _open.value = 0;
      }
    });

    final home = Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 48,
          child: Row(children: [
            Expanded(
              child: Text(capitalised(DateFormat('EEEE d MMMM', locale).format(DateTime.now())),
                  style: TextStyles.body(p, size: 14, color: p.inkSoft).copyWith(fontWeight: FontWeight.w500)),
            ),
            const _PrinterButton(),
            const SizedBox(width: 8),
            _RoundButton(
              icon: Icons.settings_outlined,
              label: l.settings,
              onTap: () => showSheet<void>(context, const SettingsScreen(inSheet: true)),
            ),
          ]),
        ),

        // The newspaper.
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: idle ? _openPaper : null,
            onHorizontalDragStart: idle ? (_) => setState(() => _dragging = true) : null,
            onHorizontalDragUpdate: idle ? (d) => _open.value = (_open.value - d.delta.dx / 220).clamp(0.0, 1.0) : null,
            onHorizontalDragEnd: idle
                ? (d) {
                    setState(() => _dragging = false);
                    _settle(velocity: d.velocity.pixelsPerSecond.dx);
                  }
                : null,
            child: AnimatedBuilder(
              animation: _open,
              builder: (context, _) {
                final action = switch (status) {
                  PrintSending(:final progress) => 1 - progress,
                  PrintDone() => null, // folded, back on the table
                  _ => _open.value > 0.001 || _dragging ? _open.value : null,
                };
                return Semantics(
                  label: l.morningEdition,
                  hint: l.swipeToOpen,
                  child: PrinterStage(model: StageModel.newspaper, progress: action, dragToTurn: false, masthead: settings.title),
                );
              },
            ),
          ),
        ),

        // Summary, then the commands (or the print progress).
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: idle
              ? Text(
                  _dek(l, data),
                  key: const ValueKey('dek'),
                  textAlign: TextAlign.center,
                  style: TextStyles.serif(p, size: 16, color: p.inkSoft).copyWith(fontStyle: FontStyle.italic, height: 1.45),
                )
              : Text(printTitle(l, status), key: ValueKey(status.runtimeType), textAlign: TextAlign.center, style: TextStyles.headline(p, size: 26)),
        ),
        const SizedBox(height: 20),
        if (idle)
          Row(children: [
            Expanded(
              flex: 2,
              child: OutlinedButton(onPressed: _openPaper, child: Text(l.read)),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: FilledButton(
                onPressed: _print,
                child: Text(rendered == null ? l.printTitle : l.printLength((rendered.lengthMm / 10).toStringAsFixed(rendered.lengthMm < 100 ? 1 : 0))),
              ),
            ),
          ])
        else
          PrintPanel(source: renderedEditionProvider, onStart: _print),
      ]),
    );

    return Stack(fit: StackFit.expand, children: [
      AnimatedOpacity(opacity: _reading ? 0 : 1, duration: const Duration(milliseconds: 240), child: IgnorePointer(ignoring: _reading, child: home)),
      // Reading: the open page straightens and fills the screen.
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 460),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, a) => AnimatedBuilder(
          animation: a,
          child: child,
          builder: (_, child) => Opacity(
            opacity: a.value,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(0.55 * (1 - a.value))
                ..scaleByDouble(0.86 + 0.14 * a.value, 0.86 + 0.14 * a.value, 1, 1),
              child: child,
            ),
          ),
        ),
        child: _reading && data != null
            ? _Reader(
                key: const ValueKey('reader'),
                data: data,
                strings: ReceiptStrings.of(settings.receiptLanguage),
                blocks: pageBlocks(ref.watch(editionLayoutProvider), ref.watch(catalogueProvider)),
                onClose: _foldPaper,
                onEdit: _editEdition,
                onPrint: _print,
              )
            : const SizedBox.shrink(key: ValueKey('none')),
      ),
    ]);
  }
}

/// The edition full screen: the page, a fold control at the top, edit and print floating
/// at the bottom. A swipe to the right folds it back.
class _Reader extends StatelessWidget {
  const _Reader({super.key, required this.data, required this.strings, required this.blocks, required this.onClose, required this.onEdit, required this.onPrint});
  final EditionData data;
  final ReceiptStrings strings;
  final List<String> blocks;
  final VoidCallback onClose;
  final VoidCallback onEdit;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        if (d.velocity.pixelsPerSecond.dx > 300) onClose();
      },
      child: ColoredBox(
        color: p.paper,
        child: Column(children: [
          SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                TextButton.icon(
                  onPressed: onClose,
                  style: TextButton.styleFrom(foregroundColor: p.ink),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                  label: Text(l.foldBack, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                Text(l.morningEdition, style: TextStyles.body(p, size: 13, color: p.inkSoft).copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(width: 12),
              ]),
            ),
          ),
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: EditionPage(data: data, strings: strings, blocks: blocks, bottomPadding: 96),
                ),
              ),
              // Floating commands over a soft fade.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.paper.withValues(alpha: 0), p.paper.withValues(alpha: 0.96), p.paper]),
                  ),
                  child: Row(children: [
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(backgroundColor: p.paper),
                        onPressed: onEdit,
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: Text(l.editHere),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(flex: 3, child: FilledButton.icon(onPressed: onPrint, icon: const Icon(Icons.print_outlined, size: 18), label: Text(l.printTitle))),
                  ]),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, required this.onTap, this.badge});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? badge;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(children: [
            Container(decoration: BoxDecoration(color: p.tint, shape: BoxShape.circle), alignment: Alignment.center, child: Icon(icon, size: 20, color: p.ink)),
            if (badge != null)
              Positioned(
                right: 3,
                top: 3,
                child: Container(width: 10, height: 10, decoration: BoxDecoration(color: badge, shape: BoxShape.circle, border: Border.all(color: p.paper, width: 2))),
              ),
          ]),
        ),
      ),
    );
  }
}

/// The printer as a round button with its status dot; opens the printers sheet.
class _PrinterButton extends ConsumerWidget {
  const _PrinterButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final current = ref.watch(printersProvider).current;
    return _RoundButton(
      icon: Icons.print_outlined,
      label: current?.name ?? l.noPrinter,
      badge: current == null ? p.crimson : const Color(0xFF2F8F5B),
      onTap: () => showSheet<void>(context, const PrintersSheet()),
    );
  }
}
