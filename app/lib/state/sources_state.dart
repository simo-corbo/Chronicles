import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../platform/device_agenda.dart';
import 'accounts_state.dart';
import 'ics_state.dart';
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
final airSourceProvider = Provider<OpenMeteoAir>((ref) => OpenMeteoAir(ref.watch(httpClientProvider)));
final almanacSourceProvider = Provider<AlmanacSource>((ref) => AlmanacSource(ref.watch(httpClientProvider)));
final fuelSourceProvider = Provider<FuelSource>((ref) => FuelSource(ref.watch(httpClientProvider)));
final ratesSourceProvider = Provider<FrankfurterRates>((ref) => FrankfurterRates(ref.watch(httpClientProvider)));
final quotesSourceProvider = Provider<QuotesSource>((ref) => YahooQuotes(ref.watch(httpClientProvider)));
final strikesSourceProvider = Provider<MitStrikes>((ref) => MitStrikes(ref.watch(httpClientProvider)));
final paintingsSourceProvider = Provider<ArtInstitutePaintings>((ref) => ArtInstitutePaintings(ref.watch(httpClientProvider)));

final deviceAgendaProvider = Provider<DeviceAgenda>((_) => const DeviceAgenda());

/// Calendar and reminders access on this phone. Only reads the current permission:
/// the system prompt is shown by the setup step or from settings, never on its own.
final deviceAccessProvider = FutureProvider<({bool calendar, bool reminders})>((ref) async {
  final s = await ref.watch(deviceAccessStatusProvider.future);
  return (calendar: s.calendar == DeviceAccess.granted, reminders: s.reminders == DeviceAccess.granted);
});

/// The same, with "not asked yet" and "refused" told apart (settings shows the right action).
final deviceAccessStatusProvider = FutureProvider<({DeviceAccess calendar, DeviceAccess reminders})>((ref) async {
  final device = ref.watch(deviceAgendaProvider);
  Future<DeviceAccess> status({required bool reminders}) async {
    try {
      return await device.status(reminders: reminders);
    } on Object {
      return DeviceAccess.unsupported; // no native side (tests) or platform error: the block stays empty
    }
  }

  return (calendar: await status(reminders: false), reminders: await status(reminders: true));
});

/// Re-reads the permission (e.g. back from the system settings); refreshes the agenda
/// only when it changed.
Future<void> recheckDeviceAccess(ProviderContainer container) async {
  final before = container.read(deviceAccessStatusProvider).value;
  final device = container.read(deviceAgendaProvider);
  try {
    final now = (calendar: await device.status(), reminders: await device.status(reminders: true));
    if (before == null || now != before) container.invalidate(deviceAccessStatusProvider);
  } on Object {
    // no native side
  }
}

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
  ref.invalidate(deviceAccessStatusProvider);
}

/// Every calendar source, unfiltered: the phone, the linked Google and Microsoft accounts,
/// the calendars added by link.
final calendarSourcesProvider = FutureProvider<List<AgendaSource>>((ref) async {
  final access = await ref.watch(deviceAccessProvider.future);
  return [if (access.calendar) ref.watch(deviceAgendaProvider), ...ref.watch(accountAgendasProvider), ...await ref.watch(icsAgendasProvider.future)];
});

/// Agenda providers in use, without birthday and holiday calendars. The same event seen
/// twice (a Google calendar also synced on the phone) is merged by [MergedAgenda].
final agendaSourcesProvider = FutureProvider<List<AgendaSource>>((ref) async {
  final settings = ref.watch(editionSettingsProvider);
  return [for (final s in await ref.watch(calendarSourcesProvider.future)) FilteredAgenda(s, excludedNames: settings.excludedCalendars)];
});

/// Only the birthday calendars, for the birthdays block.
final birthdaySourcesProvider = FutureProvider<List<AgendaSource>>((ref) async {
  final settings = ref.watch(editionSettingsProvider);
  return [for (final s in await ref.watch(calendarSourcesProvider.future)) FilteredAgenda(s, onlyNames: settings.birthdayCalendars)];
});

/// Reminder providers in use, each with the list to print.
final reminderSourcesProvider = FutureProvider<List<(ReminderSource, String)>>((ref) async {
  final access = await ref.watch(deviceAccessProvider.future);
  final settings = ref.watch(editionSettingsProvider);
  return [if (access.reminders) (ref.watch(deviceAgendaProvider), settings.reminderList)];
});
