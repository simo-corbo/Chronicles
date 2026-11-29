import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/navigation_state.dart';
import '../../state/print_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_screen.dart';
import '../print/print_screen.dart';

/// Home, as drawn on the "Oggi" board: a front page made of type and rules.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final settings = ref.watch(editionSettingsProvider);
    final printers = ref.watch(printersProvider);
    final printer = printers.current;
    final blocks = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)).length;
    final lengthMm = ref.watch(renderedEditionProvider).whenOrNull(data: (e) => e.lengthMm.round());
    final updatedAt = ref.watch(editionDataProvider).whenOrNull(data: (d) => d.updatedAt);
    final date = _capitalised(DateFormat('EEEE d MMMM y', locale).format(now));
    final number = now.difference(DateTime(now.year)).inDays + 1;

    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

    final meta = [
      l.blocksCount(blocks),
      if (lengthMm != null) l.mm(lengthMm),
      if (updatedAt != null) l.updatedAt(DateFormat.Hm(locale).format(updatedAt)),
    ].join(' · ');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Folio: date, reader.
        SizedBox(
          height: 30,
          child: Row(children: [
            Expanded(child: Text(date.toUpperCase(), style: TextStyles.kicker(p, size: 10.5).copyWith(letterSpacing: 1.47), overflow: TextOverflow.ellipsis)),
            _ReaderMenu(name: settings.reader),
          ]),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(settings.title, textAlign: TextAlign.center, style: TextStyles.masthead(p, size: 43)),
        ),
        const SizedBox(height: 6),
        const DoubleRule(),
        _Dateline(cells: [
          l.datelineNumber('I', number),
          l.datelineEdition,
          if (lengthMm != null) l.datelinePaper((lengthMm / 10).round()) else '—',
        ]),
        const SizedBox(height: 16),
        Kicker(l.ready, color: p.crimson),
        const SizedBox(height: 5),
        Text(l.editionReady, style: TextStyles.title(p, size: 29).copyWith(height: 1.08, letterSpacing: -0.29)),
        const SizedBox(height: 14),
        SizedBox(
          height: 196,
          child: Image.asset('assets/images/printer_desk.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.2),
              semanticLabel: 'Rendering della stampante termica con lo scontrino del mattino che esce'),
        ),
        Container(
          padding: const EdgeInsets.only(top: 6, bottom: 7),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Expanded(
              child: Text(
                printer == null ? l.noPrinter : l.printerCaption(printer.name, printer.profile.widthDots <= 384 ? 58 : 80),
                style: TextStyles.body(p, size: 12.5).copyWith(fontStyle: FontStyle.italic, height: 1.35),
              ),
            ),
            const SizedBox(width: 12),
            Text(l.render3d.toUpperCase(), style: TextStyles.kicker(p, size: 8.5)),
          ]),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => open(const PrintScreen()),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            CustomPaint(size: const Size.square(16), painter: _PrinterGlyph(p.paper)),
            const SizedBox(width: 10),
            Text(l.printEdition.toUpperCase()),
          ]),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 30,
          child: Row(children: [
            Expanded(child: Text(meta, style: TextStyles.body(p, size: 13, color: p.inkSoft), overflow: TextOverflow.ellipsis)),
            _CobaltLink(label: '${l.editEdition} →', onTap: () => open(const EditionScreen())),
          ]),
        ),
        const SizedBox(height: 8),
        SectionHeader(l.quickPrint),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Brief(title: l.note, text: l.briefNote, first: true, onTap: () => ref.read(tabProvider.notifier).select(1)),
            _Brief(title: l.photo, text: l.briefPhoto, comingSoon: true),
            _Brief(title: l.game, text: l.briefGame, onTap: () => ref.read(tabProvider.notifier).select(2)),
            _Brief(title: l.qr, text: l.briefQr, last: true, onTap: () => ref.read(tabProvider.notifier).select(1)),
          ]),
        ),
      ]),
    );
  }

  static String _capitalised(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// The reader's name with a chevron: switches printer until accounts arrive.
class _ReaderMenu extends ConsumerWidget {
  const _ReaderMenu({required this.name});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final printers = ref.watch(printersProvider);
    return PopupMenuButton<int>(
      tooltip: name,
      position: PopupMenuPosition.under,
      color: p.paper,
      shape: RoundedRectangleBorder(side: BorderSide(color: p.ink)),
      onSelected: ref.read(printersProvider.notifier).select,
      itemBuilder: (_) => [
        for (var i = 0; i < printers.printers.length; i++)
          CheckedPopupMenuItem(value: i, checked: i == printers.selected, child: Text(printers.printers[i].name, style: TextStyles.body(p, size: 14))),
      ],
      child: SizedBox(
        height: 30,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(name.toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: p.ink).copyWith(letterSpacing: 1.47)),
          const SizedBox(width: 6),
          CustomPaint(size: const Size.square(10), painter: _Chevron(p.ink)),
        ]),
      ),
    );
  }
}

/// The three cells under the masthead.
class _Dateline extends StatelessWidget {
  const _Dateline({required this.cells});
  final List<String> cells;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
      child: IntrinsicHeight(
        child: Row(children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(border: i < cells.length - 1 ? Border(right: BorderSide(color: p.ink)) : null),
                child: Text(cells[i].toUpperCase(), textAlign: TextAlign.center, style: TextStyles.kicker(p, size: 9.5, color: p.ink).copyWith(letterSpacing: 1.33)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _CobaltLink extends StatelessWidget {
  const _CobaltLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      link: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.only(bottom: 1),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.cobalt))),
            child: Text(label.toUpperCase(), style: TextStyles.kicker(p, color: p.cobalt).copyWith(letterSpacing: 1.54)),
          ),
        ),
      ),
    );
  }
}

class _Brief extends StatelessWidget {
  const _Brief({required this.title, required this.text, this.onTap, this.comingSoon = false, this.first = false, this.last = false});
  final String title;
  final String text;
  final VoidCallback? onTap;
  final bool comingSoon;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Expanded(
      child: Semantics(
        button: !comingSoon,
        child: GestureDetector(
          onTap: comingSoon ? null : onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: EdgeInsets.fromLTRB(first ? 0 : 10, 2, last ? 0 : 10, 0),
            decoration: BoxDecoration(border: first ? null : Border(left: BorderSide(color: p.ruleSoft))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyles.title(p, size: 18).copyWith(color: comingSoon ? p.inkSoft : p.ink)),
              const SizedBox(height: 3),
              Text(text, style: TextStyles.body(p, size: 11.5, color: p.inkSoft).copyWith(height: 1.3)),
              if (comingSoon) ...[const SizedBox(height: 4), const ComingSoonTag()],
            ]),
          ),
        ),
      ),
    );
  }
}

/// The printer pictogram of the main button (24-unit grid, square caps).
class _PrinterGlyph extends CustomPainter {
  _PrinterGlyph(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.square;
    canvas
      ..drawPath(Path()..moveTo(6, 9)..lineTo(6, 3)..lineTo(18, 3)..lineTo(18, 9), paint)
      ..drawRect(const Rect.fromLTRB(3, 9, 21, 17), paint)
      ..drawRect(const Rect.fromLTRB(7, 14, 17, 21), paint);
  }

  @override
  bool shouldRepaint(_PrinterGlyph old) => old.color != color;
}

class _Chevron extends CustomPainter {
  _Chevron(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()..moveTo(2, 3.5)..lineTo(5, 6.5)..lineTo(8, 3.5),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_Chevron old) => old.color != color;
}
