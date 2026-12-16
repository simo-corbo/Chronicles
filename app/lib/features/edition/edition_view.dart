import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter/material.dart';

import '../games/chess_board.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/halftone.dart';
import '../../receipt/blocks.dart' show airAndMoonLines, quoteChange, quotePrice, weatherDetailLines;
import '../../receipt/marks.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/headline.dart';
import '../../receipt/template.dart';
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

/// The page's typography for a receipt template: the same choices the printout makes
/// (masthead, headline and body fonts, how sections open), drawn as vectors.
class PaperStyle {
  const PaperStyle(this.template, {this.number});
  final ReceiptTemplate template;

  /// Section number (numbered templates).
  final int? number;

  static const newspaper = PaperStyle(Templates.newspaper);

  PaperStyle numbered(int n) => PaperStyle(template, number: n);

  double get _k => template.textScale;

  TextStyle label([Color c = Paper.ink]) => switch (template.labelFont) {
        Fonts.text => TextStyle(fontFamily: Fonts.text, fontSize: 11 * _k, fontWeight: FontWeight.w600, color: c),
        Fonts.receipt => TextStyle(fontFamily: Fonts.ui, fontSize: 10.5 * _k, fontWeight: FontWeight.w700, letterSpacing: 0.3, color: c),
        _ => TextStyle(fontFamily: Fonts.ui, fontSize: 10 * _k, letterSpacing: 1.7, fontWeight: FontWeight.w700, color: c),
      };

  TextStyle head(double size) {
    size *= _k;
    if (template.displayTitles) return TextStyle(fontFamily: Fonts.display, fontWeight: FontWeight.w800, fontSize: size * 1.05, height: 1.08, color: Paper.ink);
    return switch (template.headlineFont) {
      Fonts.label => TextStyle(fontFamily: Fonts.label, fontWeight: FontWeight.w700, fontSize: size * 1.08, height: 1.02, color: Paper.ink),
      Fonts.receipt => TextStyle(fontFamily: Fonts.ui, fontWeight: FontWeight.w700, fontSize: size * 0.95, height: 1.15, letterSpacing: -size * 0.01, color: Paper.ink),
      _ => Paper.head(size),
    };
  }

  /// The newspaper reads in the serif on the page even though it prints in the sans,
  /// unless the reader chose the sans.
  TextStyle body([double size = 13]) {
    size *= _k;
    if (template.sansBody) return TextStyle(fontFamily: Fonts.ui, fontSize: size * 0.95, height: 1.4, color: Paper.ink);
    return template.serifBody || template.bodyFont == Fonts.receipt && template.masthead == MastheadKind.gazette
        ? Paper.body(size)
        : (template.bodyFont == Fonts.receipt ? TextStyle(fontFamily: Fonts.ui, fontSize: size * 0.95, height: 1.4, color: Paper.ink) : Paper.body(size));
  }
}

/// Section content for one block, or null when there is nothing to print today.
Widget? blockSection(String id, EditionData data, ReceiptStrings s, [PaperStyle st = PaperStyle.newspaper]) => switch (id) {
      'masthead' => _masthead(data, s, st),
      'weather' => data.weather.isEmpty ? null : _weather(data, s, st),
      'agenda' => _agenda(data, s, st),
      'reminders' => data.reminders.isEmpty ? null : _reminders(data, s, st),
      'birthdays' => data.birthdays.isEmpty ? null : _birthdays(data, s, st),
      'tomorrow' => data.tomorrowWeather == null && data.tomorrowEvents.isEmpty ? null : _tomorrow(data, s, st),
      'news' => data.news.every((x) => x.items.isEmpty) ? null : _news(data, s, st),
      'wikipedia' => data.featured == null && data.onThisDay.isEmpty && data.mostRead.isEmpty && data.picture == null ? null : _wikipedia(data, s, st),
      'countdowns' => data.countdowns.isEmpty ? null : _countdowns(data, s, st),
      'notes' => data.noteLines <= 0 ? null : _notes(data, s, st),
      'riddle' => data.riddle == null ? null : _riddle(data, s, st),
      'curiosities' => data.didYouKnow.isEmpty ? null : _curiosities(data, s, st),
      'bins' => data.bins.isEmpty ? null : _bins(data, s, st),
      'rates' => data.rates == null || data.rates!.rates.isEmpty ? null : _rates(data, s, st),
      'stocks' => data.quotes.isEmpty ? null : _stocks(data, s, st),
      'strikes' => data.strikes.isEmpty ? null : _strikes(data, s, st),
      'game' => switch ([
          if (data.chess != null) _chess(data, s, st),
          if (data.wordSearch != null) _wordSearch(data, s, st),
          if (data.maze != null) _maze(data, s, st),
          if (data.sudoku != null) _game(data, s, st),
          if (data.nonogram != null) _nonogram(data, s, st),
        ]) {
          [] => null,
          [final one] => one,
          // Several games: one under the other (the reader lays out each on its own).
          final many => Column(key: const ValueKey('games'), crossAxisAlignment: CrossAxisAlignment.stretch, children: many),
        },
      'mail' => data.mail.isEmpty ? null : _mail(data, s, st),
      'footer' => data.sources.isEmpty ? null : _footer(data, s, st),
      'quote' => data.quote == null && data.word == null ? null : _quote(data, s, st),
      'almanac' => data.saints.isEmpty && data.horoscope == null ? null : _almanac(data, s, st),
      'fuel' => data.fuel == null ? null : _fuel(data, s, st),
      _ => null,
    };

