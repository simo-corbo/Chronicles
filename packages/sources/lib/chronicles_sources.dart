/// Where the edition's content comes from. Each domain has a small interface
/// ([WeatherSource], [NewsSource], [WikipediaSource], [AgendaSource], [ReminderSource])
/// and interchangeable implementations. Pure Dart: device providers live in the app.
library;

export 'src/agenda.dart';
export 'src/discord.dart';
export 'src/geocoding.dart';
export 'src/http.dart' show SourceException;
export 'src/news.dart';
export 'src/weather.dart';
export 'src/wikipedia.dart';
