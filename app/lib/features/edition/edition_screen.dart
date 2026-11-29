import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../core/theme/theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/blocks.dart';
import '../../state/edition_state.dart';
import '../../state/print_state.dart';
import '../../state/settings_state.dart';
import '../print/print_screen.dart';

/// The edition, as drawn on the "Menabò" board: a scale drawing of the receipt with
/// numbered blocks beside the list that orders and switches them.
class EditionScreen extends ConsumerWidget {
  const EditionScreen({super.key});

  static const _fixed = {'masthead', 'footer'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final layout = ref.watch(editionLayoutProvider);
    final catalogue = ref.watch(catalogueProvider);
    final settings = ref.watch(editionSettingsProvider);
    final notifier = ref.read(editionLayoutProvider.notifier);
    final rendered = ref.watch(renderedEditionProvider).value;
    final insets = MediaQuery.paddingOf(context);
    final now = DateTime.now();

    bool printable(String id) => (catalogue[id]?.isAvailable ?? false) && blockRenderers.containsKey(id);

    // Numbers follow the printed order; the footer is drawn but not numbered.
    final blocks = rendered?.blocks ?? const <({String id, int height})>[];
    final numbers = <String, int>{};
    for (final b in blocks) {
      if (b.id != 'footer') numbers[b.id] = numbers.length + 1;
    }

    String detail(String id) => switch (id) {
          'masthead' => l.detailMasthead,
          'weather' => l.detailPlaces(settings.places.length),
          'agenda' => l.detailAgenda,
          'reminders' => l.detailReminders(settings.reminderList),
          'news' => l.detailOutlets({for (final (_, ids) in settings.newsSections) ...ids}.length),
          'wikipedia' => l.detailWikipedia,
          'game' => l.detailGame,
          'mail' => l.detailMail,
          'tomorrow' => l.detailTomorrow,
          'birthdays' => l.detailBirthdays,
          'discord' => l.detailDiscord,
          'notion' => l.detailNotion,
          'footer' => l.detailFooter,
          _ => '',
        };

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: insets.top),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                height: 36,
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
                child: Row(children: [
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        height: 36,
                        child: Row(children: [
                          CustomPaint(size: const Size.square(10), painter: _Back(p.ink)),
                          const SizedBox(width: 6),
                          Text(l.tabToday.toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: p.ink).copyWith(letterSpacing: 1.47)),
                        ]),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text('N. ${now.difference(DateTime(now.year)).inDays + 1}', style: TextStyles.kicker(p, size: 10.5).copyWith(letterSpacing: 1.47)),
                ]),
              ),
              const SizedBox(height: 12),
              Text(l.edition, style: TextStyles.headline(p, size: 40)),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 130,
                  child: LayoutBuilder(builder: (context, box) {
                    final total = blocks.fold<int>(0, (n, b) => n + b.height);
                    final strip = (box.maxHeight - 28).clamp(0.0, 470.0);
                    final realMm = rendered?.lengthMm ?? 0;
                    // 153 points per inch on a 3x iPhone: the ratio printed under the drawing.
                    final ratio = strip <= 0 || realMm <= 0 ? 0.0 : realMm / (strip * 25.4 / 153);
                    final locale = Localizations.localeOf(context).toLanguageTag();
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Semantics(
                        image: true,
                        label: l.edition,
                        child: SizedBox(
                          width: 130,
                          height: strip,
                          child: total == 0
                              ? null
                              : CustomPaint(painter: _Schematic(blocks: blocks, total: total, numbers: numbers, title: settings.title, rule: p.ink)),
                        ),
                      ),
                      const SizedBox(height: 7),
                      if (ratio > 0)
                        Text(l.scale(NumberFormat('0.0', locale).format(ratio)).toUpperCase(), style: TextStyles.kicker(p, size: 8.5).copyWith(letterSpacing: 1.02)),
                    ]);
                  }),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(children: [
                    Container(height: 1, color: p.ink),
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: EdgeInsets.zero,
                        buildDefaultDragHandles: false,
                        itemCount: layout.slots.length,
                        onReorderItem: notifier.move,
                        proxyDecorator: (child, _, _) => Material(color: p.paper, child: child),
                        itemBuilder: (context, i) {
                          final slot = layout.slots[i];
                          final id = slot.blockId;
                          final fixed = _fixed.contains(id);
                          final available = printable(id);
                          final on = available && slot.enabled;
                          final number = numbers[id];
                          return ReorderableDelayedDragStartListener(
                            key: ValueKey(id),
                            index: i,
                            enabled: !fixed,
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ruleSoft))),
                              child: Row(children: [
                                SizedBox(
                                  width: 16,
                                  child: Text(
                                    number == null ? (id == 'footer' ? '' : '–') : '$number',
                                    style: TextStyles.title(p, size: 16)
                                        .copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w700, color: number == null ? p.ruleSoft : p.ink),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(
                                      l.blockName(id),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyles.body(p, size: 15, color: on || fixed ? p.ink : p.inkSoft).copyWith(fontWeight: FontWeight.w600, height: 1.1),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(detail(id),
                                        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 11.5, color: p.inkSoft).copyWith(height: 1.2)),
                                  ]),
                                ),
                                if (fixed)
                                  Semantics(
                                    label: l.fixedBlock,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: CustomPaint(size: const Size.square(16), painter: _Lock(p.inkSoft)),
                                    ),
                                  )
                                else if (!available)
                                  const ComingSoonTag()
                                else
                                  _SquareCheck(
                                    key: ValueKey('toggle-$id'),
                                    value: slot.enabled,
                                    label: l.blockName(id),
                                    onChanged: () => notifier.toggle(id),
                                  ),
                              ]),
                            ),
                          );
                        },
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            padding: EdgeInsets.only(top: 12, bottom: insets.bottom + 12),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.ink, width: 3))),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Text(rendered == null ? '—' : '${rendered.lengthMm.round()}', style: TextStyles.title(p, size: 30).copyWith(height: 1)),
                    const SizedBox(width: 5),
                    Text('mm', style: TextStyles.body(p, size: 13)),
                  ]),
                  const SizedBox(height: 2),
                  Text(l.lengthNote(layout.maxLengthMm), style: TextStyles.body(p, size: 11.5, color: p.inkSoft).copyWith(height: 1.3)),
                ]),
              ),
              const SizedBox(width: 14),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 22)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrintScreen())),
                child: Text(l.print.toUpperCase()),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The receipt drawn as a diagram, not as pixels: each block keeps its real proportion
