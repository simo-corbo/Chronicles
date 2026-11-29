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

  Future<List<CalendarEvent>> events(DateTime from, DateTime to) async {
    final all = await Future.wait(sources.map((s) => s.events(from, to).catchError((Object _) => <CalendarEvent>[])));
    final seen = <String>{};
    return [
      for (final e in all.expand((x) => x).toList()..sort(_byStart))
        if (seen.add('${e.title.trim().toLowerCase()}|${e.start.toIso8601String()}')) e,
    ];
  }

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
