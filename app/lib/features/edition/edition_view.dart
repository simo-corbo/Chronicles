import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../receipt/blocks.dart' show airAndMoonLines;
import '../../receipt/edition_data.dart';
import '../../receipt/headline.dart';
import '../../receipt/weather_icons.dart';
import '../games/sudoku_grid.dart';

/// Today's edition drawn as a newspaper page — the same component to read it and to
/// edit it. Each block of the layout is a section built from the real data, in the
/// user's order. Always ink on paper, like the printout, also in the dark theme.
abstract final class Paper {
  static const ink = Color(0xFF17150F);
  static const soft = Color(0xFF5E5A51);
  static const rule = Color(0xFFD8D3C7);
  static const sheet = Color(0xFFFBFAF6);

  static TextStyle label([Color c = ink]) => TextStyle(fontFamily: Fonts.ui, fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w700, color: c);
  static TextStyle head(double size) => TextStyle(
      fontFamily: Fonts.text, fontWeight: FontWeight.w700, fontSize: size, height: 1.1, letterSpacing: -size * 0.015, color: ink, fontVariations: [FontVariation('opsz', size.clamp(8, 60).toDouble())]);
  static TextStyle body([double size = 13]) => TextStyle(fontFamily: Fonts.text, fontSize: size, height: 1.4, color: ink);

  static BoxDecoration card = BoxDecoration(color: sheet, borderRadius: BorderRadius.circular(6), boxShadow: const [
    BoxShadow(color: Color(0x1F141311), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x33141311), blurRadius: 30, spreadRadius: -8, offset: Offset(0, 16)),
  ]);
}

/// Section content for one block, or null when there is nothing to print today.
Widget? blockSection(String id, EditionData data, ReceiptStrings s) => switch (id) {
      'masthead' => _masthead(data, s),
      'weather' => data.weather.isEmpty ? null : _weather(data, s),
      'agenda' => _agenda(data, s),
      'reminders' => data.reminders.isEmpty ? null : _reminders(data, s),
      'birthdays' => data.birthdays.isEmpty ? null : _birthdays(data, s),
      'tomorrow' => data.tomorrowWeather == null && data.tomorrowEvents.isEmpty ? null : _tomorrow(data, s),
      'news' => data.news.every((x) => x.items.isEmpty) ? null : _news(data, s),
      'wikipedia' => data.featured == null && data.onThisDay.isEmpty && data.mostRead.isEmpty && data.picture == null ? null : _wikipedia(data, s),
      'countdowns' => data.countdowns.isEmpty ? null : _countdowns(data, s),
      'notes' => data.noteLines <= 0 ? null : _notes(data, s),
      'riddle' => data.riddle == null ? null : _riddle(data, s),
      'bins' => data.bins.isEmpty ? null : _bins(data, s),
      'rates' => data.rates == null || data.rates!.rates.isEmpty ? null : _rates(data, s),
      'strikes' => data.strikes.isEmpty ? null : _strikes(data, s),
      'game' => data.wordSearch != null ? _wordSearch(data, s) : (data.maze != null ? _maze(data, s) : (data.sudoku == null ? null : _game(data, s))),
      'mail' => data.mail.isEmpty ? null : _mail(data, s),
      'footer' => data.sources.isEmpty ? null : _footer(data, s),
      _ => null,
    };

/// The page for reading: every enabled block that has something to print, in order.
class EditionPage extends StatelessWidget {
  const EditionPage({super.key, required this.data, required this.strings, required this.blocks, this.controller, this.bottomPadding = 22});
  final EditionData data;
  final ReceiptStrings strings;

  /// Enabled block ids in edition order.
  final List<String> blocks;
  final ScrollController? controller;

  /// Room at the end of the page for floating commands.
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: Paper.card,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SingleChildScrollView(
            controller: controller,
            padding: EdgeInsets.fromLTRB(18, 16, 18, bottomPadding),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final id in blocks) ?blockSection(id, data, strings),
            ]),
          ),
        ),
      );
}

Widget _section(String title, {String? right}) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(height: 2, color: Paper.ink),
        const SizedBox(height: 5),
        Row(children: [
          Text(title.toUpperCase(), style: Paper.label()),
          const Spacer(),
          if (right != null) Flexible(child: Text(right, textAlign: TextAlign.right, style: Paper.body(11).copyWith(color: Paper.soft))),
        ]),
      ]),
    );

String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

