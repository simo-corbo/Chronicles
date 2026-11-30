import 'package:chronicles/platform/device_agenda.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:chronicles/state/edition_data_state.dart';
import 'package:chronicles/state/games_state.dart';
import 'package:chronicles/state/sources_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('chronicles/device_agenda');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  final day = DateTime(2026, 11, 30);
  final nineAm = day.add(const Duration(hours: 9));

  var calendarStatus = 'granted';

  setUp(() {
    calls.clear();
    calendarStatus = 'granted';
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'status' => (call.arguments as Map)['kind'] == 'reminders' ? 'unknown' : calendarStatus,
        'requestAccess' => true,
        'calendars' => [
            {'id': 'a', 'name': 'Lavoro'},
            {'id': 'b', 'name': 'Birthdays'},
          ],
        'events' => [
            {'title': 'Riunione', 'start': nineAm.millisecondsSinceEpoch, 'end': nineAm.add(const Duration(hours: 1)).millisecondsSinceEpoch, 'allDay': false, 'location': 'Sala', 'calendar': 'Lavoro'},
            {'title': 'Compleanno di Anna', 'start': day.millisecondsSinceEpoch, 'end': day.millisecondsSinceEpoch, 'allDay': true, 'calendar': 'Birthdays'},
            // Android: all-day events at UTC midnight.
            {'title': 'Ferie', 'start': DateTime.utc(2026, 11, 30).millisecondsSinceEpoch, 'end': DateTime.utc(2026, 12, 1).millisecondsSinceEpoch, 'allDay': true, 'allDayUtc': true, 'calendar': 'Lavoro'},
          ],
        'reminders' => [
            {'title': 'Ritirare il pacco', 'due': null, 'list': 'Chronicles'},
          ],
        _ => null,
      };
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('maps events, keeping all-day Android events on their local date', () async {
    final events = await const DeviceAgenda().events(day, day.add(const Duration(days: 1)));
    expect(events.map((e) => e.title), ['Riunione', 'Compleanno di Anna', 'Ferie']);
    expect(events.first.start, nineAm);
    expect(events.first.location, 'Sala');
    expect(events.last.start, DateTime(2026, 11, 30), reason: 'UTC midnight becomes the local date');
    expect(events.last.start.isUtc, isFalse);
    final args = calls.last.arguments as Map;
    expect(args['from'], day.millisecondsSinceEpoch);
  });

  test('filtered agenda drops birthday and holiday calendars', () async {
    final agenda = FilteredAgenda(const DeviceAgenda(), excludedNames: const ['Birthdays', 'Festività']);
    final events = await agenda.events(day, day.add(const Duration(days: 1)));
    expect(events.map((e) => e.title), ['Riunione', 'Ferie']);
  });

  test('birthday calendars only, reduced to names', () async {
    final agenda = FilteredAgenda(const DeviceAgenda(), onlyNames: const ['Birthdays', 'Compleanni']);
    final events = await agenda.events(day, day.add(const Duration(days: 1)));
    expect(events.map((e) => birthdayName(e.title)), ['Anna']);
  });

  test('reads the chosen reminder list', () async {
    final reminders = await const DeviceAgenda().open('Chronicles');
    expect(reminders.single.title, 'Ritirare il pacco');
    expect((calls.last.arguments as Map)['list'], 'Chronicles');
  });

  test('reports access per store', () async {
    expect(await const DeviceAgenda().status(), DeviceAccess.granted);
    expect(await const DeviceAgenda().status(reminders: true), DeviceAccess.unknown);
    expect(await const DeviceAgenda().requestAccess(reminders: true), isTrue);
  });

  test('implements the shared interfaces', () {
    expect(const DeviceAgenda(), isA<AgendaSource>());
    expect(const DeviceAgenda(), isA<ReminderSource>());
  });

  test('the edition loads the phone calendar as soon as access is granted', () async {
    calendarStatus = 'unknown';
    final c = ProviderContainer(overrides: [
      storeProvider.overrideWithValue(MemoryStore()),
      todayProvider.overrideWithValue(day),
      httpClientProvider.overrideWithValue(MockClient((_) async => http.Response('', 404))),
    ]);
    addTearDown(c.dispose);
    final sub = c.listen(editionDataProvider, (_, _) {});
    addTearDown(sub.close);
    expect((await c.read(editionDataProvider.future)).events, isEmpty, reason: 'not asked yet: nothing read');

    calendarStatus = 'granted';
    await recheckDeviceAccess(c);
    final events = (await c.read(editionDataProvider.future)).events;
    expect(events.map((e) => e.title), ['Ferie', 'Riunione'], reason: 'birthdays have their own block');
  });
}
