import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/stage/printer_stage.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../../core/ui/settings_widgets.dart';
import '../edition/edition_screen.dart';
import '../settings/printers_sheet.dart';
import '../print/print_screen.dart';
import '../../receipt/edition_data.dart';
import '../../dev/dev_start.dart' show devStart;
import '../edition/edition_view.dart';

/// Home: the morning edition as a newspaper on the table. Drag it like a page to open
/// it; printing folds it back as the paper comes out. Under it, what is in today's
/// edition and one command.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> with SingleTickerProviderStateMixin {
  /// How open the newspaper is, 0 closed .. 1 open; follows the finger.
  late final _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  var _lastTick = 0;

  /// While the finger is on the newspaper the 3D frames follow it; at rest, fully
  /// open, the page straightens into the vector preview of today's edition.
  var _dragging = false;

  @override
  void initState() {
    super.initState();
    // Debug shortcut for simulator screenshots (CHRONICLES_START=open).
    if (kDebugMode && devStart == 'open') _open.value = 1;
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _settle({double velocity = 0}) {
    final toOpen = velocity < -300 || (velocity <= 300 && _open.value > 0.5);
    _open.animateTo(toOpen ? 1 : 0, curve: Curves.easeOutCubic).then((_) {
      if (toOpen) HapticFeedback.lightImpact();
    });
  }

  Future<void> _print() async {
    // The edition is opened first, then folds back while it prints.
    if (_open.value < 1) await _open.animateTo(1, duration: const Duration(milliseconds: 450), curve: Curves.easeInOutCubic);
    HapticFeedback.lightImpact();
    _lastTick = 0;
    await startPrint(ref, renderedEditionProvider);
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
    final blocks = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)).length;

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

    void editEdition() => Navigator.of(context).push(CupertinoSheetRoute<void>(showDragHandle: true, scrollableBuilder: (_, _) => const EditionScreen()));

    final weather = data?.weather.firstOrNull;
    final newsCount = data?.news.fold<int>(0, (n, s) => n + s.items.length) ?? 0;
    final chips = <String>[
      if (weather != null) '${weather.maxTemperature}° ${weather.place.name}',
      if (data != null) l.chipEvents(data.events.length),
      if (data != null && data.reminders.isNotEmpty) l.chipReminders(data.reminders.length),
      if (newsCount > 0) l.chipNews(newsCount),
      if (data?.sudoku != null) l.gameSudoku,
    ];
    final idleNote = [l.blocksCount(blocks), if (rendered != null) l.mm(rendered.lengthMm.round())].join(' · ');
    final idle = status is PrintIdle;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 32,
          child: Row(children: [
            Expanded(child: Text(capitalised(DateFormat('EEEE d MMMM', locale).format(DateTime.now())), style: TextStyles.body(p, size: 13, color: p.inkSoft))),
            const _PrinterChip(),
          ]),
        ),
        const SizedBox(height: 4),
        FittedBox(fit: BoxFit.scaleDown, child: Text(settings.title, style: TextStyles.masthead(p, size: 32))),

        // The newspaper: drag to open, tap to open or fold; it folds back while printing.
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: idle ? () => _open.animateTo(_open.value > 0.5 ? 0 : 1, curve: Curves.easeInOutCubic).then((_) => HapticFeedback.lightImpact()) : null,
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
                  PrintDone() => 0.0,
                  _ => _open.value > 0.001 ? _open.value : null,
                };
                final reading = idle && !_dragging && _open.value > 0.999 && data != null;
                return Stack(fit: StackFit.expand, children: [
                  AnimatedOpacity(
                    opacity: reading ? 0 : 1,
                    duration: const Duration(milliseconds: 300),
                    child: Semantics(
                      label: l.morningEdition,
                      hint: _open.value > 0.5 ? l.swipeToClose : l.swipeToOpen,
                      child: PrinterStage(model: StageModel.newspaper, progress: action, dragToTurn: false),
                    ),
                  ),
                  // The open page comes up and straightens: today's edition, drawn.
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 520),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, a) => AnimatedBuilder(
                      animation: a,
                      child: child,
                      builder: (_, child) => Opacity(
                        opacity: a.value,
                        child: Transform(
                          alignment: Alignment.bottomCenter,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateX(0.75 * (1 - a.value))
                            ..scaleByDouble(0.82 + 0.18 * a.value, 0.82 + 0.18 * a.value, 1, 1),
                          child: child,
                        ),
                      ),
                    ),
                    child: reading
                        ? Padding(
                            key: const ValueKey('preview'),
                            padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
                            child: Stack(children: [
                              Positioned.fill(
                                child: EditionPage(
                                  data: data,
                                  strings: ReceiptStrings.of(settings.receiptLanguage),
                                  blocks: pageBlocks(ref.watch(editionLayoutProvider), ref.watch(catalogueProvider)),
                                ),
                              ),
                              // The page you read is the page you edit.
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: Pressable(
                                  onTap: editEdition,
                                  semanticLabel: l.editEditionLink,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(20)),
                                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                                      Icon(Icons.tune_rounded, size: 14, color: p.paper),
                                      const SizedBox(width: 6),
                                      Text(l.editHere, style: TextStyles.body(p, size: 13, color: p.paper).copyWith(fontWeight: FontWeight.w600)),
                                    ]),
                                  ),
                                ),
                              ),
                            ]),
                          )
                        : const SizedBox.shrink(key: ValueKey('none')),
                  ),
                ]);
              },
            ),
          ),
        ),
        SizedBox(
          height: 22,
          child: AnimatedBuilder(
            animation: _open,
            builder: (_, _) => AnimatedOpacity(
              opacity: idle ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(_open.value > 0.5 ? Icons.swipe_right_alt_rounded : Icons.swipe_left_alt_rounded, size: 16, color: p.inkSoft),
                const SizedBox(width: 6),
                Flexible(child: Text(_open.value > 0.5 ? l.swipeToClose : l.swipeToOpen, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 12.5, color: p.inkSoft))),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            idle ? l.morningEdition : printTitle(l, status),
            key: ValueKey(status.runtimeType),
            textAlign: TextAlign.center,
            style: TextStyles.headline(p, size: 28),
          ),
        ),
        const SizedBox(height: 10),
        // What is inside today's edition; tapping it opens the newspaper.
        Pressable(
          onTap: idle ? () => _open.animateTo(1, curve: Curves.easeInOutCubic).then((_) => HapticFeedback.lightImpact()) : null,
          semanticLabel: l.swipeToOpen,
          child: Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (final c in chips) _Chip(c),
          ]),
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _open,
          builder: (_, _) => PrintPanel(
            source: renderedEditionProvider,
            onStart: _print,
            idleLabel: _open.value > 0.5 ? l.printThisEdition : l.printEdition,
            idleNote: idleNote,
          ),
        ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: p.tint, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyles.body(p, size: 13.5).copyWith(fontWeight: FontWeight.w500)),
    );
  }
}

/// Printer status at the top right; tapping it switches printer.
class _PrinterChip extends ConsumerWidget {
  const _PrinterChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final printers = ref.watch(printersProvider);
    final current = printers.current;
    return GestureDetector(
      onTap: () => showSheet<void>(context, const PrintersSheet()),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 5, 8, 5),
        decoration: BoxDecoration(color: p.tint, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: current == null ? p.crimson : const Color(0xFF2F8F5B), shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(current?.name ?? l.noPrinter, style: TextStyles.body(p, size: 12.5).copyWith(fontWeight: FontWeight.w500)),
          Icon(Icons.expand_more_rounded, size: 16, color: p.inkSoft),
        ]),
      ),
    );
  }
}
