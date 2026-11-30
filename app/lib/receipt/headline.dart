import 'package:chronicles_sources/chronicles_sources.dart';

import 'edition_data.dart';

/// The day's headline and the line under it, written from the edition's own data by
/// fixed rules: the most important fact of the day becomes the title (a countdown that
/// ends today, a birthday, bad weather, a national strike, the agenda, the weather),
/// the rest goes in the sub-line. No generated text: every word comes from the data.
class Headline {
  const Headline(this.title, this.dek);
  final String title;
  final String dek;
}

Headline buildHeadline(EditionData d, ReceiptStrings s) => s.code == 'it' ? _Italian(d, s).build() : _English(d, s).build();

abstract class _Writer {
  _Writer(this.d, this.s);
  final EditionData d;
  final ReceiptStrings s;

  DayWeather? get w => d.weather.firstOrNull;
  List<CalendarEvent> get timed => [for (final e in d.events) if (!e.allDay) e];

  static String hm(DateTime t) => t.minute == 0 ? '${t.hour}' : '${t.hour}:${t.minute.toString().padLeft(2, '0')}';
  static String cap(String x) => x.isEmpty ? x : x[0].toUpperCase() + x.substring(1);

  bool get snow => w != null && const {71, 73, 75, 77, 85, 86}.contains(w!.code);
  bool get storm => w != null && w!.code >= 95;
  bool get heavyRain => w != null && const {65, 67, 82}.contains(w!.code);
  bool get rain => w != null && (const {51, 53, 55, 56, 57, 61, 63, 66, 80, 81}.contains(w!.code) || w!.rainProbability >= 60);
  bool get fog => w != null && const {45, 48}.contains(w!.code);
  bool get clear => w != null && w!.code <= 1;

  Strike? get strikeSoon {
    final today = DateTime(d.date.year, d.date.month, d.date.day);
    for (final x in d.strikes) {
      final days = DateTime(x.start.year, x.start.month, x.start.day).difference(today).inDays;
      if (x.national && days >= 0 && days <= 1) return x;
    }
    return null;
  }

  Headline build();
}

class _Italian extends _Writer {
  _Italian(super.d, super.s);

  static const _numbers = ['nessun', 'un', 'due', 'tre', 'quattro', 'cinque', 'sei', 'sette', 'otto', 'nove'];
  String n(int x) => x < _numbers.length ? _numbers[x] : '$x';

  String names(List<String> xs) => xs.length == 1 ? xs.first : '${xs.sublist(0, xs.length - 1).join(', ')} e ${xs.last}';

  String when(DateTime t) {
    final today = DateTime(d.date.year, d.date.month, d.date.day);
    final days = DateTime(t.year, t.month, t.day).difference(today).inDays;
    return days == 0 ? 'oggi' : (days == 1 ? 'domani' : s.days[t.weekday - 1].toLowerCase());
  }

  String strikeWhat(Strike x) => switch (x.sector.toLowerCase()) {
        final v when v.startsWith('gener') => 'generale',
        final v when v.startsWith('ferrov') => 'dei treni',
        final v when v.startsWith('aere') => 'aereo',
        final v when v.contains('pubblico locale') => 'dei mezzi pubblici',
        final v => v.isEmpty ? '' : 'nel settore ${v.toLowerCase()}',
      };

  String agenda() {
    final count = d.events.length;
    if (count == 0) return 'Nessun impegno in agenda.';
    final first = timed.firstOrNull;
    if (count == 1) return first == null ? 'Un impegno: ${d.events.first.title}.' : 'Un impegno, alle ${_Writer.hm(first.start)}.';
    return first == null ? '${_Writer.cap(n(count))} impegni.' : '${_Writer.cap(n(count))} impegni, il primo alle ${_Writer.hm(first.start)}.';
  }

  String weatherLine() {
    final x = w;
    if (x == null) return '';
    final rainNote = x.rainProbability >= 40 ? ', pioggia al ${x.rainProbability}%' : '';
    return 'Massima ${x.maxTemperature}°, minima ${x.minTemperature}°$rainNote.';
  }