/// The page for reading: every enabled block that has something to print, in order.
class EditionPage extends StatelessWidget {
  const EditionPage({super.key, required this.data, required this.strings, required this.blocks, this.controller, this.bottomPadding = 22, this.template = Templates.newspaper, this.preview = false});

  /// A thumbnail: no scrolling, no shadow (the caller frames and clips it).
  final bool preview;

  /// The receipt template the page follows.
  final ReceiptTemplate template;
  final EditionData data;
  final ReceiptStrings strings;

  /// Enabled block ids in edition order.
  final List<String> blocks;
  final ScrollController? controller;

  /// Room at the end of the page for floating commands.
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    // Sections are numbered as they appear: blocks with nothing today take no number.
    final sections = <Widget>[];
    var n = 0;
    for (final id in blocks) {
      final section = blockSection(id, data, strings, PaperStyle(template, number: n + 1));
      if (section == null) continue;
      sections.add(section);
      if (id != 'masthead' && id != 'footer') n++;
    }
    final page = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections);
    if (preview) {
      return ColoredBox(
        color: Paper.sheet,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 0), child: page),
        ),
      );
    }
    return DecoratedBox(
      decoration: Paper.card,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SingleChildScrollView(controller: controller, padding: EdgeInsets.fromLTRB(18, 16, 18, bottomPadding), child: page),
      ),
    );
  }
}

Widget _section(PaperStyle st, String title, {String? right}) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: switch (st.template.section) {
        SectionKind.reversed => Container(
            color: Paper.ink,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(children: [
              Text(title.toUpperCase(), style: const TextStyle(fontFamily: Fonts.label, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1.6, color: Paper.sheet)),
              const Spacer(),
              if (right != null) Flexible(child: Text(right.toUpperCase(), textAlign: TextAlign.right, style: const TextStyle(fontFamily: Fonts.label, fontSize: 10, letterSpacing: 1, color: Paper.sheet))),
            ]),
          ),
        SectionKind.numbered => Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text('${st.number == null ? '' : '${st.number}  '}$title', style: Paper.head(17)),
            const Spacer(),
            if (right != null) Flexible(child: Text(right, textAlign: TextAlign.right, style: Paper.body(11).copyWith(fontStyle: FontStyle.italic, color: Paper.soft))),
          ]),
        SectionKind.plain => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(height: 1, color: Paper.ink),
            const SizedBox(height: 6),
            Row(children: [
              Text(title, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 15, fontWeight: FontWeight.w700, color: Paper.ink)),
              const Spacer(),
              if (right != null) Flexible(child: Text(right, textAlign: TextAlign.right, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 11, color: Paper.soft))),
            ]),
          ]),
        SectionKind.ruledCaps => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(height: 2, color: Paper.ink),
            const SizedBox(height: 5),
            Row(children: [
              Text(title.toUpperCase(), style: st.label()),
              const Spacer(),
              if (right != null) Flexible(child: Text(right, textAlign: TextAlign.right, style: st.body(11).copyWith(color: Paper.soft))),
            ]),
          ]),
      },
    );

String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// The cover under the headline: the photo or painting of the day in grey, or the sky
/// as dots, like on the printout.
Widget _sky(EditionData data, ReceiptStrings s, {double height = 92, String? caption}) {
  final w = data.weather.firstOrNull, pic = data.coverPicture;
  if (pic != null) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ColorFiltered(
          colorFilter: const ColorFilter.matrix([0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0]),
          child: Image.memory(pic.bytes, fit: BoxFit.fitWidth, gaplessPlayback: true),
        ),
        const SizedBox(height: 4),
        Text(pic.caption, maxLines: 2, overflow: TextOverflow.ellipsis, style: Paper.body(11).copyWith(fontStyle: FontStyle.italic)),
        Text(pic.credit, maxLines: 1, overflow: TextOverflow.ellipsis, style: Paper.body(10).copyWith(color: Paper.soft)),
      ]),
    );
  }
  if (!data.skyPicture || w == null) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(height: height, child: Halftone(density: Skies.forCode(w.code), pitch: 5, color: Paper.ink)),
      const SizedBox(height: 4),
      Text(caption ?? '${s.weatherName(w.code)} · ${w.place.name}', textAlign: TextAlign.right, style: Paper.body(10.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    ]),
  );
}

