import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/paper/paper_sheet.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_state.dart';
import '../../state/navigation_state.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_screen.dart';
import '../print/print_screen.dart';

/// Home: today's front page lies on the desk, seen in perspective. Printing or editing
/// picks it up: the next screen flattens into plain 2D.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  static const _ink = Color(0xFF141311);
  static const _inkSoft = Color(0xFF5A554C);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final title = ref.watch(editionSettingsProvider).title;
    final printer = ref.watch(printersProvider).current;
    final blocks = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)).length;
    final lengthMm = ref.watch(renderedEditionProvider).whenOrNull(data: (e) => e.lengthMm.round());
    final date = MaterialLocalizations.of(context).formatFullDate(now);

    void open(Widget screen) => Navigator.of(context).push(FlattenRoute<void>(builder: (_) => screen));

    // Paper is always white with black ink, also in the dark theme: it is the object.
    TextStyle on(TextStyle s) => s.copyWith(color: _ink);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
      children: [
        SizedBox(
          height: 30,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(date.toUpperCase(), style: TextStyles.kicker(p), overflow: TextOverflow.ellipsis)),
            if (printer != null)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF2F8F5B), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(printer.name.toUpperCase(), style: TextStyles.kicker(p)),
              ]),
          ]),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => open(const PrintScreen()),
          child: PaperSheet(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FittedBox(child: Text(title, style: on(TextStyles.masthead(p, size: 40)))),
              const SizedBox(height: 6),
              _InkRules(color: _ink),
              _Dateline(
                cells: [l.datelineNumber(_roman(now.year - 2025), _dayOfYear(now)), l.datelineEdition, if (lengthMm != null) l.datelinePaper((lengthMm / 10).round())],
              ),
              const SizedBox(height: 14),
              Kicker(l.ready, color: p.crimson),
              const SizedBox(height: 4),
              Text(l.editionReady, style: on(TextStyles.title(p, size: 26))),
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.asset('assets/images/printer_desk.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.2)),
              ),
              const SizedBox(height: 6),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Text(
                    printer == null ? l.noPrinter : l.printerCaption(printer.name, printer.profile.printableWidthMm.round() + 10),
                    style: on(TextStyles.body(p, size: 12.5)).copyWith(fontStyle: FontStyle.italic, color: _inkSoft),
                  ),
                ),
                Text(l.render3d.toUpperCase(), style: TextStyles.kicker(p, size: 8.5, color: _inkSoft)),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => open(const PrintScreen()), child: Text(l.printEdition.toUpperCase())),
        SizedBox(
          height: 40,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(lengthMm == null ? l.blocksCount(blocks) : '${l.blocksCount(blocks)} · ${l.mm(lengthMm)}', style: TextStyles.body(p, size: 13, color: p.inkSoft)),
            TextButton(
              onPressed: () => open(const EditionScreen()),
              child: Text('${l.editEdition} →'.toUpperCase(), style: TextStyles.kicker(p, color: p.cobalt)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        SectionHeader(l.quickPrint),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Brief(title: l.note, text: l.briefNote, onTap: () => ref.read(tabProvider.notifier).select(1)),
            _Brief(title: l.photo, text: l.briefPhoto, comingSoon: true),
            _Brief(title: l.game, text: l.briefGame, onTap: () => ref.read(tabProvider.notifier).select(2)),
            _Brief(title: l.qr, text: l.briefQr, onTap: () => ref.read(tabProvider.notifier).select(1), last: true),
          ]),
        ),
      ],
    );
  }

  static int _dayOfYear(DateTime d) => d.difference(DateTime(d.year)).inDays + 1;

  static String _roman(int n) => const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'][(n - 1).clamp(0, 9)];
}

class _InkRules extends StatelessWidget {
  const _InkRules({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(height: 3, color: color),
        const SizedBox(height: 2),
        Container(height: 1, color: color),
      ]);
}

/// The three-cell line under the masthead.
class _Dateline extends StatelessWidget {
  const _Dateline({required this.cells});
  final List<String> cells;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    const ink = Color(0xFF141311);
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: ink))),
      child: IntrinsicHeight(
        child: Row(children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(border: i < cells.length - 1 ? const Border(right: BorderSide(color: ink)) : null),
                child: Text(cells[i].toUpperCase(), textAlign: TextAlign.center, style: TextStyles.kicker(p, size: 9, color: ink)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Brief extends StatelessWidget {
  const _Brief({required this.title, required this.text, this.onTap, this.comingSoon = false, this.last = false});
  final String title;
  final String text;
  final VoidCallback? onTap;
  final bool comingSoon;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Expanded(
      child: InkWell(
        onTap: comingSoon ? null : onTap,
        child: Container(
          padding: EdgeInsets.only(left: 10, right: last ? 0 : 8),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: p.ruleSoft))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyles.title(p, size: 17).copyWith(color: comingSoon ? p.inkSoft : p.ink)),
            const SizedBox(height: 3),
            Text(text, style: TextStyles.body(p, size: 11.5, color: p.inkSoft)),
            if (comingSoon) ...[const SizedBox(height: 4), const ComingSoonTag()],
          ]),
        ),
      ),
    );
  }
}

