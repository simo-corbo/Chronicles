import 'package:http/http.dart' as http;

import 'agenda.dart';
import 'http.dart';

/// A calendar read from an iCalendar (.ics) link: Google's "secret address in iCal
/// format", Outlook's published calendar, a school or team calendar. The link is fetched
/// by the phone directly; no account, no app registration.
class IcsAgenda implements AgendaSource {
  IcsAgenda(this._http, {required this.url, required this.name});
  final http.Client _http;
  final Uri url;

  /// Shown as the calendar name (and matched by the birthday and exclusion filters).
  final String name;

  /// `webcal://` links are plain HTTPS.
  static Uri normalise(String link) {
    final u = Uri.parse(link.trim());
    return u.scheme == 'webcal' ? u.replace(scheme: 'https') : u;
  }

  @override
  String get provider => 'ics';

  @override
  Future<List<CalendarInfo>> calendars() async => [CalendarInfo(id: url.toString(), name: name, provider: provider)];

  @override
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds}) async {
    final res = await fetch(_http, url, 'ics');
    return parseIcs(res.body, from, to, calendar: name);
  }
}

/// Events of an iCalendar text that overlap [from, to): recurring events (RRULE with
/// FREQ, INTERVAL, COUNT, UNTIL, BYDAY) are expanded, EXDATE and moved occurrences
/// (RECURRENCE-ID) respected. Times with a TZID are read as the phone's local time.
List<CalendarEvent> parseIcs(String text, DateTime from, DateTime to, {String? calendar}) {
  final events = <_Vevent>[];
  _Vevent? current;
  for (final line in _unfold(text)) {
    if (line == 'BEGIN:VEVENT') {
      current = _Vevent();
    } else if (line == 'END:VEVENT') {
      if (current != null) events.add(current);
      current = null;
    } else if (current != null) {
      final colon = line.indexOf(':');
      if (colon < 0) continue;
      final head = line.substring(0, colon), value = line.substring(colon + 1);
      final parts = head.split(';');
      final key = parts.first.toUpperCase();
      final params = {for (final p in parts.skip(1)) if (p.contains('=')) p.split('=').first.toUpperCase(): p.split('=').last};
      current.props.putIfAbsent(key, () => []).add((value, params));
    }
  }

  // Moved or edited single occurrences replace the generated ones.
  final overrides = <String, Set<String>>{};
  for (final e in events) {
    final rid = e.first('RECURRENCE-ID');
    if (rid != null) overrides.putIfAbsent(e.uid, () => {}).add(_key(_parseTime(rid.$1, rid.$2).$1));
  }

  final out = <CalendarEvent>[];
  for (final e in events) {
    if ((e.first('STATUS')?.$1 ?? '').toUpperCase() == 'CANCELLED') continue;
    final startProp = e.first('DTSTART');
    if (startProp == null) continue;
    final (start, allDay) = _parseTime(startProp.$1, startProp.$2);
    final endProp = e.first('DTEND');
    final duration = endProp != null
        ? _parseTime(endProp.$1, endProp.$2).$1.difference(start)
        : (e.first('DURATION') != null ? _parseDuration(e.first('DURATION')!.$1) : (allDay ? const Duration(days: 1) : Duration.zero));
    final exdates = {
      for (final (v, p) in e.props['EXDATE'] ?? const <(String, Map<String, String>)>[])
        for (final one in v.split(',')) _key(_parseTime(one, p).$1),
    };
    final rule = e.first('RRULE')?.$1;
    final isOverride = e.first('RECURRENCE-ID') != null;
    final starts = rule == null || isOverride ? [start] : _expand(start, rule, until: to);
    for (final s in starts) {
      if (rule != null && !isOverride && (exdates.contains(_key(s)) || (overrides[e.uid]?.contains(_key(s)) ?? false))) continue;
      final end = s.add(duration);
      final overlaps = end.isAfter(from) && s.isBefore(to) || (duration == Duration.zero && !s.isBefore(from) && s.isBefore(to));
      if (!overlaps) continue;
      out.add(CalendarEvent(
        title: _unescape(e.first('SUMMARY')?.$1 ?? ''),
        start: s,
        end: end,
        allDay: allDay,
        location: _blankToNull(_unescape(e.first('LOCATION')?.$1 ?? '')),
        calendar: calendar,
      ));
    }
  }
  return out..sort((a, b) => a.start.compareTo(b.start));
}

