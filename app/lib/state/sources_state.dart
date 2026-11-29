import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// One HTTP client for all sources; tests override it with a mock.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final weatherSourceProvider = Provider<WeatherSource>((ref) => OpenMeteoWeather(ref.watch(httpClientProvider)));
final newsSourceProvider = Provider<NewsSource>((ref) => RssNews(ref.watch(httpClientProvider)));
final wikipediaSourceProvider = Provider<WikipediaSource>((ref) => WikimediaFeed(ref.watch(httpClientProvider)));

/// Agenda and reminder providers the user connected. Empty until the phone module
/// (EventKit / Android calendar) and the Google/Microsoft modules land.
final agendaSourcesProvider = Provider<List<AgendaSource>>((_) => const []);
final reminderSourcesProvider = Provider<List<(ReminderSource, String)>>((_) => const []);