/// and shows its structure with rules and bars, like a paste-up sheet.
class _Schematic extends CustomPainter {
  _Schematic({required this.blocks, required this.total, required this.numbers, required this.title, required this.rule});
  final List<({String id, int height})> blocks;
  final int total;
  final Map<String, int> numbers;
  final String title;

  /// Ink of the screen (ruler ticks and numbers); the strip itself is always paper-white.
  final Color rule;

  static const _left = 24.0, _width = 106.0, _pad = 6.0;
  static const _ink = Color(0xFF141311), _grey = Color(0xFFA39C8E), _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.height / total;

    // Ruler: a tick every 11 px down the side.
    final tick = Paint()..color = rule;
    for (var y = 0.0; y < size.height; y += 11) {
      canvas.drawRect(Rect.fromLTWH(16, y, 5, 1), tick);
    }

    final strip = Rect.fromLTWH(_left, 0, _width, size.height);
    canvas
      ..drawRect(strip.translate(0, 7), Paint()
        ..color = const Color(0x30141311)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8))
      ..drawRect(strip.translate(0, 1), Paint()..color = const Color(0x1F141311))
      ..drawRect(strip, Paint()..color = _white);

    var top = 0.0;
    for (final (i, b) in blocks.indexed) {
      final h = b.height * k;
      final r = Rect.fromLTWH(_left, top, _width, h);
      canvas
        ..save()
        ..clipRect(r);
      if (i > 0) canvas.drawRect(Rect.fromLTWH(_left, top, _width, 0.75), Paint()..color = _ink);
      _block(canvas, b.id, r);
      canvas.restore();
      final n = numbers[b.id];
      if (n != null) {
        _text(canvas, '$n', TextStyle(fontFamily: Fonts.display, fontStyle: FontStyle.italic, fontWeight: FontWeight.w700, fontSize: 10, color: rule),
            Offset(0, top - 1), width: 12, align: TextAlign.right);
      }
      top += h;
    }
  }

  void _block(Canvas c, String id, Rect r) {
    final x = r.left + _pad, w = r.width - 2 * _pad;
    final ink = Paint()..color = _ink, grey = Paint()..color = _grey;
    var y = r.top;

    void label(String s) {
      _text(c, s, const TextStyle(fontFamily: Fonts.label, fontSize: 5, letterSpacing: 0.7, fontWeight: FontWeight.w600, color: _ink), Offset(x, y + 3));
      y += 11;
    }

    void bar(double f, {bool strong = false, double gap = 3}) {
      y += gap;
      c.drawRect(Rect.fromLTWH(x, y, w * f, strong ? 2.5 : 2), strong ? ink : grey);
      y += strong ? 2.5 : 2;
    }

    switch (id) {
      case 'masthead':
        final style = const TextStyle(fontFamily: Fonts.masthead, fontSize: 12.5, color: _ink);
        final t = _measure(title, style);
        final s = t.width > w ? w / t.width : 1.0;
        final ty = r.top + r.height * 0.16;
        c
          ..save()
          ..translate(r.center.dx - t.width * s / 2, ty)
          ..scale(s);
        t.paint(c, Offset.zero);
        c.restore();
        final ry = ty + t.height * s + 3;
        c
          ..drawRect(Rect.fromLTWH(x, ry, w, 1.5), ink)
          ..drawRect(Rect.fromLTWH(x, ry + 2.5, w, 0.5), ink)
          ..drawRect(Rect.fromLTWH(r.center.dx - w * 0.3, ry + 7, w * 0.6, 1.2), grey);
      case 'weather':
        label('METEO');
        y += 3;
        c
          ..drawRect(Rect.fromLTWH(x, y, 12, 9), ink)
          ..drawRect(Rect.fromLTWH(x + 16, y + 2, w * 0.35, 2), grey)
          ..drawRect(Rect.fromLTWH(x + 16, y + 6, w * 0.25, 2), grey);
        y += 10;
        for (final f in const [0.8, 0.7, 0.75]) {
          y += 3;
          c.drawRect(Rect.fromLTWH(x, y, w, 0.5), grey);
          bar(f * 0.6, gap: 2);
        }
      case 'agenda':
        label('AGENDA');
        for (var i = 0; y + 9 < r.bottom; i++) {
          bar(i.isEven ? 0.85 : 0.7, strong: true, gap: 5);
          bar(i.isEven ? 0.55 : 0.6);
        }
      case 'reminders':
        label('PROMEMORIA');
        for (var i = 0; y + 7 < r.bottom; i++) {
          y += 3;
          c
            ..drawRect(Rect.fromLTWH(x, y - 1, 4, 4), Paint()
              ..color = _ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.6)
            ..drawRect(Rect.fromLTWH(x + 7, y, (w - 7) * (i.isEven ? 0.65 : 0.45), 2), grey);
          y += 3;
        }
      case 'news':
        label('NOTIZIE');
        for (var i = 0; y + 14 < r.bottom; i++) {
          bar(i.isEven ? 0.92 : 0.86, strong: true, gap: 6);
          bar(i.isEven ? 0.7 : 0.52, strong: true, gap: 1);
          bar(0.88);
          bar(i.isEven ? 0.6 : 0.7);
        }
      case 'wikipedia':
        label('WIKIPEDIA');
        bar(0.6, strong: true, gap: 4);
        for (var i = 0; y + 6 < r.bottom; i++) {
          bar(const [0.95, 0.9, 0.85, 0.92][i % 4]);
        }
      case 'game':
        label('SUDOKU');
        final side = (r.bottom - y - 6).clamp(0.0, 50.0);
        final g = Rect.fromLTWH(x, y + 3, side, side);
        final line = Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        c.drawRect(g, line);
        line.strokeWidth = 0.5;
        for (var i = 1; i < 3; i++) {
          c
            ..drawLine(Offset(g.left + side * i / 3, g.top), Offset(g.left + side * i / 3, g.bottom), line)
            ..drawLine(Offset(g.left, g.top + side * i / 3), Offset(g.right, g.top + side * i / 3), line);
        }
        // The small game QR, beside the grid.
        final q = Rect.fromLTWH(g.right + 8, g.bottom - 14, 14, 14);
        c
          ..drawRect(q.inflate(1), ink)
          ..drawRect(q, Paint()..color = _white);
        for (var row = 0; row < 4; row++) {
          for (var col = 0; col < 4; col++) {
            if ((row + col).isEven) c.drawRect(Rect.fromLTWH(q.left + col * 3.5, q.top + row * 3.5, 3.5, 3.5), ink);
          }
        }
      case 'footer':
        c.drawRect(Rect.fromLTWH(r.center.dx - w * 0.35, r.center.dy - 1, w * 0.7, 2), grey);
      default:
        label(id.toUpperCase());
        while (y + 6 < r.bottom) {
          bar(0.75);
        }
    }
  }

  static TextPainter _measure(String s, TextStyle style) => TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr)..layout();

  static void _text(Canvas c, String s, TextStyle style, Offset at, {double? width, TextAlign align = TextAlign.left}) {
    (TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textAlign: align)
          ..layout(minWidth: width ?? 0, maxWidth: width ?? double.infinity))
        .paint(c, at);
  }

  @override
  bool shouldRepaint(_Schematic old) => old.blocks != blocks || old.title != title || old.rule != rule || old.numbers.length != numbers.length;
}