class _Vevent {
  final props = <String, List<(String, Map<String, String>)>>{};
  (String, Map<String, String>)? first(String key) => props[key]?.first;
  String get uid => first('UID')?.$1 ?? '';
}

Iterable<String> _unfold(String text) sync* {
  String? pending;
  for (final raw in text.replaceAll('\r\n', '\n').split('\n')) {
    if (raw.startsWith(' ') || raw.startsWith('\t')) {
      pending = (pending ?? '') + raw.substring(1);
      continue;
    }
    if (pending != null) yield pending;
    pending = raw;
  }
  if (pending != null) yield pending;
}

String _key(DateTime t) => t.toIso8601String();
String? _blankToNull(String s) => s.trim().isEmpty ? null : s.trim();
String _unescape(String s) => s.replaceAll(r'\n', ' ').replaceAll(r'\N', ' ').replaceAll(r'\,', ',').replaceAll(r'\;', ';').replaceAll(r'\\', r'\');

/// `20261130`, `20261130T090000`, `20261130T080000Z` → local time; DATE values are all-day.
(DateTime, bool) _parseTime(String v, Map<String, String> params) {
  v = v.trim();
  final allDay = params['VALUE'] == 'DATE' || v.length == 8;
  int n(int a, int b) => int.parse(v.substring(a, b));
  if (allDay) return (DateTime(n(0, 4), n(4, 6), n(6, 8)), true);
  final local = DateTime(n(0, 4), n(4, 6), n(6, 8), n(9, 11), n(11, 13), v.length >= 15 ? n(13, 15) : 0);
  if (v.endsWith('Z')) {
    return (DateTime.utc(local.year, local.month, local.day, local.hour, local.minute, local.second).toLocal(), false);
  }
  return (local, false);
}

/// `PT1H30M`, `P1D`.
Duration _parseDuration(String v) {
  final m = RegExp(r'P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?').firstMatch(v);
  int g(int i) => int.tryParse(m?.group(i) ?? '') ?? 0;
  return Duration(days: g(1) * 7 + g(2), hours: g(3), minutes: g(4), seconds: g(5));
}

const _weekdays = {'MO': 1, 'TU': 2, 'WE': 3, 'TH': 4, 'FR': 5, 'SA': 6, 'SU': 7};

/// Occurrence starts of a recurring event, up to [until] (capped at 1000).
List<DateTime> _expand(DateTime start, String rule, {required DateTime until}) {
  final r = {for (final p in rule.split(';')) if (p.contains('=')) p.split('=').first.toUpperCase(): p.split('=').last};
  final freq = r['FREQ'] ?? 'DAILY';
  final interval = int.tryParse(r['INTERVAL'] ?? '') ?? 1;
  final count = int.tryParse(r['COUNT'] ?? '');
  final ruleEnd = r['UNTIL'] == null ? null : _parseTime(r['UNTIL']!, const {}).$1;
  final byDay = [
    for (final d in (r['BYDAY'] ?? '').split(',')) ?_weekdays[d.length >= 2 ? d.substring(d.length - 2) : d],
  ];
  final limit = ruleEnd != null && ruleEnd.isBefore(until) ? ruleEnd : until;
  final out = <DateTime>[];
  bool add(DateTime t) {
    if (t.isBefore(start)) return true;
    if (t.isAfter(limit) && !(ruleEnd != null && t.isAtSameMomentAs(ruleEnd))) return false;
    if (count != null && out.length >= count) return false;
    out.add(t);
    return out.length < 1000;
  }

  DateTime at(int y, int m, int d) => DateTime(y, m, d, start.hour, start.minute, start.second);
  for (var i = 0; i < 100000; i++) {
    switch (freq) {
      case 'DAILY':
        if (!add(at(start.year, start.month, start.day + i * interval))) return out;
      case 'WEEKLY':
        final weekStart = at(start.year, start.month, start.day - (start.weekday - 1) + i * 7 * interval);
        final days = byDay.isEmpty ? [start.weekday] : (byDay.toList()..sort());
        for (final w in days) {
          if (!add(at(weekStart.year, weekStart.month, weekStart.day + w - 1))) return out;
        }
      case 'MONTHLY':
        final t = at(start.year, start.month + i * interval, start.day);
        if (t.day != start.day) continue; // e.g. the 31st in a 30-day month
        if (!add(t)) return out;
      case 'YEARLY':
        final t = at(start.year + i * interval, start.month, start.day);
        if (t.month != start.month) continue; // 29 February
        if (!add(t)) return out;
      default:
        return [start];
    }
  }
  return out;
}
