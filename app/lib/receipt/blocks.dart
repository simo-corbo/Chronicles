import 'dart:ui' as ui;

import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/painting.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../core/theme/tokens.dart';
import '../core/ui/chess_pieces.dart';
import '../core/ui/halftone.dart';
import 'edition_data.dart';
import 'template.dart';
import 'headline.dart';
import 'picture.dart';
import 'receipt_builder.dart';
import 'marks.dart';
import 'weather_icons.dart';

/// What every block renderer receives.
class ReceiptContext {
  const ReceiptContext({required this.width, required this.strings, required this.now, this.template = Templates.newspaper, this.number});

  final ReceiptTemplate template;

  /// The block's position among the sections (scientific style numbering).
  final int? number;

  ReceiptBuilder builder() => ReceiptBuilder(width, template: template, number: number);

  ReceiptContext numbered(int n) => ReceiptContext(width: width, strings: strings, now: now, template: template, number: n);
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
  'countdowns': renderCountdowns,
  'notes': renderNotes,
  'riddle': renderRiddle,
  'curiosities': renderCuriosities,
  'bins': renderBins,
  'rates': renderRates,
  'stocks': renderStocks,
  'strikes': renderStrikes,
  'tomorrow': renderTomorrow,
  'news': renderNews,
  'wikipedia': renderWikipedia,
  'game': renderGame,
  'mail': renderMail,
  'footer': renderFooter,
  'quote': renderQuote,
  'almanac': renderAlmanac,
  'fuel': renderFuel,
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

List<ReceiptPart> renderMasthead(EditionData data, ReceiptContext ctx) => switch (ctx.template.masthead) {
      MastheadKind.journal => _paperTitle(data, ctx),
      MastheadKind.plain => _minimalTitle(data, ctx),
      MastheadKind.tabloid => _tabloidFront(data, ctx),
      MastheadKind.gazette => _newspaperFront(data, ctx),
    };

/// A tabloid: the title reversed out of a black band, an all-caps headline, a big sky.
List<ReceiptPart> _tabloidFront(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, d = data.date;
  ReceiptPart variant({required bool cover}) {
    final b = ctx.builder()..gap(4);
    const white = Color(0xFFFFFFFF);
    final title = b.measure(data.title.toUpperCase(), ReceiptBuilder.style(Fonts.label, b.type.big * 0.95, weight: 700, height: 1, tracking: 1).copyWith(color: white));
    final scale = title.width > b.type.contentWidth ? b.type.contentWidth / title.width : 1.0;
    final band = (title.height * scale + 18).roundToDouble();
    b.canvas.drawRect(Rect.fromLTWH(0, b.y, b.width.toDouble(), band), Paint()..color = const Color(0xFF000000));
    b.canvas
      ..save()
      ..translate((b.width - title.width * scale) / 2, b.y + 9)
      ..scale(scale);
    title.paint(b.canvas, Offset.zero);
    b.canvas.restore();
    b.y += band;
    if (data.motto.isNotEmpty) {
      b
        ..gap(3)
        ..text(data.motto, b.bodyStyle(b.type.small + 1).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center, maxLines: 2);
    }
    b
      ..y += 5
      ..row(_dateLine(s, d).toUpperCase(), b.labelStyle(b.type.small, weight: 600), '${s['number']} ${_dayOfYear(d)}', b.labelStyle(b.type.small, weight: 600))
      ..gap(4)
      ..rule(3);
    if (data.headline) {
      final h = buildHeadline(data, s);
      b
        ..gap(8)
        ..text(h.title.toUpperCase(), b.headlineStyle(b.type.big * 0.9), maxLines: 4)
        ..gap(4);
      if (h.dek.isNotEmpty) b.text(h.dek, b.bodyStyle(b.type.small + 2, 600), maxLines: 3);
    }
    if (cover) _drawCover(b, data, s, skyHeight: 120 * b.type.width / 384, pitch: 8, fullBleed: true);
    return b.finish(bottomGap: 10);
  }

  return [variant(cover: true), variant(cover: false)];
}


/// The cover under the headline: a dithered photo or painting, or the sky as dots.
/// Returns false when there is none.
bool _drawCover(ReceiptBuilder b, EditionData data, ReceiptStrings s, {required double skyHeight, double pitch = 6, bool fullBleed = false, String? figure}) {
  final pic = data.coverPicture, w = data.weather.firstOrNull;
  final left = fullBleed ? 0.0 : b.type.margin.roundToDouble(), width = fullBleed ? b.width : b.type.contentWidth.round();
  if (pic != null) {
    b.y = (b.y + 10).roundToDouble();
    b.y += drawPicture(b.canvas, pic, left, b.y, width);
    b
      ..gap(3)
      ..text(figure == null ? pic.caption : '$figure: ${pic.caption}', b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), maxLines: 2, align: figure == null ? TextAlign.left : TextAlign.center)
      ..text(pic.credit, b.bodyStyle(b.type.small), maxLines: 1, align: figure == null ? TextAlign.left : TextAlign.center);
    return true;
  }
  if (!data.skyPicture || w == null) return false;
  final top = b.y + 10;
  b
    ..halftone(Rect.fromLTWH(left, top, width.toDouble(), skyHeight), Skies.forCode(w.code), pitch: pitch)
    ..y = top + skyHeight + 3
    ..text(figure == null ? '${s.weatherName(w.code)} · ${w.place.name}' : '$figure: ${s.weatherName(w.code)}, ${w.place.name}, ${w.maxTemperature}° / ${w.minTemperature}°.',
        b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), align: figure == null ? TextAlign.right : TextAlign.center);
  return true;
}