Widget _masthead(EditionData data, ReceiptStrings s, PaperStyle st) => switch (st.template.masthead) {
      MastheadKind.journal => _journal(data, s, st),
      MastheadKind.tabloid => _tabloid(data, s, st),
      MastheadKind.plain => _plainTitle(data, s, st),
      MastheadKind.gazette => _gazette(data, s, st),
    };

String _dateText(ReceiptStrings s, DateTime d) => '${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}';

Widget _journal(EditionData data, ReceiptStrings s, PaperStyle st) {
  final d = data.date, h = buildHeadline(data, s);
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text('${data.title} · ${s['number']} ${d.difference(DateTime(d.year)).inDays + 1} · ${_dateText(s, d)}',
        textAlign: TextAlign.center, style: Paper.body(10.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    const SizedBox(height: 4),
    Container(height: 1, color: Paper.ink),
    const SizedBox(height: 14),
    Text(data.headline ? h.title : data.title, textAlign: TextAlign.center, style: Paper.head(24)),
    const SizedBox(height: 6),
    Text(s['morning'], textAlign: TextAlign.center, style: Paper.body(12)),
    if (data.headline && h.dek.isNotEmpty) ...[
      const SizedBox(height: 12),
      Text(s['abstract'], textAlign: TextAlign.center, style: Paper.head(13)),
      const SizedBox(height: 3),
      Text(h.dek, textAlign: TextAlign.justify, style: Paper.body(12).copyWith(fontStyle: FontStyle.italic)),
    ],
    if (data.weather.isNotEmpty || data.coverPicture != null)
      _sky(data, s, height: 80, caption: data.weather.isEmpty ? null : '${s['figure']} 1: ${s.weatherName(data.weather.first.code)}, ${data.weather.first.place.name}, ${data.weather.first.maxTemperature}° / ${data.weather.first.minTemperature}°.'),
  ]);
}

Widget _tabloid(EditionData data, ReceiptStrings s, PaperStyle st) {
  final d = data.date, h = buildHeadline(data, s);
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Container(
      color: Paper.ink,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(data.title.toUpperCase(), style: const TextStyle(fontFamily: Fonts.label, fontWeight: FontWeight.w700, fontSize: 38, height: 1, letterSpacing: 1, color: Paper.sheet)),
      ),
    ),
    const SizedBox(height: 5),
    Row(children: [
      Flexible(child: Text(_dateText(s, d).toUpperCase(), maxLines: 1, overflow: TextOverflow.clip, style: const TextStyle(fontFamily: Fonts.label, fontSize: 10, letterSpacing: 1.2, color: Paper.ink))),
      const SizedBox(width: 8),
      Text('${s['number']} ${d.difference(DateTime(d.year)).inDays + 1}', style: const TextStyle(fontFamily: Fonts.label, fontSize: 10, letterSpacing: 1.2, color: Paper.ink)),
    ]),
    const SizedBox(height: 4),
    Container(height: 3, color: Paper.ink),
    if (data.headline) ...[
      const SizedBox(height: 8),
      Text(h.title.toUpperCase(), style: const TextStyle(fontFamily: Fonts.label, fontWeight: FontWeight.w700, fontSize: 34, height: 1.0, color: Paper.ink)),
      if (h.dek.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(h.dek, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 12.5, fontWeight: FontWeight.w600, color: Paper.ink))),
    ],
    _sky(data, s, height: 120),
  ]);
}

Widget _plainTitle(EditionData data, ReceiptStrings s, PaperStyle st) {
  final h = buildHeadline(data, s);
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text(data.title, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 22, fontWeight: FontWeight.w800, color: Paper.ink)),
    Text(_dateText(s, data.date), style: const TextStyle(fontFamily: Fonts.ui, fontSize: 12, color: Paper.soft)),
    if (data.headline) ...[
      const SizedBox(height: 10),
      Text(h.title, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 20, fontWeight: FontWeight.w700, height: 1.15, color: Paper.ink)),
      if (h.dek.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(h.dek, style: const TextStyle(fontFamily: Fonts.ui, fontSize: 12.5, color: Paper.ink))),
    ],
  ]);
}

