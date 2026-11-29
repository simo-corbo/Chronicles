import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../platform/device_agenda.dart';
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

/// Calendar and reminders access on this phone. Until onboarding asks for it step by
/// step (docs/PLAN.md), the system prompt is shown once at first use.
final deviceAccessProvider = FutureProvider<({bool calendar, bool reminders})>((ref) async {
  final device = ref.watch(deviceAgendaProvider);
  Future<bool> ensure({required bool reminders}) async {
    try {
      return switch (await device.status(reminders: reminders)) {
        DeviceAccess.granted => true,
        DeviceAccess.unknown => await device.requestAccess(reminders: reminders),
        _ => false,
      };
    } on Object {
      return false; // no native side (tests) or platform error: the block stays empty
    }
  }

  final calendar = await ensure(reminders: false);
  final reminders = await ensure(reminders: true);
  return (calendar: calendar, reminders: reminders);
});

/// Agenda providers in use: the phone for now; Google and Microsoft join this list.
final agendaSourcesProvider = FutureProvider<List<AgendaSource>>((ref) async {
  final access = await ref.watch(deviceAccessProvider.future);
  final settings = ref.watch(editionSettingsProvider);
  return [
    if (access.calendar) FilteredAgenda(ref.watch(deviceAgendaProvider), excludedNames: settings.excludedCalendars),
  ];
});

/// Reminder providers in use, each with the list to print.
final reminderSourcesProvider = FutureProvider<List<(ReminderSource, String)>>((ref) async {
  final access = await ref.watch(deviceAccessProvider.future);
  final settings = ref.watch(editionSettingsProvider);
  return [if (access.reminders) (ref.watch(deviceAgendaProvider), settings.reminderList)];
});
