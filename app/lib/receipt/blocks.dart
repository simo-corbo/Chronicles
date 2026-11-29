import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/painting.dart';

import '../core/theme/tokens.dart';
import 'edition_data.dart';
import 'receipt_builder.dart';
import 'weather_icons.dart';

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

/// Block id → renderer. Blocks without data sources yet (Discord) are simply absent
/// until their module lands.
const Map<String, BlockRenderer> blockRenderers = {
  'masthead': renderMasthead,
  'weather': renderWeather,
  'agenda': renderAgenda,
  'reminders': renderReminders,
  'birthdays': renderBirthdays,
  'tomorrow': renderTomorrow,
  'news': renderNews,
  'wikipedia': renderWikipedia,
  'game': renderGame,
  'mail': renderMail,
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
    final m = b.type.margin;
    for (final w in data.weather) {
      b
        ..text(w.place.name.toUpperCase(), b.labelStyle(b.type.label, weight: 600, tracking: 0.16))
        ..gap(4);
      // Icon, today's max in large type, the min beside it, the description below.
      const icon = 46.0;
      final top = b.y;
      drawWeatherIcon(b.canvas, w.code, Offset(m, top), icon);
      final max = b.measure('${w.maxTemperature}°', b.headlineStyle(40));
      b.paintText(max, Offset(m + icon + 10, top - 4));
      final min = b.measure('/ ${w.minTemperature}°', b.bodyStyle(20, 600));
      b.paintText(min, Offset(m + icon + 16 + max.width, top + max.height - min.height - 8));
      final desc = b.measure(s.weatherName(w.code), b.bodyStyle(b.type.small + 1));
      b.paintText(desc, Offset(ctx.width - m - desc.width, top + max.height - desc.height - 8));
      b.y = top + (max.height > icon ? max.height : icon) + 2;
      if (parts) {
        for (final p in w.parts) {
          b
            ..rule(1)
            ..gap(4);
          final row = b.y;
          final label = b.measure(p.part.short, b.labelStyle(b.type.small, weight: 600));
          b.paintText(label, Offset(m, row + 3));
          drawWeatherIcon(b.canvas, p.code, Offset(m + 52, row), 20, isDay: p.isDay);
          final t = b.measure('${p.temperature}°', b.bodyStyle(b.type.body + 1, 700));
          b.paintText(t, Offset(m + 82, row));
          drawDrop(b.canvas, Offset(m + 142, row + 3), 13);
          final rain = b.measure('${p.rainProbability}%', b.bodyStyle(b.type.small + 2, 550));
          b.paintText(rain, Offset(m + 160, row + 1));
          b
            ..y = row + (t.height > 20 ? t.height : 20)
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
        ..columns(left, e.allDay ? b.labelStyle(b.type.small) : b.bodyStyle(b.type.body, 700), 74, e.title, b.headlineStyle(b.type.body), maxLines: 2,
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

/// Today's birthdays: one name per line, or all on one line when space is short.
List<ReceiptPart> renderBirthdays(EditionData data, ReceiptContext ctx) {
  if (data.birthdays.isEmpty) return const [];
  final s = ctx.strings;
  ReceiptPart variant({required bool list}) {
    final b = ReceiptBuilder(ctx.width)..section(s['birthdays']);
    b
      ..text(s['birthdayToday'], b.bodyStyle(b.type.small + 1))
      ..gap(3);
    if (list) {
      for (final name in data.birthdays.take(6)) {
        b
          ..text(name, b.headlineStyle(b.type.body + 2), maxLines: 1)
          ..gap(3);
      }
    } else {
      b.text(data.birthdays.join(' · '), b.headlineStyle(b.type.body), maxLines: 2);
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(list: true), if (data.birthdays.length > 1) variant(list: false)];
}

/// Tomorrow at a glance: the weather of the first place and the first events.
List<ReceiptPart> renderTomorrow(EditionData data, ReceiptContext ctx) {
  final w = data.tomorrowWeather, events = data.tomorrowEvents;
  if (w == null && events.isEmpty) return const [];
  final s = ctx.strings;
  final day = data.date.add(const Duration(days: 1));
  ReceiptPart variant(int max) {
    final b = ReceiptBuilder(ctx.width)..section(s['tomorrow'], right: '${s.days[day.weekday - 1]} ${day.day}');
    final m = b.type.margin;
    if (w != null) {
      const icon = 26.0;
      final top = b.y;
      drawWeatherIcon(b.canvas, w.code, Offset(m, top), icon);
      final t = b.measure('${w.maxTemperature}° / ${w.minTemperature}°', b.bodyStyle(b.type.body + 2, 700));
      b.paintText(t, Offset(m + icon + 10, top + (icon - t.height) / 2));
      final rain = w.rainProbability >= 30 ? ' · ${s['rain']} ${w.rainProbability}%' : '';
      final desc = b.measure('${s.weatherName(w.code)}$rain', b.bodyStyle(b.type.small + 1));
      b.paintText(desc, Offset(ctx.width - m - desc.width, top + (icon - desc.height) / 2));
      b
        ..y = top + icon
        ..gap(6);
    }
    if (events.isEmpty) {
      b.text(s['freeDay'], b.bodyStyle());
    }
    for (final e in events.take(max)) {
      b
        ..columns(e.allDay ? s['allDay'].toUpperCase() : _hm(e.start), e.allDay ? b.labelStyle(b.type.small) : b.bodyStyle(b.type.body, 700), 74, e.title,
            b.bodyStyle(), maxLines: 1)
        ..gap(4);
    }
    if (events.length > max && max > 0) b.text('+${events.length - max}', b.bodyStyle(b.type.small));
    return b.finish(bottomGap: 4);
  }

  return [variant(4), if (events.length > 1) variant(1), if (w != null && events.isNotEmpty) variant(0)];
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
          ..columns('${e.year}', b.bodyStyle(b.type.small + 2, 700), 50, e.text, b.bodyStyle(b.type.small + 2), maxLines: 3)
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
  final black = Paint()..color = const Color(0xFF000000);

  void grid(ReceiptBuilder b, List<int> cells, double left, double top, double cell, {required double thin, required double thick, required double font, double weight = 700}) {
    left = left.roundToDouble();
    top = top.roundToDouble();
    final size = cell * 9;
    for (var i = 0; i <= 9; i++) {
      final w = i % 3 == 0 ? thick : thin;
      final o = (w / 2).floorToDouble();
      b.canvas
        ..drawRect(Rect.fromLTWH(left + i * cell - o, top - o, w, size + w), black)
        ..drawRect(Rect.fromLTWH(left - o, top + i * cell - o, size + w, w), black);
    }
    for (var i = 0; i < 81; i++) {
      if (cells[i] == 0) continue;
      final tp = b.measure('${cells[i]}', ReceiptBuilder.style(Fonts.receipt, font, weight: weight));
      b.paintText(tp, Offset(left + (i % 9) * cell + (cell - tp.width) / 2, top + (i ~/ 9) * cell + (cell - tp.height) / 2));
    }
  }

  ReceiptPart variant({required bool withSolution}) {
    final b = ReceiptBuilder(ctx.width)..section(s['sudoku'], right: s['level.${sudoku.level.name}']);
    final m = b.type.margin, top = b.y + 2;
    final previous = withSolution ? data.previousSudoku : null;
    // Puzzle on the left; yesterday's solution and the QR in the right column.
    final side = previous == null ? 0.0 : b.type.contentWidth * 0.30;
    final cell = ((b.type.contentWidth - side - (previous == null ? 0 : 12)) / 9).floorToDouble().clamp(0, 30.0).toDouble();
    final left = previous == null ? (ctx.width - cell * 9) / 2 : m;
    grid(b, sudoku.puzzle, left, top, cell, thin: 1, thick: 3, font: cell * 0.6);
    var bottom = top + cell * 9;

    if (previous != null) {
      final x = ctx.width - m - side;
      final label = b.measure(s['solution'].toUpperCase(), b.labelStyle(b.type.small - 1, weight: 600));
      b.paintText(label, Offset(x, top));
      final mini = (side / 9).floorToDouble();
      grid(b, previous.solution, x, top + label.height + 4, mini, thin: 1, thick: 2, font: mini * 0.7, weight: 700);
      bottom = bottom > top + label.height + 4 + mini * 9 ? bottom : top + label.height + 4 + mini * 9;
    }
    b.y = bottom + 10;

    // Discreet code: game id and print time, nothing personal.
    final qrTop = b.y;
    final qrSize = b.qrAt('chronicles:${sudoku.id}@${ctx.now.toUtc().toIso8601String().substring(0, 16)}', qrTop);
    final hint = b.measure(s['scan'].toUpperCase(), b.labelStyle(b.type.small));
    b.paintText(hint, Offset(ctx.width - m - qrSize - 8 - hint.width, qrTop + (qrSize - hint.height) / 2));
    b.y = qrTop + qrSize;
    return b.finish(bottomGap: 8);
  }

  return [if (data.previousSudoku != null) variant(withSolution: true), variant(withSolution: false)];
}

/// Mail: per account the unread count, then sender and subject of the latest ones.
List<ReceiptPart> renderMail(EditionData data, ReceiptContext ctx) {
  if (data.mail.isEmpty) return const [];
  final s = ctx.strings;
  String count(int n) => '$n ${n == 1 ? s['unreadOne'] : s['unread']}';
  ReceiptPart variant(int max) {
    final total = data.mail.fold<int>(0, (n, m) => n + m.unread);
    final b = ReceiptBuilder(ctx.width)..section(s['mail'], right: count(total));
    for (final box in data.mail) {
      if (data.mail.length > 1) {
        b
          ..row(box.account.toUpperCase(), b.labelStyle(b.type.label, weight: 600), count(box.unread), b.labelStyle(b.type.label))
          ..gap(4);
      }
      if (box.messages.isEmpty) {
        b
          ..text(s['noMail'], b.bodyStyle())
          ..gap(6);
      }
      for (final m in box.messages.take(max)) {
        b
          ..text(m.from, b.labelStyle(b.type.small + 1, weight: 600), maxLines: 1)
          ..text(m.subject.isEmpty ? '—' : m.subject, b.bodyStyle(), maxLines: 2)
          ..gap(6);
      }
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(5), variant(2), variant(0)];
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
