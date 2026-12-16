import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/foundation.dart';

import '../receipt/edition_data.dart';

/// Debug-only: `--dart-define=CHRONICLES_SAMPLE=true` fills the edition with invented,
/// neutral data and fetches nothing (README screenshots: no real news or people).
const sampleMode = kDebugMode && bool.fromEnvironment('CHRONICLES_SAMPLE');

/// [d] with the fetched parts replaced by sample ones; games, riddle and settings kept.
EditionData withSample(EditionData d) {
  final day = d.date;
  DateTime at(int h, int m) => DateTime(day.year, day.month, day.day, h, m);
  const milano = Place('Milano', 45.4642, 9.19);
  const parts = [
    PartWeather(part: DayPart('Mattina', 'MAT', 7, 12), temperature: 8, rainProbability: 5, code: 1, isDay: true),
    PartWeather(part: DayPart('Pomeriggio', 'POM', 12, 18), temperature: 13, rainProbability: 10, code: 2, isDay: true),
    PartWeather(part: DayPart('Sera', 'SERA', 18, 23), temperature: 9, rainProbability: 20, code: 3, isDay: false),
  ];
  NewsItem item(String title, String lead) => NewsItem(title: title, lead: lead, source: 'Esempio');
  Quote quote(String symbol, String name, double price, double previous, List<double> closes) =>
      Quote(pick: StockPick(symbol, name), currency: 'EUR', price: price, previous: previous, closes: closes, time: day.subtract(const Duration(days: 1)));
  return EditionData(
    date: d.date,
    updatedAt: d.updatedAt,
    title: d.title,
    weather: const [DayWeather(place: milano, code: 2, minTemperature: 6, maxTemperature: 13, rainProbability: 10, sunrise: '07:38', sunset: '16:42', parts: parts, rainWindows: [(18, 21)], uvMax: 2.1, gustsMax: 28, windMax: 12, humidity: 68)],
    events: [
      CalendarEvent(title: 'Riunione di gruppo', start: at(9, 30), end: at(10, 30), location: 'Aula 2'),
      CalendarEvent(title: 'Seminario del dipartimento', start: at(14, 0), end: at(15, 30)),
      CalendarEvent(title: 'Revisione del capitolo 3', start: at(16, 30), end: at(17, 30)),
    ],
    reminders: const [Reminder(title: 'Prenotare la sala per giovedì'), Reminder(title: 'Restituire i libri in biblioteca')],
    news: [
      NewsSection('Italia', [
        item('Treni regionali, nuovo orario dal 14 dicembre', 'Più corse la mattina sulle linee suburbane.'),
        item('Biblioteche aperte anche la domenica in dieci città', 'La sperimentazione dura fino a marzo.'),
      ]),
      NewsSection('Mondo', [item('Accordo sul clima: i punti principali', 'Il testo finale sarà votato la prossima settimana.')]),
      NewsSection('Tecnologia', [item('Una batteria al sodio per le biciclette elettriche', 'Meno costosa e più facile da riciclare.')]),
    ],
    featured: d.featured,
    onThisDay: d.onThisDay,
    sudoku: d.sudoku,
    previousSudoku: d.previousSudoku,
    mail: d.mail,
    tomorrowEvents: [CalendarEvent(title: 'Lezione di statistica', start: at(10, 0).add(const Duration(days: 1)), end: at(12, 0).add(const Duration(days: 1)))],
    tomorrowWeather: const DayWeather(place: milano, code: 61, minTemperature: 5, maxTemperature: 10, rainProbability: 70, sunrise: '07:39', sunset: '16:42', parts: [], rainWindows: []),
    birthdays: const ['Giulia'],
    mostRead: d.mostRead,
    inTheNews: d.inTheNews,
    picture: null,
    air: d.air,
    moon: d.moon,
    countdowns: d.countdowns,
    bins: d.bins,
    rates: Rates(base: 'EUR', date: day.subtract(const Duration(days: 1)), rates: const [Rate('USD', 1.0824, 1.0791), Rate('GBP', 0.8412, 0.8420), Rate('CHF', 0.9375, 0.9375)]),
    quotes: [
      quote('FTSEMIB.MI', 'FTSE MIB', 43215, 42980, const [41900, 42200, 42050, 42600, 42800, 42500, 42980, 43215]),
      quote('^GSPC', 'S&P 500', 6402.5, 6420.1, const [6280, 6330, 6390, 6410, 6375, 6440, 6420.1, 6402.5]),
    ],
    strikes: d.strikes,
    headline: d.headline,
    skyPicture: d.skyPicture,
    coverPicture: null,
    noteLines: d.noteLines,
    wordSearch: d.wordSearch,
    maze: d.maze,
    nonogram: d.nonogram,
    riddle: d.riddle,
    previousRiddle: d.previousRiddle,
    didYouKnow: d.didYouKnow,
    sources: const ['Dati di esempio'],
    weatherWind: d.weatherWind,
    weatherHumidity: d.weatherHumidity,
    weatherUv: d.weatherUv,
    weatherRain: d.weatherRain,
    agendaDetails: d.agendaDetails,
    calendarMarks: d.calendarMarks,
    newsTitlesOnly: d.newsTitlesOnly,
    reader: d.reader,
    motto: d.motto,
    earLeft: d.earLeft,
    earRight: d.earRight,
    logo: d.logo,
    headlineOrder: d.headlineOrder,
    customHeadline: d.customHeadline,
    quote: d.quote,
    word: d.word,
    saints: d.saints,
    horoscope: d.horoscope,
    fuel: d.fuel,
  );
}