Widget _masthead(EditionData data, ReceiptStrings s) {
  final d = data.date;
  final number = d.difference(DateTime(d.year)).inDays + 1;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [
      Text('${s['year']} I · ${s['number']} $number'.toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
      const Spacer(),
      Text(s['morning'].toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
    ]),
    FittedBox(fit: BoxFit.scaleDown, child: Text(data.title, style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 40, height: 1.15, color: Paper.ink))),
    Container(height: 3, color: Paper.ink),
    const SizedBox(height: 2),
    Container(height: 1, color: Paper.ink),
    const SizedBox(height: 5),
    Text('${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}'.toUpperCase(), textAlign: TextAlign.center, style: Paper.label().copyWith(fontSize: 9.5)),
    if (data.headline) ...[
      const SizedBox(height: 10),
      Container(height: 1, color: Paper.ink),
      const SizedBox(height: 8),
      Text(buildHeadline(data, s).title, textAlign: TextAlign.center, style: Paper.head(26).copyWith(height: 1.05)),
      if (buildHeadline(data, s).dek.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(buildHeadline(data, s).dek, textAlign: TextAlign.center, style: Paper.body(12.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
        ),
    ],
  ]);
}

Widget _weather(EditionData data, ReceiptStrings s) {
  final first = data.weather.first;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(s['weather'], right: '${s['sunrise']} ${first.sunrise} · ${s['sunset']} ${first.sunset}'),
    for (final w in data.weather) ...[
      Row(children: [
        SizedBox(width: 44, height: 40, child: CustomPaint(painter: _Icon(w.code, 40))),
        const SizedBox(width: 10),
        Text('${w.maxTemperature}°', style: Paper.head(34)),
        const SizedBox(width: 6),
        Text('/ ${w.minTemperature}°', style: Paper.body(15).copyWith(color: Paper.soft)),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(w.place.name.toUpperCase(), style: Paper.label()),
          Text(s.weatherName(w.code), style: Paper.body(12).copyWith(color: Paper.soft)),
        ]),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        for (final part in w.parts)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Paper.rule))),
              child: Row(children: [
                Text(part.part.short, style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
                const SizedBox(width: 4),
                SizedBox(width: 16, height: 16, child: CustomPaint(painter: _Icon(part.code, 16, isDay: part.isDay))),
                const SizedBox(width: 4),
                Text('${part.temperature}°', style: Paper.body(13).copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
      ]),
    ],
    if (airAndMoonLines(data, s).isNotEmpty) ...[
      const SizedBox(height: 8),
      Container(height: 1, color: Paper.rule),
      const SizedBox(height: 5),
      for (final line in airAndMoonLines(data, s)) Text(line, style: Paper.body(11.5).copyWith(color: Paper.soft)),
    ],
  ]);
}

Widget _agenda(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['agenda'], right: data.events.isEmpty ? null : '${data.events.length} ${data.events.length == 1 ? s['event'] : s['events']}'),
      if (data.events.isEmpty) Text(s['noEvents'], style: Paper.body(13).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
      for (final e in data.events.take(8))
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 48, child: Text(e.allDay ? s['allDay'] : _hm(e.start), style: Paper.body(12.5).copyWith(fontWeight: FontWeight.w700))),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: e.title, style: Paper.body(13).copyWith(fontWeight: FontWeight.w600)),
                if (e.location != null) TextSpan(text: '  ${e.location}', style: Paper.body(11.5).copyWith(color: Paper.soft)),
              ])),
            ),
          ]),
        ),
    ]);

Widget _birthdays(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['birthdays']),
      Text(s['birthdayToday'], style: Paper.body(11.5).copyWith(color: Paper.soft)),
      const SizedBox(height: 4),
      for (final name in data.birthdays.take(6)) Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(name, style: Paper.head(15.5))),
    ]);

Widget _tomorrow(EditionData data, ReceiptStrings s) {
  final day = data.date.add(const Duration(days: 1));
  final w = data.tomorrowWeather;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(s['tomorrow'], right: '${s.days[day.weekday - 1]} ${day.day}'),
    if (w != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          CustomPaint(size: const Size(24, 24), painter: _Icon(w.code, 24)),
          const SizedBox(width: 8),
          Text('${w.maxTemperature}° / ${w.minTemperature}°', style: Paper.body(14).copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          Flexible(
            child: Text(
              '${s.weatherName(w.code)}${w.rainProbability >= 30 ? ' · ${s['rain']} ${w.rainProbability}%' : ''}',
              textAlign: TextAlign.right,
              style: Paper.body(11.5).copyWith(color: Paper.soft),
            ),
          ),
        ]),
      ),
    if (data.tomorrowEvents.isEmpty) Text(s['freeDay'], style: Paper.body(12.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    for (final e in data.tomorrowEvents.take(4))
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 48, child: Text(e.allDay ? s['allDay'] : _hm(e.start), style: Paper.body(12).copyWith(fontWeight: FontWeight.w700))),
          Expanded(child: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.body(12.5))),
        ]),
      ),
  ]);
}

