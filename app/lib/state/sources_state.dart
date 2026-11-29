import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../platform/device_agenda.dart';
import 'accounts_state.dart';
import 'settings_state.dart';

/// One HTTP client for all sources; tests override it with a mock.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final weatherSourceProvider = Provider<WeatherSource>((ref) => OpenMeteoWeather(ref.watch(httpClientProvider)));
final newsSourceProvider = Provider<NewsSource>((ref) => RssNews(ref.watch(httpClientProvider)));
final geocodingProvider = Provider<GeocodingSource>((ref) => OpenMeteoGeocoding(ref.watch(httpClientProvider)));
final wikipediaSourceProvider = Provider<WikipediaSource>((ref) => WikimediaFeed(ref.watch(httpClientProvider)));

final deviceAgendaProvider = Provider<DeviceAgenda>((_) => const DeviceAgenda());

/// Calendar and reminders access on this phone. Only reads the current permission:
/// the system prompt is shown by the onboarding step (or from settings), never on its own.
final deviceAccessProvider = FutureProvider<({bool calendar, bool reminders})>((ref) async {
  final device = ref.watch(deviceAgendaProvider);
  Future<bool> granted({required bool reminders}) async {
    try {
      return await device.status(reminders: reminders) == DeviceAccess.granted;
    } on Object {
      return false; // no native side (tests) or platform error: the block stays empty
    }
  }

  return (calendar: await granted(reminders: false), reminders: await granted(reminders: true));
});

/// Asks for calendar and reminders access (system prompts), then refreshes the agenda.
Future<void> requestDeviceAccess(WidgetRef ref) async {
  final device = ref.read(deviceAgendaProvider);
  for (final reminders in const [false, true]) {
    try {
      await device.requestAccess(reminders: reminders);
    } on Object {
      // denied or unavailable: the edition simply has no agenda
    }
  }
  ref.invalidate(deviceAccessProvider);
}

/// Agenda providers in use: the phone plus the linked Google and Microsoft accounts.
/// The same event seen twice (a Google calendar also synced on the phone) is merged.
final agendaSourcesProvider = FutureProvider<List<AgendaSource>>((ref) async {
  final access = await ref.watch(deviceAccessProvider.future);
  final settings = ref.watch(editionSettingsProvider);
  return [
    if (access.calendar) FilteredAgenda(ref.watch(deviceAgendaProvider), excludedNames: settings.excludedCalendars),
    for (final source in ref.watch(accountAgendasProvider)) FilteredAgenda(source, excludedNames: settings.excludedCalendars),
  ];
});

/// Reminder providers in use, each with the list to print.
final reminderSourcesProvider = FutureProvider<List<(ReminderSource, String)>>((ref) async {
  final access = await ref.watch(deviceAccessProvider.future);
  final settings = ref.watch(editionSettingsProvider);
  return [if (access.reminders) (ref.watch(deviceAgendaProvider), settings.reminderList)];
});