Widget _gazette(EditionData data, ReceiptStrings s, PaperStyle st) {
  final d = data.date;
  final number = d.difference(DateTime(d.year)).inDays + 1;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [
      Flexible(child: Text('${s['year']} I · ${s['number']} $number'.toUpperCase(), maxLines: 1, overflow: TextOverflow.clip, style: st.label(Paper.soft).copyWith(fontSize: 9))),
      const SizedBox(width: 8),
      Flexible(child: Text(s['morning'].toUpperCase(), maxLines: 1, overflow: TextOverflow.clip, textAlign: TextAlign.right, style: st.label(Paper.soft).copyWith(fontSize: 9))),
    ]),
    FittedBox(fit: BoxFit.scaleDown, child: Text(data.title, style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 40, height: 1.15, color: Paper.ink))),
    Container(height: 3, color: Paper.ink),
    const SizedBox(height: 2),
    Container(height: 1, color: Paper.ink),
    const SizedBox(height: 5),
    Text('${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}'.toUpperCase(), textAlign: TextAlign.center, style: st.label().copyWith(fontSize: 9.5)),
    if (data.headline) ...[
      const SizedBox(height: 10),
      Container(height: 1, color: Paper.ink),
      const SizedBox(height: 8),
      Text(buildHeadline(data, s).title, textAlign: TextAlign.center, style: st.head(26).copyWith(height: 1.05)),
      if (buildHeadline(data, s).dek.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(buildHeadline(data, s).dek, textAlign: TextAlign.center, style: st.body(12.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
        ),
    ],
    _sky(data, s),
  ]);
}

Widget _weather(EditionData data, ReceiptStrings s, PaperStyle st) {
  final first = data.weather.first;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['weather'], right: '${s['sunrise']} ${first.sunrise} · ${s['sunset']} ${first.sunset}'),
    for (final w in data.weather) ...[
      Row(children: [
        SizedBox(width: 44, height: 40, child: CustomPaint(painter: _Icon(w.code, 40))),
        const SizedBox(width: 10),
        Text('${w.maxTemperature}°', style: st.head(34)),
        const SizedBox(width: 6),
        Text('/ ${w.minTemperature}°', style: st.body(15).copyWith(color: Paper.soft)),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(w.place.name.toUpperCase(), style: st.label()),
          Text(s.weatherName(w.code), style: st.body(12).copyWith(color: Paper.soft)),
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
                Text(part.part.short, style: st.label(Paper.soft).copyWith(fontSize: 9)),
                const SizedBox(width: 4),
                SizedBox(width: 16, height: 16, child: CustomPaint(painter: _Icon(part.code, 16, isDay: part.isDay))),
                const SizedBox(width: 4),
                Text('${part.temperature}°', style: st.body(13).copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
      ]),
    ],
    if ([...weatherDetailLines(data, s), ...airAndMoonLines(data, s)] case final notes when notes.isNotEmpty) ...[
      const SizedBox(height: 8),
      Container(height: 1, color: Paper.rule),
      const SizedBox(height: 5),
      for (final line in notes) Text(line, style: st.body(11.5).copyWith(color: Paper.soft)),
    ],
  ]);
}

Widget _agenda(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['agenda'], right: data.events.isEmpty ? null : '${data.events.length} ${data.events.length == 1 ? s['event'] : s['events']}'),
      if (data.events.isEmpty) Text(s['noEvents'], style: st.body(13).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
      for (final e in data.events.take(8))
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 48, child: Text(e.allDay ? s['allDay'] : _hm(e.start), style: st.body(12.5).copyWith(fontWeight: FontWeight.w700))),
            // The calendar's mark, if it has one.
            if (CalendarMark.byName(data.calendarMarks[e.calendar]) case final mark?)
              Padding(padding: const EdgeInsets.only(top: 4, right: 6), child: CustomPaint(size: const Size(9, 9), painter: MarkPainter(mark))),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: e.title, style: st.body(13).copyWith(fontWeight: FontWeight.w600)),
                if (data.agendaDetails && !e.allDay) TextSpan(text: '  ${s['until']} ${_hm(e.end)}', style: st.body(11.5).copyWith(color: Paper.soft)),
                if (data.agendaDetails && e.location != null) TextSpan(text: '  ${e.location}', style: st.body(11.5).copyWith(color: Paper.soft)),
              ])),
            ),
          ]),
        ),
    ]);

Widget _birthdays(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['birthdays']),
      Text(s['birthdayToday'], style: st.body(11.5).copyWith(color: Paper.soft)),
      const SizedBox(height: 4),
      for (final name in data.birthdays.take(6)) Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(name, style: st.head(15.5))),
    ]);

Widget _tomorrow(EditionData data, ReceiptStrings s, PaperStyle st) {
  final day = data.date.add(const Duration(days: 1));
  final w = data.tomorrowWeather;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['tomorrow'], right: '${s.days[day.weekday - 1]} ${day.day}'),
    if (w != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          CustomPaint(size: const Size(24, 24), painter: _Icon(w.code, 24)),
          const SizedBox(width: 8),
          Text('${w.maxTemperature}° / ${w.minTemperature}°', style: st.body(14).copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          Flexible(
            child: Text(
              '${s.weatherName(w.code)}${w.rainProbability >= 30 ? ' · ${s['rain']} ${w.rainProbability}%' : ''}',
              textAlign: TextAlign.right,
              style: st.body(11.5).copyWith(color: Paper.soft),
            ),
          ),
        ]),
      ),
    if (data.tomorrowEvents.isEmpty) Text(s['freeDay'], style: st.body(12.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    for (final e in data.tomorrowEvents.take(4))
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 48, child: Text(e.allDay ? s['allDay'] : _hm(e.start), style: st.body(12).copyWith(fontWeight: FontWeight.w700))),
          Expanded(child: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: st.body(12.5))),
        ]),
      ),
  ]);
}