class _SquareCheck extends StatelessWidget {
  const _SquareCheck({super.key, required this.value, required this.onChanged, required this.label});
  final bool value;
  final VoidCallback onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      checked: value,
      label: label,
      child: GestureDetector(
        onTap: onChanged,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 40,
          height: 44,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: value ? p.ink : null, border: Border.all(color: p.ink, width: 1.5)),
              child: value ? CustomPaint(painter: _Tick(p.paper)) : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tick extends CustomPainter {
  _Tick(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate((size.width - 14) / 2, (size.height - 14) / 2)
      ..scale(14 / 24)
      ..drawPath(
        Path()..moveTo(5, 12.5)..lineTo(9.5, 17)..lineTo(19, 7),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_Tick old) => old.color != color;
}

class _Lock extends CustomPainter {
  _Lock(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas
      ..scale(size.width / 24)
      ..drawRect(const Rect.fromLTWH(5, 11, 14, 10), paint)
      ..drawPath(Path()..moveTo(8, 11)..lineTo(8, 7)..arcToPoint(const Offset(16, 7), radius: const Radius.circular(4))..lineTo(16, 11), paint);
  }

  @override
  bool shouldRepaint(_Lock old) => old.color != color;
}

class _Back extends CustomPainter {
  _Back(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        Path()..moveTo(6.5, 2)..lineTo(3.5, 5)..lineTo(6.5, 8),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );

  @override
  bool shouldRepaint(_Back old) => old.color != color;
}