Widget _reminders(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['reminders']),
      for (final r in data.reminders.take(6))
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 3, right: 7), decoration: BoxDecoration(border: Border.all(color: Paper.ink, width: 1.2))),
            Expanded(child: Text(r.title, style: Paper.body(12.5))),
          ]),
        ),
    ]);

Widget _mail(EditionData data, ReceiptStrings s) {
  String count(int n) => '$n ${n == 1 ? s['unreadOne'] : s['unread']}';
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(s['mail'], right: count(data.mail.fold<int>(0, (n, m) => n + m.unread))),
    for (final box in data.mail) ...[
      if (data.mail.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          child: Row(children: [
            Expanded(child: Text(box.account.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.label(Paper.soft).copyWith(fontSize: 9.5))),
            Text(count(box.unread), style: Paper.body(11).copyWith(color: Paper.soft)),
          ]),
        ),
      if (box.messages.isEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(s['noMail'], style: Paper.body(12.5).copyWith(fontStyle: FontStyle.italic))),
      for (final m in box.messages)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(m.from, maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.label().copyWith(fontSize: 10)),
            const SizedBox(height: 1),
            Text(m.subject.isEmpty ? '—' : m.subject, maxLines: 2, overflow: TextOverflow.ellipsis, style: Paper.body(12.5)),
          ]),
        ),
    ],
  ]);
}

Widget _news(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['news']),
      for (final sec in data.news)
        if (sec.items.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 2, bottom: 4), child: Text(sec.title.toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9.5))),
          for (final item in sec.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(item.title, style: Paper.head(16.5)),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${item.source.toUpperCase()}  ', style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
                    TextSpan(text: item.lead, style: Paper.body(12).copyWith(color: Paper.soft)),
                  ]),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),
        ],
    ]);

Widget _wikipedia(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['wikipedia']),
      if (data.picture != null) ...[
        // Grey, like the dots on the paper.
        ColorFiltered(
          colorFilter: const ColorFilter.matrix([0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0]),
          child: Image.memory(data.picture!.bytes, fit: BoxFit.fitWidth, gaplessPlayback: true),
        ),
        const SizedBox(height: 4),
        if (data.picture!.caption.isNotEmpty) Text(data.picture!.caption, maxLines: 3, overflow: TextOverflow.ellipsis, style: Paper.body(11.5)),
        Text(data.picture!.credit, maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.body(10).copyWith(color: Paper.soft)),
        const SizedBox(height: 10),
      ],
      if (data.featured != null) ...[
        Text(s['featured'].toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 3),
        Text(data.featured!.title, style: Paper.head(16)),
        const SizedBox(height: 3),
        Text(data.featured!.extract, maxLines: 7, overflow: TextOverflow.ellipsis, style: Paper.body(12.5)),
        const SizedBox(height: 10),
      ],
      if (data.onThisDay.isNotEmpty) ...[
        Text(s['onThisDay'].toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 4),
        for (final e in data.onThisDay)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 44, child: Text('${e.year}', style: Paper.body(12.5).copyWith(fontWeight: FontWeight.w700))),
              Expanded(child: Text(e.text, style: Paper.body(12.5))),
            ]),
          ),
      ],
      if (data.inTheNews.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(s['inTheNews'].toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 3),
        for (final n in data.inTheNews) Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('· $n', style: Paper.body(12))),
      ],
      if (data.mostRead.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(s['mostRead'].toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 3),
        Text(data.mostRead.join(' · '), style: Paper.body(12)),
      ],
    ]);

Widget _countdowns(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['countdowns']),
      for (final (title, days) in data.countdowns.take(4))
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [
            SizedBox(
              width: 84,
              child: Text(days == 0 ? s['todayIsTheDay'].toUpperCase() : '$days ${days == 1 ? s['day1'] : s['days']}', style: Paper.body(13).copyWith(fontWeight: FontWeight.w700)),
            ),
            Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.body(13))),
          ]),
        ),
    ]);

Widget _riddle(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['riddle']),
      Text(data.riddle!.question, style: Paper.head(15.5)),
      if (data.previousRiddle != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('${s['yesterdayAnswer']}: ${data.previousRiddle!.answer}', style: Paper.body(12).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
        ),
    ]);

Widget _notes(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['notes']),
      for (var i = 0; i < data.noteLines; i++) Padding(padding: const EdgeInsets.only(top: 22), child: Container(height: 1, color: Paper.rule)),
    ]);

Widget _bins(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['bins']),
      Text('${s['binsTonight']}: ${data.bins.join(', ')}', style: Paper.head(15)),
    ]);