Widget _reminders(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['reminders']),
      for (final r in data.reminders.take(6))
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 3, right: 7), decoration: BoxDecoration(border: Border.all(color: Paper.ink, width: 1.2))),
            Expanded(child: Text(r.title, style: st.body(12.5))),
          ]),
        ),
    ]);

Widget _mail(EditionData data, ReceiptStrings s, PaperStyle st) {
  String count(int n) => '$n ${n == 1 ? s['unreadOne'] : s['unread']}';
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['mail'], right: count(data.mail.fold<int>(0, (n, m) => n + m.unread))),
    for (final box in data.mail) ...[
      if (data.mail.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          child: Row(children: [
            Expanded(child: Text(box.account.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: st.label(Paper.soft).copyWith(fontSize: 9.5))),
            Text(count(box.unread), style: st.body(11).copyWith(color: Paper.soft)),
          ]),
        ),
      if (box.messages.isEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(s['noMail'], style: st.body(12.5).copyWith(fontStyle: FontStyle.italic))),
      for (final m in box.messages)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(m.from, maxLines: 1, overflow: TextOverflow.ellipsis, style: st.label().copyWith(fontSize: 10)),
            if (data.mailSubjects) ...[
              const SizedBox(height: 1),
              Text(m.subject.isEmpty ? '—' : m.subject, maxLines: 2, overflow: TextOverflow.ellipsis, style: st.body(12.5)),
            ],
          ]),
        ),
    ],
  ]);
}

Widget _news(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['news']),
      for (final sec in data.news)
        if (sec.items.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 2, bottom: 4), child: Text(sec.title.toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9.5))),
          for (final item in sec.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(item.title, style: st.head(16.5)),
                if (!data.newsTitlesOnly) ...[
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${item.source.toUpperCase()}  ', style: st.label(Paper.soft).copyWith(fontSize: 9)),
                    TextSpan(text: item.lead, style: st.body(12).copyWith(color: Paper.soft)),
                  ]),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                ],
              ]),
            ),
        ],
    ]);

Widget _wikipedia(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['wikipedia']),
      if (data.picture != null) ...[
        // Grey, like the dots on the paper.
        ColorFiltered(
          colorFilter: const ColorFilter.matrix([0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0]),
          child: Image.memory(data.picture!.bytes, fit: BoxFit.fitWidth, gaplessPlayback: true),
        ),
        const SizedBox(height: 4),
        if (data.picture!.caption.isNotEmpty) Text(data.picture!.caption, maxLines: 3, overflow: TextOverflow.ellipsis, style: st.body(11.5)),
        Text(data.picture!.credit, maxLines: 1, overflow: TextOverflow.ellipsis, style: st.body(10).copyWith(color: Paper.soft)),
        const SizedBox(height: 10),
      ],
      if (data.featured != null) ...[
        Text(s['featured'].toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 3),
        Text(data.featured!.title, style: st.head(16)),
        const SizedBox(height: 3),
        Text(data.featured!.extract, maxLines: 7, overflow: TextOverflow.ellipsis, style: st.body(12.5)),
        const SizedBox(height: 10),
      ],
      if (data.onThisDay.isNotEmpty) ...[
        Text(s['onThisDay'].toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 4),
        for (final e in data.onThisDay)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 44, child: Text('${e.year}', style: st.body(12.5).copyWith(fontWeight: FontWeight.w700))),
              Expanded(child: Text(e.text, style: st.body(12.5))),
            ]),
          ),
      ],
      if (data.inTheNews.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(s['inTheNews'].toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 3),
        for (final n in data.inTheNews) Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('· $n', style: st.body(12))),
      ],
      if (data.mostRead.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(s['mostRead'].toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9)),
        const SizedBox(height: 3),
        Text(data.mostRead.join(' · '), style: st.body(12)),
      ],
    ]);

Widget _countdowns(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['countdowns']),
      for (final (title, days) in data.countdowns.take(4))
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [
            SizedBox(
              width: 84,
              child: Text(days == 0 ? s['todayIsTheDay'].toUpperCase() : '$days ${days == 1 ? s['day1'] : s['days']}', style: st.body(13).copyWith(fontWeight: FontWeight.w700)),
            ),
            Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: st.body(13))),
          ]),
        ),
    ]);

