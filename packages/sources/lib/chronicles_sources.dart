/// Where the edition's content comes from. Each domain has a small interface
/// ([WeatherSource], [NewsSource], [WikipediaSource], [AgendaSource], [ReminderSource])
/// and interchangeable implementations. Pure Dart: device providers live in the app.
library;

export 'src/agenda.dart';
export 'src/almanac.dart';
export 'src/discord.dart';
export 'src/extras.dart';
export 'src/fuel.dart';
export 'src/geocoding.dart';
export 'src/google.dart';
export 'src/http.dart' show SourceException;
export 'src/ics.dart';
export 'src/mail.dart';
export 'src/microsoft.dart';
export 'src/news.dart';
export 'src/stocks.dart';
export 'src/oauth.dart';
export 'src/weather.dart';
export 'src/wikipedia.dart';
