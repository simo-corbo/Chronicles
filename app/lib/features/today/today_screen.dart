import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/material.dart';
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
import '../edition/edition_screen.dart';
import '../print/print_screen.dart';

/// Home: one scene. The printer in the middle, what is in today's edition under it,
/// one command. Printing happens here: the paper comes out of the printer while the
/// button becomes the progress bar.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final settings = ref.watch(editionSettingsProvider);
    final status = ref.watch(printControllerProvider);
    final data = ref.watch(editionDataProvider).value;
    final rendered = ref.watch(renderedEditionProvider).value;
    final blocks = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)).length;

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

        // The scene.
        Expanded(child: PrinterStage(progress: printProgress(status))),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            status is PrintIdle ? l.morningEdition : printTitle(l, status),
            key: ValueKey(status.runtimeType),
            textAlign: TextAlign.center,
            style: TextStyles.headline(p, size: 28),
          ),
        ),
        const SizedBox(height: 10),
        Pressable(
          onTap: editEdition,
          semanticLabel: l.editEditionLink,
          child: Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (final c in chips) _Chip(c),
            _Chip('${l.editEditionLink} →', accent: true),
          ]),
        ),
        const SizedBox(height: 16),
        PrintPanel(source: renderedEditionProvider, onStart: () => startPrint(ref, renderedEditionProvider), idleLabel: l.printEdition, idleNote: idleNote),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.accent = false});
  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: accent ? p.cobalt.withValues(alpha: 0.08) : p.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyles.body(p, size: 13.5, color: accent ? p.cobalt : p.ink).copyWith(fontWeight: FontWeight.w500)),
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
    return PopupMenuButton<int>(
      tooltip: current?.name ?? l.noPrinter,
      position: PopupMenuPosition.under,
      color: p.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: ref.read(printersProvider.notifier).select,
      itemBuilder: (_) => [
        for (var i = 0; i < printers.printers.length; i++)
          CheckedPopupMenuItem(value: i, checked: i == printers.selected, child: Text(printers.printers[i].name, style: TextStyles.body(p, size: 14))),
      ],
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