Widget _riddle(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['riddle'], right: data.riddle!.source),
      Text(data.riddle!.question, style: st.head(15.5)),
      for (final (i, c) in data.riddle!.choices.indexed)
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text('${String.fromCharCode(65 + i)})  $c', style: st.body(12.5)),
        ),
      if (data.previousRiddle != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('${s['yesterdayAnswer']}: ${data.previousRiddle!.answer}', style: st.body(12).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
        ),
    ]);

Widget _curiosities(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['curiosities'], right: s['inEnglish']),
      for (final fact in data.didYouKnow.take(3)) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(fact, style: st.body(12.5))),
    ]);

Widget _notes(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['notes']),
      for (var i = 0; i < data.noteLines; i++) Padding(padding: const EdgeInsets.only(top: 22), child: Container(height: 1, color: Paper.rule)),
    ]);

Widget _bins(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['bins']),
      Text('${s['binsTonight']}: ${data.bins.join(', ')}', style: st.head(15)),
    ]);

Widget _rates(EditionData data, ReceiptStrings s, PaperStyle st) {
  final r = data.rates!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['rates'], right: '${s['ratesSource']} ${r.date.day}/${r.date.month}'),
    for (final x in r.rates)
      Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(children: [
          Text('${r.base}/${x.currency}', style: st.body(13).copyWith(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(
            '${x.value.toStringAsFixed(x.value >= 100 ? 2 : 4)} ${x.previous == null || (x.value - x.previous!).abs() < 0.00005 ? '=' : (x.value > x.previous! ? '▲' : '▼')}',
            style: st.body(13).copyWith(fontWeight: FontWeight.w700),
          ),
        ]),
      ),
  ]);
}

Widget _stocks(EditionData data, ReceiptStrings s, PaperStyle st) {
  final last = data.quotes.map((q) => q.time).reduce((a, b) => a.isAfter(b) ? a : b);
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['stocks'], right: '${s['stocksClose']} ${last.day}/${last.month}'),
    for (final q in data.quotes)
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Expanded(child: Text(q.pick.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: st.body(13).copyWith(fontWeight: FontWeight.w600))),
          SizedBox(width: 56, height: 14, child: CustomPaint(painter: Sparkline(q.closes, Paper.ink))),
          const SizedBox(width: 10),
          Text('${quotePrice(q.price, s.code)}  ${quoteChange(q, s.code)}', style: st.body(13).copyWith(fontWeight: FontWeight.w700)),
        ]),
      ),
  ]);
}

/// A month of closes as a thin line, ending on a dot.
class Sparkline extends CustomPainter {
  const Sparkline(this.series, this.color);
  final List<double> series;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.length < 2) return;
    final lo = series.reduce((a, b) => a < b ? a : b), hi = series.reduce((a, b) => a > b ? a : b);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    Offset at(int i) => Offset(size.width * i / (series.length - 1), size.height * (1 - (series[i] - lo) / span));
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < series.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = color..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(at(series.length - 1), 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(Sparkline old) => old.series != series || old.color != color;
}

Widget _strikes(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['strikes']),
      for (final x in data.strikes.take(5))
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 52, child: Text('${s.days[x.start.weekday - 1].substring(0, 3)} ${x.start.day}', style: st.body(12.5).copyWith(fontWeight: FontWeight.w700))),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${x.sector} · ${x.national ? x.relevance : x.region}', style: st.body(12.5).copyWith(fontWeight: FontWeight.w600)),
                Text(x.mode.toLowerCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: st.body(11).copyWith(color: Paper.soft)),
              ]),
            ),
          ]),
        ),
    ]);

Widget _wordSearch(EditionData data, ReceiptStrings s, PaperStyle st) {
  final w = data.wordSearch!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['wordsearch'], right: '${s['theme']}: ${w.theme}'),
    WordSearchView(puzzle: w),
    const SizedBox(height: 6),
    Wrap(spacing: 12, runSpacing: 2, children: [for (final p in w.words) Text(p.word, style: st.body(11.5).copyWith(fontFamily: Fonts.ui, fontWeight: FontWeight.w600))]),
  ]);
}

Widget _chess(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['chess'], right: s['mateIn${data.chess!.mateIn}']),
      Center(child: SizedBox(width: 260, child: ChessBoardView(squares: data.chess!.squares, coordinates: true))),
      const SizedBox(height: 8),
      Text(s['mateIn${data.chess!.mateIn}'], textAlign: TextAlign.center, style: st.body(13).copyWith(fontWeight: FontWeight.w600)),
      if (data.previousChess != null)
        Text('${s['chessYesterday']}: ${data.previousChess!.solution}', textAlign: TextAlign.center, style: st.body(11.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    ]);

Widget _maze(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['maze']),
      MazeView(maze: data.maze!),
    ]);

/// A maze drawn in ink, at its own proportions.
class MazeView extends StatelessWidget {
  const MazeView({super.key, required this.maze});
  final Maze maze;

