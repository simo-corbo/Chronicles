import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/painting.dart';

import '../core/theme/tokens.dart';
import 'edition_data.dart';
import 'receipt_builder.dart';

/// What every block renderer receives.
class ReceiptContext {
  const ReceiptContext({required this.width, required this.strings, required this.now});
  final int width;
  final ReceiptStrings strings;

  /// Print time, for the footer and the game QR.
  final DateTime now;
}

/// Renders a block as variants, from the richest to the most compact. Returning an
/// empty list means "nothing to print today" and the block is skipped.
typedef BlockRenderer = List<ReceiptPart> Function(EditionData data, ReceiptContext ctx);

/// Block id → renderer. Blocks without data sources yet (birthdays, tomorrow, Discord,
/// mail) are simply absent until their module lands.
const Map<String, BlockRenderer> blockRenderers = {
  'masthead': renderMasthead,
  'weather': renderWeather,
  'agenda': renderAgenda,
  'reminders': renderReminders,
  'news': renderNews,
  'wikipedia': renderWikipedia,
  'game': renderGame,
  'footer': renderFooter,
};

String _two(int n) => n.toString().padLeft(2, '0');
String _hm(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String _roman(int n) {
  const values = [10, 9, 5, 4, 1];
  const symbols = ['X', 'IX', 'V', 'IV', 'I'];
  final out = StringBuffer();
  for (var i = 0; i < values.length; i++) {
    while (n >= values[i]) {
      out.write(symbols[i]);
      n -= values[i];
    }
  }
  return out.toString();
}

int _dayOfYear(DateTime d) => d.difference(DateTime(d.year)).inDays + 1;

List<ReceiptPart> renderMasthead(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, d = data.date;
  final b = ReceiptBuilder(ctx.width)..gap(6);
  b.row('${s['year']} ${_roman((d.year - 2025).clamp(1, 39))} · ${s['number']} ${_dayOfYear(d)}'.toUpperCase(), b.labelStyle(b.type.small),
      s['morning'].toUpperCase(), b.labelStyle(b.type.small));
  b
    ..gap(2)
    ..fitted(data.title, ReceiptBuilder.style(Fonts.masthead, b.type.big, height: 1.15))
    ..gap(2)
    ..rule(3)
    ..gap(2)
    ..rule()
    ..gap(6)
    ..text('${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}'.toUpperCase(), b.labelStyle(b.type.label, tracking: 0.22),
        align: TextAlign.center);
  return [b.finish(bottomGap: 8)];
}

List<ReceiptPart> renderWeather(EditionData data, ReceiptContext ctx) {
  if (data.weather.isEmpty) return const [];
  ReceiptPart variant({required bool parts}) {
    final s = ctx.strings, first = data.weather.first;
    final b = ReceiptBuilder(ctx.width)..section(s['weather'], right: '${s['sunrise']} ${first.sunrise} · ${s['sunset']} ${first.sunset}');
    for (final w in data.weather) {
      b
        ..text(w.place.name.toUpperCase(), b.labelStyle(b.type.label, weight: 600, tracking: 0.16))
        ..gap(2)
        ..row('${w.maxTemperature}°  / ${w.minTemperature}°', b.headlineStyle(b.type.headline + 6), s.weatherName(w.code), b.bodyStyle(b.type.small + 1));
      if (parts) {
        b.gap(4);
        for (final p in w.parts) {
          b
            ..rule(0.5)
            ..gap(3)
            ..columns(p.part.short, b.labelStyle(b.type.small), 64, '${p.temperature}°   ${s['rain']} ${p.rainProbability}%', b.bodyStyle(b.type.small + 2))
            ..gap(3);
        }
      }
      b.gap(8);
    }
    return b.finish(bottomGap: 2);
  }

  return [variant(parts: true), variant(parts: false)];
}

List<ReceiptPart> renderAgenda(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings;
  ReceiptPart variant(int max) {
    final events = data.events;
    final b = ReceiptBuilder(ctx.width)..section(s['agenda'], right: events.isEmpty ? '' : '${events.length} ${events.length == 1 ? s['event'] : s['events']}');
    if (events.isEmpty) {
      b.text(s['noEvents'], b.bodyStyle());
    }
    for (final e in events.take(max)) {
      final left = e.allDay ? s['allDay'].toUpperCase() : _hm(e.start);
      final note = e.allDay ? (e.location ?? '') : '${s['until']} ${_hm(e.end)}${e.location == null ? '' : ' · ${e.location}'}';
      b
        ..columns(left, e.allDay ? b.labelStyle(b.type.small) : b.headlineStyle(b.type.body), 74, e.title, b.headlineStyle(b.type.body), maxLines: 2,
            note: note, noteStyle: b.bodyStyle(b.type.small))
        ..gap(6);
    }
    return b.finish(bottomGap: 4);
  }

  if (data.events.length <= 2) return [variant(2)];
  return [for (final n in [8, 4, 2]) if (n == 8 || n < data.events.length) variant(n)];
}

List<ReceiptPart> renderReminders(EditionData data, ReceiptContext ctx) {
  if (data.reminders.isEmpty) return const [];
  ReceiptPart variant(int max) {
    final b = ReceiptBuilder(ctx.width)..section(ctx.strings['reminders']);
    final box = b.type.body * 0.8;
    for (final r in data.reminders.take(max)) {
      b.checkbox(b.type.margin, b.y + 3, box);
      b
        ..text(r.title, b.bodyStyle(), maxLines: 2, indent: box + 8)
        ..gap(4);
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(6), if (data.reminders.length > 3) variant(3)];
}

List<ReceiptPart> renderNews(EditionData data, ReceiptContext ctx) {
  final total = data.news.fold<int>(0, (n, s) => n + s.items.length);
  if (total == 0) return const [];

  ReceiptPart variant(List<NewsSection> sections) {
    final b = ReceiptBuilder(ctx.width)..section(ctx.strings['news']);
    for (final section in sections) {
      b
        ..text(section.title.toUpperCase(), b.labelStyle(b.type.label, weight: 600))
        ..gap(4);
      for (final item in section.items) {
        b.text(item.title, b.headlineStyle(), maxLines: 3);
        final when = item.published == null ? '' : ' ${_hm(item.published!.toLocal())}';
        b
          ..text('${item.source.toUpperCase()}$when${item.lead.isEmpty ? '' : '  ${item.lead}'}', b.bodyStyle(b.type.small + 1), maxLines: 2)
          ..gap(7);
      }
    }
    return b.finish(bottomGap: 2);
  }

  // Like the Python edition: drop one story at a time from the longest section, down to 3.
  final variants = <ReceiptPart>[];
  var sections = [for (final s in data.news) NewsSection(s.title, List.of(s.items))];
  final floor = total < 3 ? total : 3;
  while (sections.isNotEmpty && sections.fold<int>(0, (n, s) => n + s.items.length) >= floor) {
    variants.add(variant(sections));
    final longest = sections.reversed.reduce((a, b) => b.items.length > a.items.length ? b : a);
    longest.items.removeLast();
    sections = [for (final s in sections) if (s.items.isNotEmpty) s];
  }
  return variants;
}

List<ReceiptPart> renderWikipedia(EditionData data, ReceiptContext ctx) {
  final f = data.featured, events = data.onThisDay;
  if (f == null && events.isEmpty) return const [];
  final s = ctx.strings;

  ReceiptPart variant({required int extractLines, required bool featured}) {
    final b = ReceiptBuilder(ctx.width)..section(s['wikipedia']);
    if (featured && f != null) {
      b
        ..text(s['featured'].toUpperCase(), b.labelStyle(b.type.small, weight: 600))
        ..gap(3)
        ..text(f.title, b.headlineStyle());
      if (f.description.isNotEmpty) b.text(f.description, b.bodyStyle(b.type.small + 1));
      b
        ..gap(2)
        ..text(f.extract, b.bodyStyle(b.type.small + 2), maxLines: extractLines)
        ..gap(8);
    }
    if (events.isNotEmpty) {
      b
        ..text(s['onThisDay'].toUpperCase(), b.labelStyle(b.type.small, weight: 600))
        ..gap(3);
      for (final e in events) {
        b
          ..columns('${e.year}', b.headlineStyle(b.type.small + 2), 50, e.text, b.bodyStyle(b.type.small + 2), maxLines: 3)
          ..gap(3);
      }
    }
    return b.finish(bottomGap: 4);
  }

  return [
    if (f != null) variant(extractLines: 7, featured: true),
    if (f != null) variant(extractLines: 3, featured: true),
    if (events.isNotEmpty) variant(extractLines: 0, featured: false),
  ];
}

List<ReceiptPart> renderGame(EditionData data, ReceiptContext ctx) {
  final sudoku = data.sudoku;
  if (sudoku == null) return const [];
  final s = ctx.strings;
  final b = ReceiptBuilder(ctx.width)..section(s['sudoku'], right: s['level.${sudoku.level.name}']);
  final cell = ((b.type.contentWidth - 4) / 9).floorToDouble().clamp(0, 30.0).toDouble();
  final size = cell * 9, left = (ctx.width - size) / 2, top = b.y + 2;
  final thin = Paint()
    ..color = const Color(0xFF000000)
    ..strokeWidth = 1;
  final thick = Paint()
    ..color = const Color(0xFF000000)
    ..strokeWidth = 2.5;
  for (var i = 0; i <= 9; i++) {
    final p = i % 3 == 0 ? thick : thin;
    b.canvas
      ..drawLine(Offset(left + i * cell, top), Offset(left + i * cell, top + size), p)
      ..drawLine(Offset(left, top + i * cell), Offset(left + size, top + i * cell), p);
  }
  for (var i = 0; i < 81; i++) {
    final v = sudoku.puzzle[i];
    if (v == 0) continue;
    final tp = TextPainter(
      text: TextSpan(text: '$v', style: ReceiptBuilder.style(Fonts.text, cell * 0.62, weight: 700)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(b.canvas, Offset(left + (i % 9) * cell + (cell - tp.width) / 2, top + (i ~/ 9) * cell + (cell - tp.height) / 2));
  }
  b.gap(size + 10);
  // Discreet code: game id and print time, nothing personal.
  final qrTop = b.y;
  final qrSize = b.qrAt('chronicles:${sudoku.id}@${ctx.now.toUtc().toIso8601String().substring(0, 16)}', qrTop);
  b.text('${s['scan'].toUpperCase()} →', b.labelStyle(b.type.small));
  b.y = qrTop + qrSize;
  return [b.finish(bottomGap: 8)];
}

List<ReceiptPart> renderFooter(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, t = ctx.now;
  final b = ReceiptBuilder(ctx.width)
    ..rule()
    ..gap(5);
  final credits = data.sources.isEmpty ? '' : ' · ${s['sources']}: ${data.sources.join(', ')}';
  b.text('${s['printed']} ${_two(t.day)}/${_two(t.month)}/${t.year} ${s['at']} ${_hm(t)}$credits', b.bodyStyle(b.type.small), align: TextAlign.center);
  return [b.finish(bottomGap: 4)];
}
