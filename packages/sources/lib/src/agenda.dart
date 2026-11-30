/// Calendar and reminders, independent of where they come from: the phone (EventKit,
/// Android calendar), Google or Microsoft. Each provider implements these interfaces
/// in its own module; the edition only sees the merged result.
class CalendarEvent {
  const CalendarEvent({
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.location,
    this.calendar,
    this.latitude,
    this.longitude,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final String? location;
  final String? calendar;

  /// When the provider knows where the event is (used for trip weather, on the phone only).
  final double? latitude;
  final double? longitude;
}

class Reminder {
  const Reminder({required this.title, this.due, this.list});
  final String title;
  final DateTime? due;
  final String? list;
}

class CalendarInfo {
  const CalendarInfo({required this.id, required this.name, required this.provider});
  final String id;
  final String name;

  /// `device`, `google`, `microsoft`...
  final String provider;
}

abstract interface class AgendaSource {
  String get provider;
  Future<List<CalendarInfo>> calendars();
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds});
}

abstract interface class ReminderSource {
  String get provider;
  Future<List<String>> lists();
  Future<List<Reminder>> open(String list);
}

/// Combines several providers (e.g. phone + Google) into one agenda, sorted, without
/// duplicates (same title and start), tolerating a provider that fails.
class MergedAgenda {
  MergedAgenda(this.sources);
  final List<AgendaSource> sources;

  /// Events of every source, all-day first then by start. The same event reaching the
  /// phone through more than one path (the phone's calendar synced with Google or
  /// Outlook, the account itself, an .ics link) is printed once.
  Future<List<CalendarEvent>> events(DateTime from, DateTime to) async {
    final all = await Future.wait(sources.map((s) => s.events(from, to).catchError((Object _) => <CalendarEvent>[])));
    final byKey = <String, CalendarEvent>{};
    for (final e in all.expand((x) => x)) {
      final k = eventKey(e);
      final kept = byKey[k];
      // Keep the first copy, filling in what it lacks from the others.
      byKey[k] = kept == null ? e : _fill(kept, e);
    }
    // Ties keep the order the sources gave (List.sort is not stable).
    final order = [for (final (i, e) in byKey.values.indexed) (i, e)]..sort((a, b) => _byStart(a.$2, b.$2) != 0 ? _byStart(a.$2, b.$2) : a.$1.compareTo(b.$1));
    return [for (final (_, e) in order) e];
  }

  /// Same title (ignoring case, spaces and punctuation) and same moment: the instant
  /// to the minute for timed events (providers differ in time zone), the day for
  /// all-day ones.
  static String eventKey(CalendarEvent e) {
    final title = e.title.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '');
    final when = e.allDay ? 'd${e.start.year}-${e.start.month}-${e.start.day}' : 't${e.start.toUtc().millisecondsSinceEpoch ~/ 60000}';
    return '$title|$when';
  }

  static CalendarEvent _fill(CalendarEvent a, CalendarEvent b) => CalendarEvent(
        title: a.title,
        start: a.start,
        end: a.end,
        allDay: a.allDay,
        location: (a.location ?? '').trim().isEmpty ? b.location : a.location,
        calendar: a.calendar ?? b.calendar,
        latitude: a.latitude ?? b.latitude,
        longitude: a.longitude ?? b.longitude,
      );

  static int _byStart(CalendarEvent a, CalendarEvent b) {
    if (a.allDay != b.allDay) return a.allDay ? -1 : 1; // all-day events first, as on the receipt
    return a.start.compareTo(b.start);
  }
}

/// A birthday calendar entry reduced to the name: "Compleanno di Ada Rossi",
/// "Ada Rossi's Birthday", "Ada Rossi's 30th Birthday" → "Ada Rossi".
String birthdayName(String title) {
  var t = title.trim();
  t = t.replaceFirst(RegExp(r'^(compleanno di|buon compleanno|birthday of|birthday:)\s+', caseSensitive: false), '');
  t = t.replaceFirst(RegExp(r"[’']s?\s+(\d+\w*\s+)?birthday$", caseSensitive: false), '');
  t = t.replaceFirst(RegExp(r'\s*[-–—:]\s*(compleanno|birthday)$', caseSensitive: false), '');
  return t.trim();
}