  @override
  Widget build(BuildContext context) => AspectRatio(aspectRatio: maze.width / maze.height, child: CustomPaint(painter: _MazePainter(maze)));
}

/// A word search grid in ink.
class WordSearchView extends StatelessWidget {
  const WordSearchView({super.key, required this.puzzle, this.fontSize = 13});
  final WordSearch puzzle;
  final double fontSize;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(builder: (context, box) {
          final cell = box.maxWidth / puzzle.size;
          return Stack(children: [
            for (var i = 0; i < puzzle.letters.length; i++)
              Positioned(
                left: (i % puzzle.size) * cell,
                top: (i ~/ puzzle.size) * cell,
                width: cell,
                height: cell,
                child: Center(child: Text(puzzle.letters[i], style: TextStyle(fontFamily: Fonts.ui, fontSize: cell * 0.55, fontWeight: FontWeight.w700, color: Paper.ink))),
              ),
          ]);
        }),
      );
}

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

Widget _game(EditionData data, ReceiptStrings s, PaperStyle st) {
  final sudoku = data.sudoku!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['sudoku'], right: s['level.${sudoku.level.name}']),
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 170, child: Container(color: Colors.white, child: SudokuGrid(puzzle: sudoku.puzzle))),
      const SizedBox(width: 14),
      if (data.previousSudoku != null)
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s['solution'].toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9)),
            const SizedBox(height: 4),
            SizedBox(width: 92, child: Container(color: Colors.white, child: SudokuGrid(puzzle: data.previousSudoku!.solution))),
          ]),
        ),
    ]),
  ]);
}

Widget _footer(EditionData data, ReceiptStrings s, PaperStyle st) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(height: 1, color: Paper.rule),
        const SizedBox(height: 6),
        Text('${s['sources']}: ${data.sources.join(', ')}', textAlign: TextAlign.center, style: st.body(10.5).copyWith(color: Paper.soft)),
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

/// A calendar's mark on the page, in ink.
class MarkPainter extends CustomPainter {
  MarkPainter(this.mark, {this.color = Paper.ink});
  final CalendarMark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => mark.paint(canvas, Offset.zero & size, color);

  @override
  bool shouldRepaint(MarkPainter old) => old.mark != mark || old.color != color;
}

/// The masthead's logo on the page, in ink.
class LogoPainter extends CustomPainter {
  LogoPainter(this.logo);
  final MastheadLogo logo;

  @override
  void paint(Canvas canvas, Size size) => logo.paint(canvas, Offset.zero & size, Paper.ink);

  @override
  bool shouldRepaint(LogoPainter old) => old.logo != logo;
}

Widget _quote(EditionData data, ReceiptStrings s, PaperStyle st) {
  final q = data.quote, w = data.word;
  if (q != null) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['quote']),
      Text('«${q.text}»', style: st.body(14).copyWith(fontStyle: FontStyle.italic, height: 1.4)),
      if (q.author.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text('— ${q.author}', textAlign: TextAlign.right, style: st.label(Paper.soft))),
    ]);
  }
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['word'], right: s['wordEnglish']),
    Text(w!.word, style: st.head(20)),
    if (w.partOfSpeech.isNotEmpty) Text(w.partOfSpeech, style: st.body(11.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    const SizedBox(height: 3),
    Text(w.meaning, style: st.body(12.5)),
  ]);
}

Widget _almanac(EditionData data, ReceiptStrings s, PaperStyle st) {
  final h = data.horoscope;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['almanac']),
    if (data.saints.isNotEmpty) ...[
      Text(s['saints'].toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9.5)),
      const SizedBox(height: 2),
      Text(data.saints.take(4).join(' · '), style: st.body(12.5)),
      const SizedBox(height: 8),
    ],
    if (h != null) ...[
      Text('${s['horoscope']} · ${s['sign.${h.sign}']}'.toUpperCase(), style: st.label(Paper.soft).copyWith(fontSize: 9.5)),
      const SizedBox(height: 2),
      Text(h.text, style: st.body(12.5)),
      Text(s['horoscopeEnglish'], style: st.body(10.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    ],
  ]);
}

Widget _fuel(EditionData data, ReceiptStrings s, PaperStyle st) {
  final f = data.fuel!;
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _section(st, s['fuel'], right: f.region),
    for (final p in f.prices)
      Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(children: [
          Expanded(child: Text('${s['fuel.${p.fuel}']} ${s['fuel.${p.service}']}', style: st.body(12.5))),
          Text('${p.price.toStringAsFixed(3).replaceAll('.', s.code == 'it' ? ',' : '.')} ${p.fuel == 'Metano' ? s['fuelUnitKg'] : s['fuelUnit']}', style: st.body(12.5).copyWith(fontWeight: FontWeight.w700)),
        ]),
      ),
    Text(s['fuelSource'], style: st.body(10.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
  ]);
}

