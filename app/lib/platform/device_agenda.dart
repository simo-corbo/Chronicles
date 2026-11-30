import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/services.dart';

/// Permission state of a device data store.
enum DeviceAccess { granted, denied, unknown, unsupported }

/// Phone calendar and reminders (EventKit on iOS, CalendarContract on Android) behind
/// the same interfaces as the Google and Microsoft modules. The native side only reads;
/// nothing is stored or sent anywhere.
class DeviceAgenda implements AgendaSource, ReminderSource {
  const DeviceAgenda([this._channel = const MethodChannel('chronicles/device_agenda')]);

  final MethodChannel _channel;

  @override
  String get provider => 'device';

  Future<DeviceAccess> status({bool reminders = false}) async {
    final s = await _channel.invokeMethod<String>('status', {'kind': reminders ? 'reminders' : 'calendar'});
    return DeviceAccess.values.firstWhere((v) => v.name == s, orElse: () => DeviceAccess.unknown);
  }

  /// Shows the system prompt if the user has not decided yet.
  Future<bool> requestAccess({bool reminders = false}) async =>
      await _channel.invokeMethod<bool>('requestAccess', {'kind': reminders ? 'reminders' : 'calendar'}) ?? false;

  /// The app's page in the system settings, where a refused access can be changed.
  Future<void> openSettings() => _channel.invokeMethod<void>('openSettings');

  @override
  Future<List<CalendarInfo>> calendars() async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>('calendars', {'kind': 'calendar'}) ?? const [];
    return [for (final c in list) CalendarInfo(id: c['id']! as String, name: c['name']! as String, provider: provider)];
  }

  @override
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds}) async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>('events', {
          'from': from.millisecondsSinceEpoch,
          'to': to.millisecondsSinceEpoch,
          if (calendarIds != null) 'calendarIds': calendarIds.toList(),
        }) ??
        const [];
    return [for (final e in list) eventFromMap(e)];
  }

  @override
  Future<List<String>> lists() async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>('calendars', {'kind': 'reminders'}) ?? const [];
    return [for (final c in list) c['name']! as String];
  }

  @override
  Future<List<Reminder>> open(String list) async {
    final items = await _channel.invokeListMethod<Map<Object?, Object?>>('reminders', {'list': list}) ?? const [];
    return [
      for (final r in items)
        Reminder(
          title: r['title']! as String,
          due: r['due'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['due']! as int),
          list: r['list'] as String?,
        ),
    ];
  }

  /// Maps a native event. Android stores all-day events at UTC midnight: they are
  /// turned into local dates so "all day on the 30th" stays the 30th everywhere.
  static CalendarEvent eventFromMap(Map<Object?, Object?> e) {
    final allDay = e['allDay'] as bool? ?? false;
    DateTime time(String key) {
      final t = DateTime.fromMillisecondsSinceEpoch(e[key]! as int, isUtc: e['allDayUtc'] == true);
      return e['allDayUtc'] == true ? DateTime(t.year, t.month, t.day) : t;
    }

    return CalendarEvent(
      title: e['title'] as String? ?? '',
      start: time('start'),
      end: time('end'),
      allDay: allDay,
      location: e['location'] as String?,
      calendar: e['calendar'] as String?,
      latitude: (e['latitude'] as num?)?.toDouble(),
      longitude: (e['longitude'] as num?)?.toDouble(),
    );
  }
}

/// Keeps only the calendars meant for the agenda (birthdays and holidays have their own
/// places on the receipt), matching by name as the Python edition did.
class FilteredAgenda implements AgendaSource {
  FilteredAgenda(this.inner, {this.excludedNames = const [], this.onlyNames});
  final AgendaSource inner;
  final List<String> excludedNames;

  /// When set, only calendars matching one of these names (the birthdays block).
  final List<String>? onlyNames;

  @override
  String get provider => inner.provider;

  @override
  Future<List<CalendarInfo>> calendars() => inner.calendars();

  @override
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds}) async {
    final all = await inner.events(from, to, calendarIds: calendarIds);
    bool matches(String? name, List<String> names) => name != null && names.any((x) => name.toLowerCase().contains(x.toLowerCase()));
    final only = onlyNames;
    return [
      for (final e in all)
        if (only == null ? !matches(e.calendar, excludedNames) : matches(e.calendar, only)) e,
    ];
  }
}