Widget _rates(EditionData data, ReceiptStrings s) {
  final r = data.rates!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(s['rates'], right: '${s['ratesSource']} ${r.date.day}/${r.date.month}'),
    for (final x in r.rates)
      Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(children: [
          Text('${r.base}/${x.currency}', style: Paper.body(13).copyWith(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(
            '${x.value.toStringAsFixed(x.value >= 100 ? 2 : 4)} ${x.previous == null || (x.value - x.previous!).abs() < 0.00005 ? '=' : (x.value > x.previous! ? '▲' : '▼')}',
            style: Paper.body(13).copyWith(fontWeight: FontWeight.w700),
          ),
        ]),
      ),
  ]);
}

Widget _strikes(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['strikes']),
      for (final x in data.strikes.take(5))
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 52, child: Text('${s.days[x.start.weekday - 1].substring(0, 3)} ${x.start.day}', style: Paper.body(12.5).copyWith(fontWeight: FontWeight.w700))),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${x.sector} · ${x.national ? x.relevance : x.region}', style: Paper.body(12.5).copyWith(fontWeight: FontWeight.w600)),
                Text(x.mode.toLowerCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.body(11).copyWith(color: Paper.soft)),
              ]),
            ),
          ]),
        ),
    ]);

Widget _wordSearch(EditionData data, ReceiptStrings s) {
  final w = data.wordSearch!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(s['wordsearch'], right: '${s['theme']}: ${w.theme}'),
    AspectRatio(
      aspectRatio: 1,
      child: GridView.count(
        crossAxisCount: w.size,
        physics: const NeverScrollableScrollPhysics(),
        children: [for (final c in w.letters) Center(child: Text(c, style: Paper.body(13).copyWith(fontWeight: FontWeight.w700, fontFamily: Fonts.ui)))],
      ),
    ),
    const SizedBox(height: 6),
    Wrap(spacing: 12, runSpacing: 2, children: [for (final p in w.words) Text(p.word, style: Paper.body(11.5).copyWith(fontFamily: Fonts.ui, fontWeight: FontWeight.w600))]),
  ]);
}

Widget _maze(EditionData data, ReceiptStrings s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(s['maze']),
      AspectRatio(aspectRatio: data.maze!.width / data.maze!.height, child: CustomPaint(painter: _MazePainter(data.maze!))),
    ]);

class _MazePainter extends CustomPainter {
  _MazePainter(this.m);
  final Maze m;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / m.width;
    final p = Paint()
      ..color = Paper.ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.square;
    for (var r = 0; r < m.height; r++) {
      for (var c = 0; c < m.width; c++) {
        final i = r * m.width + c;
        if (r == 0 && c != 0) canvas.drawLine(Offset(c * cell, 0), Offset((c + 1) * cell, 0), p);
        if (c == 0) canvas.drawLine(Offset(0, r * cell), Offset(0, (r + 1) * cell), p);
        if (!m.right[i] && !(r == m.height - 1 && c == m.width - 1)) canvas.drawLine(Offset((c + 1) * cell, r * cell), Offset((c + 1) * cell, (r + 1) * cell), p);
        if (!m.down[i]) canvas.drawLine(Offset(c * cell, (r + 1) * cell), Offset((c + 1) * cell, (r + 1) * cell), p);
      }
    }
  }

  @override
  bool shouldRepaint(_MazePainter old) => old.m != m;
}

Widget _game(EditionData data, ReceiptStrings s) {
  final sudoku = data.sudoku!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(s['sudoku'], right: s['level.${sudoku.level.name}']),
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 170, child: Container(color: Colors.white, child: SudokuGrid(puzzle: sudoku.puzzle))),
      const SizedBox(width: 14),
      if (data.previousSudoku != null)
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s['solution'].toUpperCase(), style: Paper.label(Paper.soft).copyWith(fontSize: 9)),
            const SizedBox(height: 4),
            SizedBox(width: 92, child: Container(color: Colors.white, child: SudokuGrid(puzzle: data.previousSudoku!.solution))),
          ]),
        ),
    ]),
  ]);
}

Widget _footer(EditionData data, ReceiptStrings s) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(height: 1, color: Paper.rule),
        const SizedBox(height: 6),
        Text('${s['sources']}: ${data.sources.join(', ')}', textAlign: TextAlign.center, style: Paper.body(10.5).copyWith(color: Paper.soft)),
      ]),
    );

class _Icon extends CustomPainter {
  _Icon(this.code, this.size, {this.isDay = true});
  final int code;
  final double size;
  final bool isDay;

  @override
  void paint(Canvas canvas, Size s) => drawWeatherIcon(canvas, code, Offset.zero, size, isDay: isDay);

  @override
  bool shouldRepaint(_Icon old) => old.code != code || old.isDay != isDay;
}

/// Enabled, printable block ids in edition order.
List<String> pageBlocks(EditionLayout layout, BlockCatalogue catalogue) => [for (final s in layout.printable(catalogue)) s.blockId];