/// Where a nonogram's grid lies in a box: the clues take the top and left margins.
class NonogramGeometry {
  NonogramGeometry(this.n, Size size) {
    final rowClues = n.rows.fold(1, (m, r) => r.length > m ? r.length : m), colClues = n.columns.fold(1, (m, c) => c.length > m ? c.length : m);
    final across = n.width + rowClues * clueShare, down = n.height + colClues * clueShare;
    cell = size.width / across < size.height / down ? size.width / across : size.height / down;
    left = rowClues * clueShare * cell;
    top = colClues * clueShare * cell;
  }

  /// A clue takes this much of a cell's side.
  static const clueShare = 0.72;

  /// Width over height of the whole drawing, clues included.
  static double aspect(Nonogram n) {
    final rowClues = n.rows.fold(1, (m, r) => r.length > m ? r.length : m), colClues = n.columns.fold(1, (m, c) => c.length > m ? c.length : m);
    return (n.width + rowClues * clueShare) / (n.height + colClues * clueShare);
  }

  final Nonogram n;
  late final double cell, left, top;

  /// The cell under [p], or null outside the grid.
  int? cellAt(Offset p) {
    final c = ((p.dx - left) / cell).floor(), r = ((p.dy - top) / cell).floor();
    return c < 0 || r < 0 || c >= n.width || r >= n.height ? null : r * n.width + c;
  }
}

/// A nonogram in ink: the clues, the grid with a heavier line every five cells, and
/// the reader's marks if any ([marks]: 0 empty, 1 filled, 2 crossed).
class NonogramView extends StatelessWidget {
  const NonogramView({super.key, required this.nonogram, this.marks});
  final Nonogram nonogram;
  final List<int>? marks;

  @override
  Widget build(BuildContext context) => AspectRatio(aspectRatio: NonogramGeometry.aspect(nonogram), child: CustomPaint(painter: _NonogramPainter(nonogram, marks)));
}

class _NonogramPainter extends CustomPainter {
  _NonogramPainter(this.n, this.marks);
  final Nonogram n;
  final List<int>? marks;

  @override
  void paint(Canvas canvas, Size size) {
    final g = NonogramGeometry(n, size);
    final ink = Paint()..color = Paper.ink;
    final clue = g.cell * NonogramGeometry.clueShare;
    void number(String text, Offset center) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: TextStyle(fontFamily: Fonts.ui, fontSize: g.cell * 0.52, fontWeight: FontWeight.w600, color: Paper.ink)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }

    for (var r = 0; r < n.height; r++) {
      final runs = n.rows[r];
      for (var k = 0; k < runs.length; k++) {
        number('${runs[k]}', Offset(g.left - (runs.length - k - 0.5) * clue, g.top + (r + 0.5) * g.cell));
      }
    }
    for (var c = 0; c < n.width; c++) {
      final runs = n.columns[c];
      for (var k = 0; k < runs.length; k++) {
        number('${runs[k]}', Offset(g.left + (c + 0.5) * g.cell, g.top - (runs.length - k - 0.5) * clue));
      }
    }
    final m = marks;
    if (m != null) {
      for (var i = 0; i < m.length && i < n.width * n.height; i++) {
        final rect = Rect.fromLTWH(g.left + (i % n.width) * g.cell, g.top + (i ~/ n.width) * g.cell, g.cell, g.cell);
        if (m[i] == 1) canvas.drawRect(rect.deflate(g.cell * 0.08), ink);
        if (m[i] == 2) {
          final x = Paint()
            ..color = Paper.soft
            ..strokeWidth = 1.2;
          final d = rect.deflate(g.cell * 0.3);
          canvas
            ..drawLine(d.topLeft, d.bottomRight, x)
            ..drawLine(d.topRight, d.bottomLeft, x);
        }
      }
    }
    for (var i = 0; i <= n.width; i++) {
      final x = g.left + i * g.cell;
      canvas.drawLine(Offset(x, g.top), Offset(x, g.top + n.height * g.cell), Paint()
        ..color = Paper.ink
        ..strokeWidth = i % 5 == 0 || i == n.width ? 1.6 : 0.6);
    }
    for (var i = 0; i <= n.height; i++) {
      final y = g.top + i * g.cell;
      canvas.drawLine(Offset(g.left, y), Offset(g.left + n.width * g.cell, y), Paint()
        ..color = Paper.ink
        ..strokeWidth = i % 5 == 0 || i == n.height ? 1.6 : 0.6);
    }
  }

  @override
  bool shouldRepaint(_NonogramPainter old) => old.n != n || old.marks != marks;
}

Widget _nonogram(EditionData data, ReceiptStrings s, PaperStyle st) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _section(st, s['nonogram']),
      NonogramView(nonogram: data.nonogram!),
      const SizedBox(height: 4),
      Text(s['nonogramHint'], style: st.body(11).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
    ]);