String _dateLine(ReceiptStrings s, DateTime d) => '${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}';

/// A daily's front page: ears either side, the Fraktur masthead, folio line, the day's
/// headline and sub-line, and the sky of the day as a halftone cover picture.
List<ReceiptPart> _newspaperFront(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, d = data.date;
  ReceiptPart variant({required bool headline, required bool cover}) {
    final b = ctx.builder()..gap(6);
    final m = b.type.margin, earW = 74 * b.type.width / 384;
    // Ears as chosen (by default today's temperature and the issue number), the logo
    // between them; with neither, the masthead comes up.
    // The ears have fixed room: their text keeps its size, shrinking only to fit.
    final ear = b.labelStyle(b.type.small, weight: 600, tracking: 0.08, scaled: false);
    final earValue = ReceiptBuilder.style(Fonts.text, b.type.body, weight: 700, height: 1.15, opsz: 8);
    TextPainter fit(String text, TextStyle style) {
      var tp = b.measure(text, style);
      for (var size = style.fontSize!; tp.width > earW - 6 && size > 8; size -= 0.5) {
        tp = b.measure(text, style.copyWith(fontSize: size));
      }
      return tp;
    }

    void box(double x, (String, String) lines) {
      b.canvas.drawRect(Rect.fromLTWH(x.roundToDouble(), b.y.roundToDouble(), earW.roundToDouble(), 34), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
      final t = fit(lines.$1, ear), u = fit(lines.$2, earValue);
      b.paintText(t, Offset(x + (earW - t.width) / 2, b.y + 3));
      b.paintText(u, Offset(x + (earW - u.width) / 2, b.y + 14));
    }

    final left = earLines(data.earLeft, data, s), right = earLines(data.earRight, data, s), logo = MastheadLogo.byName(data.logo);
    if (left != null) box(m, left);
    if (right != null) box(b.width - m - earW, right);
    if (logo != null) logo.paint(b.canvas, Rect.fromCenter(center: Offset((b.width / 2).roundToDouble(), (b.y + 17).roundToDouble()), width: 30, height: 30), const Color(0xFF000000));
    b
      ..gap(left != null || right != null || logo != null ? 40 : 4)
      ..fitted(data.title, ReceiptBuilder.style(Fonts.masthead, b.type.big, height: 1.15));
    if (data.motto.isNotEmpty) b.text(data.motto, b.bodyStyle(b.type.small + 1).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center, maxLines: 2);
    b
      ..gap(2)
      ..rule(3)
      ..gap(2)
      ..rule()
      ..gap(5)
      ..row(_dateLine(s, d).toUpperCase(), b.labelStyle(b.type.small, tracking: 0.16, scaled: false), s['morning'].toUpperCase(), b.labelStyle(b.type.small, tracking: 0.16, scaled: false))
      ..gap(4)
      ..rule();
    if (headline && data.headline) {
      final h = buildHeadline(data, s);
      b
        ..gap(10)
        ..text(h.title, b.headlineStyle(b.type.big * 0.78), align: TextAlign.center, maxLines: 3);
      if (h.dek.isNotEmpty) {
        b
          ..gap(5)
          ..text(h.dek, b.bodyStyle(b.type.small + 2).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center, maxLines: 3);
      }
    }
    if (cover && ctx.template.cover) _drawCover(b, data, s, skyHeight: 96 * b.type.width / 384);
    return b.finish(bottomGap: 10);
  }

  return [variant(headline: true, cover: true), variant(headline: true, cover: false), variant(headline: false, cover: false)];
}

/// A scientific article: journal line, the headline as the title, the reader as author,
/// an abstract, the sky as Figure 1.
List<ReceiptPart> _paperTitle(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, d = data.date;
  ReceiptPart variant({required bool figure}) {
    final b = ctx.builder()..gap(6);
    b.text('${data.title} · ${s['year']} ${_roman((d.year - 2025).clamp(1, 39))}, ${s['number']} ${_dayOfYear(d)} · ${_dateLine(s, d)}', b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center);
    if (data.motto.isNotEmpty) b.text(data.motto, b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center, maxLines: 2);
    b
      ..gap(4)
      ..rule()
      ..gap(14);
    final h = buildHeadline(data, s);
    b
      ..text(data.headline ? h.title : data.title, b.headlineStyle(b.type.big * 0.62), align: TextAlign.center, maxLines: 3)
      ..gap(8)
      ..text(s['morning'], b.bodyStyle(b.type.small + 1), align: TextAlign.center)
      ..gap(12);
    if (data.headline && h.dek.isNotEmpty) {
      b
        ..text(s['abstract'], b.headlineStyle(b.type.body), align: TextAlign.center)
        ..gap(4)
        ..text(h.dek, b.bodyStyle(b.type.small + 1).copyWith(fontStyle: FontStyle.italic), align: TextAlign.justify, maxLines: 4);
    }
    if (figure) _drawCover(b, data, s, skyHeight: 80 * b.type.width / 384, pitch: 5, figure: '${s['figure']} 1');
    return b.finish(bottomGap: 8);
  }

  return [variant(figure: true), variant(figure: false)];
}

/// Plain: the name, the date, the headline. No ornaments.
List<ReceiptPart> _minimalTitle(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, d = data.date;
  final b = ctx.builder()..gap(6);
  b
    ..text(data.title, ReceiptBuilder.style(Fonts.receipt, b.type.headline + 4, weight: 800, height: 1.1))
    ..gap(2);
  if (data.motto.isNotEmpty) b.text(data.motto, b.bodyStyle(b.type.small + 1).copyWith(fontStyle: FontStyle.italic), maxLines: 2);
  b
    ..text(_dateLine(s, d), b.bodyStyle(b.type.small + 1))
    ..gap(10);
  if (data.headline) {
    final h = buildHeadline(data, s);
    b.text(h.title, b.headlineStyle(b.type.headline + 6), maxLines: 3);
    if (h.dek.isNotEmpty) {
      b
        ..gap(4)
        ..text(h.dek, b.bodyStyle(b.type.small + 1), maxLines: 3);
    }
  }
  return [b.finish(bottomGap: 10)];
}

/// The weather details asked for, for the first place: wind and humidity, UV and
/// the hours of rain. Empty when none is asked or known.
List<String> weatherDetailLines(EditionData data, ReceiptStrings s) {
  final w = data.weather.firstOrNull;
  if (w == null) return const [];
  final speed = w.fahrenheit ? 'mph' : 'km/h';
  String uvLevel(double uv) => s[switch (uv) {
        < 3 => 'uv.low',
        < 6 => 'uv.moderate',
        < 8 => 'uv.high',
        < 11 => 'uv.veryHigh',
        _ => 'uv.extreme',
      }];
  String hours((int, int) r) => '${_two(r.$1)}–${_two(r.$2)}';
  final air = [
    if (data.weatherWind && w.windMax != null) '${s['wind']} ${w.windMax} $speed${w.gustsMax == null ? '' : ' (${s['gusts']} ${w.gustsMax})'}',
    if (data.weatherHumidity && w.humidity != null) '${s['humidity']} ${w.humidity}%',
  ];
  final sky = [
    if (data.weatherUv && w.uvMax != null) '${s['uv']} ${w.uvMax!.round()}, ${uvLevel(w.uvMax!)}',
    if (data.weatherRain && w.rainWindows.isNotEmpty) '${s['rainHours']} ${w.rainWindows.map(hours).join(', ')}',
  ];
  return [if (air.isNotEmpty) air.join(' · '), if (sky.isNotEmpty) sky.join(' · ')];
}

/// "Aria discreta (32) · Luna crescente", "Pollini: graminacee alti, betulla medi".
List<String> airAndMoonLines(EditionData data, ReceiptStrings s) {
  final air = data.air;
  final first = [
    if (air?.aqiLevel != null) '${s['air']} ${s['aqi.${air!.aqiLevel}']} (${air.europeanAqi})',
    if (data.moon) s['moon.${moonPhaseName(moonPhase(data.date.add(const Duration(hours: 21))))}'],
  ];
  final pollen = air?.notablePollen ?? const [];
  return [
    if (first.isNotEmpty) first.join(' · '),
    if (pollen.isNotEmpty) '${s['pollen']}: ${[for (final (k, l) in pollen) '${s['pollen.$k']} ${s['level.$l']}'].join(', ')}',
  ];
}

List<ReceiptPart> renderWeather(EditionData data, ReceiptContext ctx) {
  if (data.weather.isEmpty) return const [];
  ReceiptPart variant({required bool parts}) {
    final s = ctx.strings, first = data.weather.first;
    final b = ctx.builder()..section(s['weather'], right: '${s['sunrise']} ${first.sunrise} · ${s['sunset']} ${first.sunset}');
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
    final notes = [...weatherDetailLines(data, s), ...airAndMoonLines(data, s)];
    if (notes.isNotEmpty) {
      b
        ..rule(1)
        ..gap(4);
      for (final line in notes) {
        b
          ..text(line, b.bodyStyle(b.type.small + 1), maxLines: 2)
          ..gap(2);
      }
      b.gap(4);
    }
    return b.finish(bottomGap: 2);
  }

  return [variant(parts: true), variant(parts: false)];
}

List<ReceiptPart> renderAgenda(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings;
  ReceiptPart variant(int max) {
    final events = data.events;
    final b = ctx.builder()..section(s['agenda'], right: events.isEmpty ? '' : '${events.length} ${events.length == 1 ? s['event'] : s['events']}');
    if (events.isEmpty) {
      b.text(s['noEvents'], b.bodyStyle());
    }
    for (final e in events.take(max)) {
      final left = e.allDay ? s['allDay'].toUpperCase() : _hm(e.start);
      final note = !data.agendaDetails ? '' : (e.allDay ? (e.location ?? '') : '${s['until']} ${_hm(e.end)}${e.location == null ? '' : ' · ${e.location}'}');
      // The calendar's mark, if it has one, before the title.
      final mark = CalendarMark.byName(data.calendarMarks[e.calendar]);
      final size = b.type.body * 0.62;
      if (mark != null) mark.paint(b.canvas, Rect.fromLTWH(b.type.margin + 74, b.y + b.type.body * 0.32, size, size), const Color(0xFF000000));
      b
        ..columns(left, e.allDay ? b.labelStyle(b.type.small) : b.bodyStyle(b.type.body, 700), 74, e.title, b.headlineStyle(b.type.body), maxLines: 2,
            note: note, noteStyle: b.bodyStyle(b.type.small), rightIndent: mark == null ? 0 : size + 6)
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
    final b = ctx.builder()..section(ctx.strings['reminders']);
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
    final b = ctx.builder()..section(s['birthdays']);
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
    final b = ctx.builder()..section(s['tomorrow'], right: '${s.days[day.weekday - 1]} ${day.day}');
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

/// The riddle of the day, and yesterday's answer.
List<ReceiptPart> renderRiddle(EditionData data, ReceiptContext ctx) {
  final r = data.riddle;
  if (r == null) return const [];
  final s = ctx.strings;
  ReceiptPart variant({required bool answer}) {
    final b = ctx.builder()..section(s['riddle'], right: r.source ?? '');
    b.text(r.question, b.headlineStyle(b.type.body + 2), maxLines: 5);
    for (final (i, c) in r.choices.indexed) {
      b
        ..gap(3)
        ..columns('${String.fromCharCode(65 + i)})', b.bodyStyle(b.type.body, 700), 34, c, b.bodyStyle(), maxLines: 2);
    }
    final y = data.previousRiddle;
    if (answer && y != null) {
      b
        ..gap(8)
        ..text('${s['yesterdayAnswer']}: ${y.answer}', b.bodyStyle(b.type.small + 1).copyWith(fontStyle: FontStyle.italic), maxLines: 3);
    }
    return b.finish(bottomGap: 6);
  }

  return [variant(answer: true), variant(answer: false)];
}

/// "Did you know…": short facts from Wikipedia's main page (in English).
List<ReceiptPart> renderCuriosities(EditionData data, ReceiptContext ctx) {
  if (data.didYouKnow.isEmpty) return const [];
  final s = ctx.strings;
  ReceiptPart variant(int max) {
    final b = ctx.builder()..section(s['curiosities'], right: s['inEnglish']);
    for (final fact in data.didYouKnow.take(max)) {
      b
        ..text(fact, b.bodyStyle(b.type.small + 2), maxLines: 4)
        ..gap(5);
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(3), if (data.didYouKnow.length > 1) variant(1)];
}

/// Blank ruled lines for notes written with a pen on the paper.
List<ReceiptPart> renderNotes(EditionData data, ReceiptContext ctx) {
  if (data.noteLines <= 0) return const [];
  ReceiptPart variant(int lines) {
    final b = ctx.builder()..section(ctx.strings['notes']);
    for (var i = 0; i < lines; i++) {
      b
        ..gap(52) // about 6.5 mm between lines: room for handwriting
        ..rule();
    }
    return b.finish(bottomGap: 8);
  }

  return [variant(data.noteLines), if (data.noteLines > 3) variant(3)];
}

/// "Mancano 12 giorni · Vacanze".
List<ReceiptPart> renderCountdowns(EditionData data, ReceiptContext ctx) {
  if (data.countdowns.isEmpty) return const [];
  final s = ctx.strings;
  ReceiptPart variant(int max) {
    final b = ctx.builder()..section(s['countdowns']);
    for (final (title, days) in data.countdowns.take(max)) {
      final left = days == 0 ? s['todayIsTheDay'].toUpperCase() : '$days ${days == 1 ? s['day1'] : s['days']}';
      b
        ..columns(left, b.bodyStyle(b.type.body, 700), 96, title, b.bodyStyle(), maxLines: 1)
        ..gap(4);
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(4), if (data.countdowns.length > 1) variant(1)];
}

/// "Stasera fuori: plastica, carta".
List<ReceiptPart> renderBins(EditionData data, ReceiptContext ctx) {
  if (data.bins.isEmpty) return const [];
  final s = ctx.strings;
  final b = ctx.builder()..section(s['bins']);
  b
    ..text('${s['binsTonight']}: ${data.bins.join(', ')}', b.headlineStyle(b.type.body), maxLines: 2)
    ..gap(2);
  return [b.finish(bottomGap: 4)];
}

/// Reference rates with the change from the previous working day.
List<ReceiptPart> renderRates(EditionData data, ReceiptContext ctx) {
  final r = data.rates;
  if (r == null || r.rates.isEmpty) return const [];
  final s = ctx.strings;
  final b = ctx.builder()..section(s['rates'], right: '${s['ratesSource']} ${r.date.day}/${r.date.month}');
  for (final x in r.rates) {
    final p = x.previous;
    final arrow = p == null || (x.value - p).abs() < 0.00005 ? '=' : (x.value > p ? '▲' : '▼');
    b
      ..row('${r.base}/${x.currency}', b.bodyStyle(b.type.body, 600), '${x.value.toStringAsFixed(x.value >= 100 ? 2 : 4)} $arrow', b.bodyStyle(b.type.body, 700))
      ..gap(3);
  }
  return [b.finish(bottomGap: 4)];
}

/// A price as markets print it: grouped, two decimals under 1000 (four under 1).
String quotePrice(double v, String language) =>
    NumberFormat.decimalPatternDigits(locale: language, decimalDigits: v >= 1000 ? 0 : (v < 1 ? 4 : 2)).format(v);

/// "▲ 1,25%", "▼ 0,40%", "= 0,00%".
String quoteChange(Quote q, String language) {
  final c = q.changePercent;
  if (c == null) return '';
  final arrow = c.abs() < 0.005 ? '=' : (c > 0 ? '▲' : '▼');
  return '$arrow ${NumberFormat.decimalPatternDigits(locale: language, decimalDigits: 2).format(c.abs())}%';
}

/// Last close of the chosen securities, the change and the month as a line.
List<ReceiptPart> renderStocks(EditionData data, ReceiptContext ctx) {
  if (data.quotes.isEmpty) return const [];
  final s = ctx.strings;
  final last = data.quotes.map((q) => q.time).reduce((a, b) => a.isAfter(b) ? a : b);
  final b = ctx.builder()..section(s['stocks'], right: '${s['stocksClose']} ${last.day}/${last.month}');
  for (final q in data.quotes) {
    b
      ..sparkRow(q.pick.name, b.bodyStyle(b.type.body, 600), q.closes, '${quotePrice(q.price, s.code)}  ${quoteChange(q, s.code)}', b.bodyStyle(b.type.body, 700))
      ..gap(4);
  }
  return [b.finish(bottomGap: 4)];
}

/// Strikes in the next days: national ones and those of the chosen region.
List<ReceiptPart> renderStrikes(EditionData data, ReceiptContext ctx) {
  if (data.strikes.isEmpty) return const [];
  final s = ctx.strings;
  ReceiptPart variant(int max, {required bool detail}) {
    final b = ctx.builder()..section(s['strikes']);
    for (final x in data.strikes.take(max)) {
      final day = '${s.days[x.start.weekday - 1].substring(0, 3)} ${x.start.day}';
      b.columns(day, b.bodyStyle(b.type.body, 700), 74, '${x.sector} · ${x.national ? x.relevance : x.region}', b.bodyStyle(b.type.body, 600), maxLines: 1,
          note: detail ? x.mode.toLowerCase() : null, noteStyle: b.bodyStyle(b.type.small));
      b.gap(4);
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(5, detail: true), if (data.strikes.length > 2) variant(2, detail: false)];
}

List<ReceiptPart> renderNews(EditionData data, ReceiptContext ctx) {
  final total = data.news.fold<int>(0, (n, s) => n + s.items.length);
  if (total == 0) return const [];

  ReceiptPart variant(List<NewsSection> sections) {
    final b = ctx.builder()..section(ctx.strings['news']);
    for (final section in sections) {
      b
        ..text(section.title.toUpperCase(), b.labelStyle(b.type.label, weight: 600))
        ..gap(4);
      for (final item in section.items) {
        b.text(item.title, b.headlineStyle(), maxLines: 3);
        if (data.newsTitlesOnly) {
          b.gap(6);
          continue;
        }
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
  if (f == null && events.isEmpty && data.mostRead.isEmpty && data.picture == null) return const [];
  final s = ctx.strings;

  ReceiptPart variant({required int extractLines, required bool featured, bool picture = false, bool extras = true}) {
    final b = ctx.builder()..section(s['wikipedia']);
    final pic = data.picture;
    if (picture && pic != null) {
      final w = b.type.contentWidth.round();
      b.y += drawPicture(b.canvas, pic, b.type.margin.roundToDouble(), b.y.roundToDouble(), w);
      b.gap(3);
      if (pic.caption.isNotEmpty) b.text(pic.caption, b.bodyStyle(b.type.small + 1), maxLines: 3);
      b
        ..text(pic.credit, b.bodyStyle(b.type.small), maxLines: 1)
        ..gap(8);
    }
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
    if (extras && data.inTheNews.isNotEmpty) {
      b
        ..gap(5)
        ..text(s['inTheNews'].toUpperCase(), b.labelStyle(b.type.small, weight: 600))
        ..gap(3);
      for (final n in data.inTheNews) {
        b
          ..text('· $n', b.bodyStyle(b.type.small + 2), maxLines: 3)
          ..gap(3);
      }
    }
    if (extras && data.mostRead.isNotEmpty) {
      b
        ..gap(5)
        ..text(s['mostRead'].toUpperCase(), b.labelStyle(b.type.small, weight: 600))
        ..gap(3)
        ..text(data.mostRead.join(' · '), b.bodyStyle(b.type.small + 2), maxLines: 3);
    }
    return b.finish(bottomGap: 4);
  }

  return [
    if (f != null && data.picture != null) variant(extractLines: 7, featured: true, picture: true),
    if (f != null) variant(extractLines: 7, featured: true),
    if (f != null) variant(extractLines: 3, featured: true, extras: false),
    if (events.isNotEmpty) variant(extractLines: 0, featured: false, extras: false),
  ];
}

/// Letters in a square, the words to find in two columns underneath.
List<ReceiptPart> _renderWordSearch(WordSearch w, ReceiptContext ctx) {
  final s = ctx.strings;
  final b = ctx.builder()..section(s['wordsearch'], right: '${s['theme']}: ${w.theme}');
  final cell = (b.type.contentWidth / w.size).floorToDouble();
  final left = ((ctx.width - cell * w.size) / 2).roundToDouble(), top = b.y + 4;
  final letter = ReceiptBuilder.style(Fonts.receipt, cell * 0.62, weight: 700);
  for (var i = 0; i < w.letters.length; i++) {
    final tp = b.measure(w.letters[i], letter);
    b.paintText(tp, Offset(left + (i % w.size) * cell + (cell - tp.width) / 2, top + (i ~/ w.size) * cell + (cell - tp.height) / 2));
  }
  b
    ..y = top + cell * w.size + 10
    ..rule()
    ..gap(6);
  final half = (w.words.length / 2).ceil();
  for (var i = 0; i < half; i++) {
    b
      ..row('□ ${w.words[i].word}', b.bodyStyle(b.type.small + 1, 600), i + half < w.words.length ? '${w.words[i + half].word} □' : '', b.bodyStyle(b.type.small + 1, 600))
      ..gap(2);
  }
  return [b.finish(bottomGap: 6)];
}

/// The maze drawn with thick walls on whole dots, entrance and exit open.
List<ReceiptPart> _renderMaze(Maze mz, ReceiptContext ctx) {
  final s = ctx.strings;
  final b = ctx.builder()..section(s['maze']);
  final cell = (b.type.contentWidth / mz.width).floorToDouble();
  final left = ((ctx.width - cell * mz.width) / 2).roundToDouble(), top = (b.y + 4).roundToDouble();
  final wall = Paint()..color = const Color(0xFF000000);
  const t = 3.0;
  void h(int r, int c) => b.canvas.drawRect(Rect.fromLTWH(left + c * cell, top + r * cell, cell + t, t), wall);
  void v(int r, int c) => b.canvas.drawRect(Rect.fromLTWH(left + c * cell, top + r * cell, t, cell + t), wall);
  for (var r = 0; r < mz.height; r++) {
    for (var c = 0; c < mz.width; c++) {
      final i = r * mz.width + c;
      if (r == 0 && c != 0) h(0, c);
      if (c == 0) v(r, 0);
      if (!mz.right[i] && !(r == mz.height - 1 && c == mz.width - 1)) v(r, c + 1);
      if (!mz.down[i]) h(r + 1, c);
    }
  }
  b
    ..y = top + cell * mz.height + 8
    ..text(s['mazeHint'], b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center);
  return [b.finish(bottomGap: 6)];
}

/// The problem as a diagram: dark squares in a light dot screen, the pieces, files and
/// ranks around, the task underneath and yesterday's solution.
List<ReceiptPart> _renderChess(ChessProblem problem, ChessProblem? previous, ReceiptContext ctx) {
  final s = ctx.strings;
  final b = ctx.builder()..section(s['chess'], right: s['mateIn${problem.mateIn}']);
  final label = b.labelStyle(b.type.small - 1, weight: 600);
  final cell = ((b.type.contentWidth - 24) / 8).floorToDouble().clamp(0, 44.0).toDouble();
  final left = ((ctx.width - cell * 8) / 2).roundToDouble(), top = (b.y + 6).roundToDouble();
  final black = Paint()..color = const Color(0xFF000000);
  final squares = problem.squares;
  for (var i = 0; i < 64; i++) {
    final r = i ~/ 8, c = i % 8;
    final rect = Rect.fromLTWH(left + c * cell, top + r * cell, cell, cell);
    if ((r + c).isOdd) b.halftone(rect, (_, _, _) => 0.22, pitch: 4);
    final piece = squares[i];
    if (piece.isEmpty) continue;
    // A white disc behind each piece keeps it readable on the dots.
    if ((r + c).isOdd) b.canvas.drawCircle(rect.center, cell * 0.42, Paint()..color = const Color(0xFFFFFFFF));
    ChessPieces.paint(b.canvas, rect.deflate(cell * 0.06), piece, ink: const Color(0xFF000000), paper: const Color(0xFFFFFFFF));
  }
  b.canvas
    ..drawRect(Rect.fromLTWH(left - 2, top - 2, cell * 8 + 4, 2), black)
    ..drawRect(Rect.fromLTWH(left - 2, top + cell * 8, cell * 8 + 4, 2), black)
    ..drawRect(Rect.fromLTWH(left - 2, top - 2, 2, cell * 8 + 4), black)
    ..drawRect(Rect.fromLTWH(left + cell * 8, top - 2, 2, cell * 8 + 4), black);
  for (var i = 0; i < 8; i++) {
    final file = b.measure('abcdefgh'[i], label), rank = b.measure('${8 - i}', label);
    b
      ..paintText(file, Offset(left + i * cell + (cell - file.width) / 2, top + cell * 8 + 4))
      ..paintText(rank, Offset(left - 6 - rank.width, top + i * cell + (cell - rank.height) / 2));
  }
  b
    ..y = top + cell * 8 + 22
    ..text(s['mateIn${problem.mateIn}'], b.bodyStyle(b.type.body, 600), align: TextAlign.center);
  if (previous != null) {
    b
      ..gap(4)
      ..text('${s['chessYesterday']}: ${previous.solution}', b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center);
  }
  return [b.finish(bottomGap: 6)];
}

/// Today's games, one under the other when the paper carries more than one; each
/// keeps its own richest and most compact forms.
List<ReceiptPart> renderGame(EditionData data, ReceiptContext ctx) {
  final games = [
    if (data.chess != null) _renderChess(data.chess!, data.previousChess, ctx),
    if (data.wordSearch != null) _renderWordSearch(data.wordSearch!, ctx),
    if (data.maze != null) _renderMaze(data.maze!, ctx),
    if (data.sudoku != null) _renderSudoku(data, ctx),
    if (data.nonogram != null) _renderNonogram(data.nonogram!, ctx),
  ].where((v) => v.isNotEmpty).toList();
  if (games.length <= 1) return games.firstOrNull ?? const [];
  return [stackParts([for (final g in games) g.first]), stackParts([for (final g in games) g.last])];
}

/// Parts drawn one under the other, as one.
ReceiptPart stackParts(List<ReceiptPart> parts) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  var y = 0;
  for (final p in parts) {
    canvas
      ..save()
      ..translate(0, y.toDouble())
      ..drawPicture(p.picture)
      ..restore();
    y += p.height;
  }
  return ReceiptPart(recorder.endRecording(), y);
}

List<ReceiptPart> _renderSudoku(EditionData data, ReceiptContext ctx) {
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
    final b = ctx.builder()..section(s['sudoku'], right: s['level.${sudoku.level.name}']);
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
    final b = ctx.builder()..section(s['mail'], right: count(total));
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
        b.text(m.from, b.labelStyle(b.type.small + 1, weight: 600), maxLines: 1);
        if (data.mailSubjects) b.text(m.subject.isEmpty ? '—' : m.subject, b.bodyStyle(), maxLines: 2);
        b.gap(6);
      }
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(5), variant(2), variant(0)];
}

List<ReceiptPart> renderFooter(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, t = ctx.now;
  final b = ctx.builder()
    ..rule()
    ..gap(5);
  if (ctx.template.masthead == MastheadKind.journal && data.sources.isNotEmpty) {
    b
      ..text(s['references'], b.headlineStyle(b.type.body + 1))
      ..gap(3);
    for (final (i, src) in data.sources.indexed) {
      b.columns('[${i + 1}]', b.bodyStyle(b.type.small), 34, src, b.bodyStyle(b.type.small));
    }
    b
      ..gap(5)
      ..text('${s['printed']} ${_two(t.day)}/${_two(t.month)}/${t.year} ${s['at']} ${_hm(t)}', b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), align: TextAlign.center);
    return [b.finish(bottomGap: 4)];
  }
  final credits = data.sources.isEmpty ? '' : ' · ${s['sources']}: ${data.sources.join(', ')}';
  b.text('${s['printed']} ${_two(t.day)}/${_two(t.month)}/${t.year} ${s['at']} ${_hm(t)}$credits', b.bodyStyle(b.type.small), align: TextAlign.center);
  return [b.finish(bottomGap: 4)];
}

/// The quote of the day and who said it, or the English word of the day and its meaning.
List<ReceiptPart> renderQuote(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, q = data.quote, w = data.word;
  if (q == null && w == null) return const [];
  ReceiptPart variant(int lines) {
    if (q != null) {
      final b = ctx.builder()..section(s['quote']);
      b
        ..text('«${q.text}»', b.bodyStyle(b.type.body).copyWith(fontStyle: FontStyle.italic), maxLines: lines)
        ..gap(3);
      if (q.author.isNotEmpty) b.text('— ${q.author}', b.labelStyle(b.type.small, weight: 600), align: TextAlign.right);
      return b.finish(bottomGap: 4);
    }
    final b = ctx.builder()..section(s['word'], right: s['wordEnglish']);
    b
      ..text(w!.word, b.headlineStyle(b.type.headline + 4))
      ..gap(2);
    if (w.partOfSpeech.isNotEmpty) b.text(w.partOfSpeech, b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic));
    b
      ..gap(3)
      ..text(w.meaning, b.bodyStyle(b.type.small + 2), maxLines: lines);
    return b.finish(bottomGap: 4);
  }

  return [variant(8), variant(3)];
}

String _signName(ReceiptStrings s, String sign) => s['sign.$sign'];

/// The saints of the day and the reader's horoscope.
List<ReceiptPart> renderAlmanac(EditionData data, ReceiptContext ctx) {
  final s = ctx.strings, h = data.horoscope;
  if (data.saints.isEmpty && h == null) return const [];
  ReceiptPart variant({required int saints, required int lines}) {
    final b = ctx.builder()..section(s['almanac']);
    if (data.saints.isNotEmpty) {
      b
        ..text(s['saints'].toUpperCase(), b.labelStyle(b.type.label, weight: 600, tracking: 0.16))
        ..gap(3)
        ..text(data.saints.take(saints).join(' · '), b.bodyStyle(b.type.small + 2), maxLines: 3)
        ..gap(8);
    }
    if (h != null) {
      b
        ..row('${s['horoscope']} · ${_signName(s, h.sign)}'.toUpperCase(), b.labelStyle(b.type.label, weight: 600, tracking: 0.16), s['horoscopeEnglish'], b.bodyStyle(b.type.small))
        ..gap(3)
        ..text(h.text, b.bodyStyle(b.type.small + 1), maxLines: lines);
    }
    return b.finish(bottomGap: 4);
  }

  return [variant(saints: 4, lines: 8), variant(saints: 2, lines: 3)];
}

/// The region's average fuel prices, self-service where there is one.
List<ReceiptPart> renderFuel(EditionData data, ReceiptContext ctx) {
  final f = data.fuel;
  if (f == null) return const [];
  final s = ctx.strings;
  final b = ctx.builder()..section(s['fuel'], right: f.region);
  for (final p in f.prices) {
    final unit = p.fuel == 'Metano' ? s['fuelUnitKg'] : s['fuelUnit'];
    b
      ..row('${s['fuel.${p.fuel}']} ${s['fuel.${p.service}']}', b.bodyStyle(b.type.body), '${p.price.toStringAsFixed(3).replaceAll('.', s.code == 'it' ? ',' : '.')} $unit', b.bodyStyle(b.type.body, 700))
      ..gap(3);
  }
  b
    ..gap(2)
    ..text(s['fuelSource'], b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic));
  return [b.finish(bottomGap: 4)];
}

/// The nonogram on whole dots: clues in the margins, the grid with a heavier line
/// every five cells.
List<ReceiptPart> _renderNonogram(Nonogram n, ReceiptContext ctx) {
  final s = ctx.strings;
  final b = ctx.builder()..section(s['nonogram']);
  final rowClues = n.rows.fold(1, (m, r) => r.length > m ? r.length : m), colClues = n.columns.fold(1, (m, c) => c.length > m ? c.length : m);
  final clueW = 0.72;
  final cell = (b.type.contentWidth / (n.width + rowClues * clueW)).floorToDouble();
  final clue = (cell * clueW).roundToDouble();
  final left = (b.type.margin + rowClues * clue).roundToDouble(), top = (b.y + 4 + colClues * clue).roundToDouble();
  final style = ReceiptBuilder.style(Fonts.receipt, cell * 0.55, weight: 700);
  void number(String text, double cx, double cy) {
    final tp = b.measure(text, style);
    b.paintText(tp, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  for (var r = 0; r < n.height; r++) {
    final runs = n.rows[r];
    for (var k = 0; k < runs.length; k++) {
      number('${runs[k]}', left - (runs.length - k - 0.5) * clue, top + (r + 0.5) * cell);
    }
  }
  for (var c = 0; c < n.width; c++) {
    final runs = n.columns[c];
    for (var k = 0; k < runs.length; k++) {
      number('${runs[k]}', left + (c + 0.5) * cell, top - (runs.length - k - 0.5) * clue);
    }
  }
  final ink = Paint()..color = const Color(0xFF000000);
  for (var i = 0; i <= n.width; i++) {
    final w = i % 5 == 0 || i == n.width ? 2.0 : 1.0;
    b.canvas.drawRect(Rect.fromLTWH(left + i * cell, top, w, n.height * cell + 1), ink);
  }
  for (var i = 0; i <= n.height; i++) {
    final w = i % 5 == 0 || i == n.height ? 2.0 : 1.0;
    b.canvas.drawRect(Rect.fromLTWH(left, top + i * cell, n.width * cell + 1, w), ink);
  }
  b
    ..y = top + n.height * cell + 8
    ..text(s['nonogramHint'], b.bodyStyle(b.type.small).copyWith(fontStyle: FontStyle.italic), maxLines: 3);
  return [b.finish(bottomGap: 8)];
}