  @override
  Headline build() {
    final x = w, place = x?.place.name ?? '';
    final zero = d.countdowns.where((c) => c.$2 == 0).map((c) => c.$1).firstOrNull;
    final strike = strikeSoon;
    final (String title, bool usedAgenda, bool usedWeather) = switch (true) {
      _ when zero != null => ('Oggi è il giorno: ${zero.toLowerCase()}', false, false),
      _ when d.birthdays.isNotEmpty => ('Buon compleanno, ${names(d.birthdays.take(3).toList())}', false, false),
      _ when snow => ('Neve su $place', false, true),
      _ when storm => ('Temporali su $place', false, true),
      _ when heavyRain => ('Pioggia forte su $place', false, true),
      _ when x != null && x.minTemperature <= -2 => ('Gelo a $place, minima ${x.minTemperature}°', false, true),
      _ when x != null && x.maxTemperature >= 32 => ('Caldo a $place, ${x.maxTemperature}\u00A0gradi', false, true),
      _ when strike != null => ('Sciopero ${strikeWhat(strike)} ${when(strike.start)}'.replaceAll('  ', ' '), false, false),
      _ when d.events.length >= 4 => ('Giornata piena: ${n(d.events.length)} impegni', true, false),
      _ when timed.isNotEmpty => ('${_Writer.cap(timed.first.title)} alle ${_Writer.hm(timed.first.start)}', true, false),
      _ when rain => ('Pioggia su $place', false, true),
      _ when fog => ('Nebbia su $place', false, true),
      _ when clear && x != null => ('Sole su $place, ${x.maxTemperature}\u00A0gradi', false, true),
      _ when x != null => ('${s.weatherName(x.code)} a $place, ${x.maxTemperature}\u00A0gradi', false, true),
      _ => ('Buongiorno', false, false),
    };
    final dek = [
      if (!usedAgenda) agenda() else if (d.events.length > 1) 'In tutto ${n(d.events.length)} impegni.',
      if (!usedWeather) weatherLine() else if (x != null) 'Massima ${x.maxTemperature}°, minima ${x.minTemperature}°.',
    ].where((l) => l.isNotEmpty).join(' ');
    return Headline(title, dek);
  }
}

class _English extends _Writer {
  _English(super.d, super.s);

  static const _numbers = ['no', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine'];
  String n(int x) => x < _numbers.length ? _numbers[x] : '$x';

  String names(List<String> xs) => xs.length == 1 ? xs.first : '${xs.sublist(0, xs.length - 1).join(', ')} and ${xs.last}';

  String when(DateTime t) {
    final today = DateTime(d.date.year, d.date.month, d.date.day);
    final days = DateTime(t.year, t.month, t.day).difference(today).inDays;
    return days == 0 ? 'today' : (days == 1 ? 'tomorrow' : 'on ${s.days[t.weekday - 1]}');
  }

  String agenda() {
    final count = d.events.length;
    if (count == 0) return 'Nothing scheduled.';
    final first = timed.firstOrNull;
    final what = count == 1 ? 'One event' : '${_Writer.cap(n(count))} events';
    return first == null ? '$what.' : '$what, the first at ${_Writer.hm(first.start)}.';
  }

  String weatherLine() {
    final x = w;
    if (x == null) return '';
    final rainNote = x.rainProbability >= 40 ? ', ${x.rainProbability}% chance of rain' : '';
    return 'High ${x.maxTemperature}°, low ${x.minTemperature}°$rainNote.';
  }

  @override
  Headline build() {
    final x = w, place = x?.place.name ?? '';
    final zero = d.countdowns.where((c) => c.$2 == 0).map((c) => c.$1).firstOrNull;
    final strike = strikeSoon;
    final (String title, bool usedAgenda, bool usedWeather) = switch (true) {
      _ when zero != null => ('Today is the day: $zero', false, false),
      _ when d.birthdays.isNotEmpty => ('Happy birthday, ${names(d.birthdays.take(3).toList())}', false, false),
      _ when snow => ('Snow in $place', false, true),
      _ when storm => ('Storms over $place', false, true),
      _ when heavyRain => ('Heavy rain in $place', false, true),
      _ when x != null && x.minTemperature <= -2 => ('Frost in $place, low of ${x.minTemperature}°', false, true),
      _ when x != null && x.maxTemperature >= 32 => ('Heat in $place, ${x.maxTemperature}\u00A0degrees', false, true),
      _ when strike != null => ('${strike.sector} strike ${when(strike.start)}', false, false),
      _ when d.events.length >= 4 => ('A full day: ${n(d.events.length)} events', true, false),
      _ when timed.isNotEmpty => ('${_Writer.cap(timed.first.title)} at ${_Writer.hm(timed.first.start)}', true, false),
      _ when rain => ('Rain in $place', false, true),
      _ when fog => ('Fog in $place', false, true),
      _ when clear && x != null => ('Sunshine in $place, ${x.maxTemperature}\u00A0degrees', false, true),
      _ when x != null => ('${s.weatherName(x.code)} in $place, ${x.maxTemperature}\u00A0degrees', false, true),
      _ => ('Good morning', false, false),
    };
    final dek = [
      if (!usedAgenda) agenda() else if (d.events.length > 1) 'In all, ${n(d.events.length)} events.',
      if (!usedWeather) weatherLine() else if (x != null) 'High ${x.maxTemperature}°, low ${x.minTemperature}°.',
    ].where((l) => l.isNotEmpty).join(' ');
    return Headline(title, dek);
  }
}
