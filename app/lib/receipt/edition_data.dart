import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_sources/chronicles_sources.dart';

import 'picture.dart';

/// Everything one edition prints, already fetched. Pure data: the renderer turns it
/// into paper, the assembler fills it from the sources. Missing pieces are empty.
class EditionData {
  const EditionData({
    required this.date,
    required this.title,
    this.updatedAt,
    this.weather = const [],
    this.events = const [],
    this.reminders = const [],
    this.news = const [],
    this.featured,
    this.onThisDay = const [],
    this.sudoku,
    this.previousSudoku,
    this.mail = const [],
    this.mailSubjects = true,
    this.tomorrowEvents = const [],
    this.tomorrowWeather,
    this.birthdays = const [],
    this.mostRead = const [],
    this.inTheNews = const [],
    this.picture,
    this.air,
    this.moon = false,
    this.countdowns = const [],
    this.bins = const [],
    this.rates,
    this.quotes = const [],
    this.strikes = const [],
    this.headline = false,
    this.skyPicture = false,
    this.coverPicture,
    this.noteLines = 0,
    this.wordSearch,
    this.maze,
    this.nonogram,
    this.chess,
    this.previousChess,
    this.riddle,
    this.previousRiddle,
    this.didYouKnow = const [],
    this.sources = const [],
    this.weatherWind = false,
    this.weatherHumidity = false,
    this.weatherUv = false,
    this.weatherRain = false,
    this.agendaDetails = true,
    this.calendarMarks = const {},
    this.newsTitlesOnly = false,
    this.reader = '',
    this.motto = '',
    this.earLeft = 'weather',
    this.earRight = 'number',
    this.logo,
    this.headlineOrder = const [],
    this.customHeadline,
    this.quote,
    this.word,
    this.saints = const [],
    this.horoscope,
    this.fuel,
  });

  /// The quote of the day, or the word of the day instead.
  final DailyQuote? quote;
  final DailyWord? word;

  /// The saints of the day and the reader's horoscope.
  final List<String> saints;
  final Horoscope? horoscope;

  /// Average fuel prices of the reader's region.
  final FuelPrices? fuel;

  /// The order in which headline topics are tried (see headlineTopics); empty for the default.
  final List<String> headlineOrder;

  /// The reader's own headline for today, if they wrote one.
  final String? customHeadline;

  /// Who the paper is for (the masthead's ear can say so).
  final String reader;

  /// A line under the masthead, or empty.
  final String motto;

  /// What the masthead's ears say: `weather`, `number`, `date`, `reader`, `sun` or `none`.
  final String earLeft;
  final String earRight;

  /// A [MastheadLogo] name, or null for none.
  final String? logo;

  /// Weather details printed under the forecast.
  final bool weatherWind;
  final bool weatherHumidity;
  final bool weatherUv;
  final bool weatherRain;

  /// Agenda: where and until when, under each event.
  final bool agendaDetails;

  /// Agenda: calendar name → [CalendarMark] name, printed before its events.
  final Map<String, String> calendarMarks;

  /// News: titles only.
  final bool newsTitlesOnly;

  final DateTime date;

  /// When the sources were read.
  final DateTime? updatedAt;

  /// Masthead text, e.g. "Simone's Chronicles".
  final String title;
  final List<DayWeather> weather;
  final List<CalendarEvent> events;
  final List<Reminder> reminders;
  final List<NewsSection> news;
  final FeaturedArticle? featured;
  final List<HistoricalEvent> onThisDay;
  final Sudoku? sudoku;

  /// The previous edition's puzzle, whose solution is printed next to today's.
  final Sudoku? previousSudoku;

  /// Unread mail per linked account (sender and subject only).
  final List<MailSummary> mail;

  /// Subjects printed, or only senders.
  final bool mailSubjects;

  /// Tomorrow: the agenda and the weather of the first place.
  final List<CalendarEvent> tomorrowEvents;
  final DayWeather? tomorrowWeather;

  /// Names of today's birthdays.
  final List<String> birthdays;

  /// Wikipedia: most read yesterday, "in the news", picture of the day.
  final List<String> mostRead;
  final List<String> inTheNews;
  final PrintPicture? picture;

  /// Air quality and pollen for the first place; whether to print the moon phase.
  final AirQuality? air;
  final bool moon;

  /// (title, days left).
  final List<(String, int)> countdowns;

  /// Bins to put out this evening.
  final List<String> bins;
  final Rates? rates;
  final List<Quote> quotes;
  final List<Strike> strikes;

  /// Whether the day's headline is printed under the masthead (see headline.dart).
  final bool headline;

  /// Whether the day's sky is drawn as a halftone picture under the headline.
  final bool skyPicture;

  /// A photo or a painting under the headline instead of the sky (see `cover`).
  final PrintPicture? coverPicture;

  /// Ruled lines for handwritten notes; 0 = no notes block.
  final int noteLines;

  /// The day's other games (only one of sudoku, word search and maze is set).
  final WordSearch? wordSearch;
  final Maze? maze;

  /// Today's nonogram, when it is one of the paper's games.
  final Nonogram? nonogram;

  /// The chess problem, and the previous one for its solution.
  final ChessProblem? chess;
  final ChessProblem? previousChess;

  /// The riddle of the day and yesterday's, whose answer is printed today.
  final Riddle? riddle;
  final Riddle? previousRiddle;

  /// "Did you know…" hooks (English Wikipedia).
  final List<String> didYouKnow;

  /// Credits printed in the footer.
  final List<String> sources;
}

/// Language of the printed receipt, independent of the app language.
class ReceiptStrings {
  const ReceiptStrings._(this.code, this.days, this.months, this.words, this.weather);

  final String code;
  final List<String> days;
  final List<String> months;
  final Map<String, String> words;
  final Map<int, String> weather;

  String operator [](String key) => words[key] ?? key;

  String weatherName(int code) => weather[code] ?? weather[_nearest(code)] ?? '';
  int _nearest(int code) => weather.keys.where((k) => k <= code).fold(0, (a, b) => b > a ? b : a);

  static ReceiptStrings of(String code) => code == 'en' ? en : it;

  static const it = ReceiptStrings._(
    'it',
    ['Lunedì', 'Martedì', 'Mercoledì', 'Giovedì', 'Venerdì', 'Sabato', 'Domenica'],
    ['gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno', 'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'],
    {
      'year': 'Anno', 'number': 'N.', 'morning': 'Edizione del mattino', 'weather': 'Meteo', 'sunrise': 'Alba', 'sunset': 'Tramonto',
      'rain': 'pioggia', 'agenda': 'Agenda', 'events': 'impegni', 'event': 'impegno', 'noEvents': 'Nessun impegno.', 'allDay': 'Tutto il giorno',
      'until': 'fino', 'reminders': 'Promemoria', 'news': 'Notizie', 'wikipedia': 'Wikipedia', 'featured': 'Voce del giorno',
      'onThisDay': 'Accadde oggi', 'sudoku': 'Sudoku', 'level.easy': 'Difficoltà facile', 'level.medium': 'Difficoltà media',
      'level.hard': 'Difficoltà difficile', 'scan': 'Inquadra per la soluzione', 'solution': 'Soluzione di ieri', 'printed': 'Stampato il', 'at': 'alle', 'sources': 'Fonti',
      'ear.sun': 'Sole', 'ear.for': 'Per',
      'quote': 'Citazione del giorno', 'word': 'Parola del giorno', 'wordEnglish': 'in inglese, da Wiktionary', 'almanac': 'Santi e oroscopo', 'saints': 'Santi del giorno',
      'horoscope': 'Oroscopo', 'horoscopeEnglish': 'in inglese, per gioco', 'fuel': 'Carburanti', 'fuel.Benzina': 'Benzina', 'fuel.Gasolio': 'Gasolio', 'fuel.GPL': 'GPL',
      'fuel.Metano': 'Metano', 'fuel.SELF': 'self', 'fuel.SERVITO': 'servito', 'fuelUnit': '€/l', 'fuelUnitKg': '€/kg', 'fuelSource': 'media regionale MIMIT',
      'sign.aries': 'Ariete', 'sign.taurus': 'Toro', 'sign.gemini': 'Gemelli', 'sign.cancer': 'Cancro', 'sign.leo': 'Leone', 'sign.virgo': 'Vergine',
      'sign.libra': 'Bilancia', 'sign.scorpio': 'Scorpione', 'sign.sagittarius': 'Sagittario', 'sign.capricorn': 'Capricorno', 'sign.aquarius': 'Acquario', 'sign.pisces': 'Pesci',
      'wind': 'Vento', 'gusts': 'raffiche', 'humidity': 'Umidità', 'uv': 'UV', 'uv.low': 'basso', 'uv.moderate': 'moderato', 'uv.high': 'alto',
      'uv.veryHigh': 'molto alto', 'uv.extreme': 'estremo', 'rainHours': 'Pioggia',
      'air': 'Aria', 'aqi.good': 'buona', 'aqi.fair': 'discreta', 'aqi.moderate': 'mediocre', 'aqi.poor': 'scadente', 'aqi.veryPoor': 'pessima',
      'aqi.extremelyPoor': 'pessima', 'pollen': 'Pollini', 'pollen.grass': 'graminacee', 'pollen.birch': 'betulla', 'pollen.alder': 'ontano',
      'pollen.olive': 'olivo', 'pollen.mugwort': 'artemisia', 'pollen.ragweed': 'ambrosia', 'level.moderate': 'medi', 'level.high': 'alti',
      'moon.new': 'Luna nuova', 'moon.waxingCrescent': 'Luna crescente', 'moon.firstQuarter': 'Primo quarto', 'moon.waxingGibbous': 'Luna crescente',
      'moon.full': 'Luna piena', 'moon.waningGibbous': 'Luna calante', 'moon.lastQuarter': 'Ultimo quarto', 'moon.waningCrescent': 'Luna calante',
      'mostRead': 'Le più lette ieri', 'inTheNews': 'Nelle notizie', 'picture': 'Foto del giorno', 'countdowns': 'Mancano', 'day1': 'giorno', 'days': 'giorni',
      'todayIsTheDay': 'oggi', 'bins': 'Rifiuti', 'binsTonight': 'Stasera fuori', 'rates': 'Cambi', 'ratesSource': 'BCE', 'stocks': 'Borsa', 'stocksClose': 'chiusura', 'strikes': 'Scioperi',
      'curiosities': 'Lo sapevi che…', 'inEnglish': 'da Wikipedia, in inglese', 'riddle': 'Enigma del giorno', 'yesterdayAnswer': 'La risposta di ieri', 'wordsearch': 'Crucipuzzle', 'maze': 'Labirinto', 'nonogram': 'Nonogramma', 'nonogramHint': 'I numeri dicono quante caselle piene di fila ci sono, nell\'ordine, in ogni riga e colonna.', 'theme': 'Tema', 'mazeHint': 'Dall\'ingresso in alto a sinistra all\'uscita in basso a destra.', 'chess': 'Scacchi', 'mateIn1': 'Il bianco muove e dà matto in una mossa.', 'mateIn2': 'Il bianco muove e dà matto in due mosse.', 'chessYesterday': 'Soluzione di ieri',
      'notes': 'Note', 'abstract': 'Sommario', 'figure': 'Figura', 'references': 'Riferimenti',
      'tomorrow': 'Domani', 'freeDay': 'Giornata libera.', 'birthdays': 'Compleanni', 'birthdayToday': 'Oggi compie gli anni',
      'mail': 'Posta', 'unread': 'non lette', 'unreadOne': 'non letta', 'noMail': 'Nessuna mail importante da leggere.', 'mailImportant': 'importanti',
    },
    {
      0: 'Sereno', 1: 'Poco nuvoloso', 2: 'Parz. nuvoloso', 3: 'Coperto', 45: 'Nebbia', 51: 'Pioviggine', 56: 'Pioviggine gelata',
      61: 'Pioggia debole', 63: 'Pioggia', 65: 'Pioggia forte', 66: 'Pioggia gelata', 71: 'Neve debole', 73: 'Neve', 75: 'Neve forte',
      77: 'Nevischio', 80: 'Rovesci', 85: 'Rovesci di neve', 95: 'Temporale',
    },
  );

  static const en = ReceiptStrings._(
    'en',
    ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
    {
      'year': 'Year', 'number': 'No.', 'morning': 'Morning edition', 'weather': 'Weather', 'sunrise': 'Sunrise', 'sunset': 'Sunset',
      'rain': 'rain', 'agenda': 'Agenda', 'events': 'events', 'event': 'event', 'noEvents': 'Nothing scheduled.', 'allDay': 'All day',
      'until': 'until', 'reminders': 'Reminders', 'news': 'News', 'wikipedia': 'Wikipedia', 'featured': 'Featured article',
      'onThisDay': 'On this day', 'sudoku': 'Sudoku', 'level.easy': 'Easy', 'level.medium': 'Medium', 'level.hard': 'Hard',
      'scan': 'Scan for the solution', 'solution': 'Yesterday\'s solution', 'printed': 'Printed on', 'at': 'at', 'sources': 'Sources',
      'ear.sun': 'Sun', 'ear.for': 'For',
      'quote': 'Quote of the day', 'word': 'Word of the day', 'wordEnglish': 'from Wiktionary', 'almanac': 'Saints and horoscope', 'saints': 'Saints of the day',
      'horoscope': 'Horoscope', 'horoscopeEnglish': 'for fun', 'fuel': 'Fuel', 'fuel.Benzina': 'Petrol', 'fuel.Gasolio': 'Diesel', 'fuel.GPL': 'LPG',
      'fuel.Metano': 'Methane', 'fuel.SELF': 'self-service', 'fuel.SERVITO': 'served', 'fuelUnit': '€/l', 'fuelUnitKg': '€/kg', 'fuelSource': 'regional average, MIMIT',
      'sign.aries': 'Aries', 'sign.taurus': 'Taurus', 'sign.gemini': 'Gemini', 'sign.cancer': 'Cancer', 'sign.leo': 'Leo', 'sign.virgo': 'Virgo',
      'sign.libra': 'Libra', 'sign.scorpio': 'Scorpio', 'sign.sagittarius': 'Sagittarius', 'sign.capricorn': 'Capricorn', 'sign.aquarius': 'Aquarius', 'sign.pisces': 'Pisces',
      'wind': 'Wind', 'gusts': 'gusts', 'humidity': 'Humidity', 'uv': 'UV', 'uv.low': 'low', 'uv.moderate': 'moderate', 'uv.high': 'high',
      'uv.veryHigh': 'very high', 'uv.extreme': 'extreme', 'rainHours': 'Rain',
      'air': 'Air', 'aqi.good': 'good', 'aqi.fair': 'fair', 'aqi.moderate': 'moderate', 'aqi.poor': 'poor', 'aqi.veryPoor': 'very poor',
      'aqi.extremelyPoor': 'extremely poor', 'pollen': 'Pollen', 'pollen.grass': 'grass', 'pollen.birch': 'birch', 'pollen.alder': 'alder',
      'pollen.olive': 'olive', 'pollen.mugwort': 'mugwort', 'pollen.ragweed': 'ragweed', 'level.moderate': 'moderate', 'level.high': 'high',
      'moon.new': 'New moon', 'moon.waxingCrescent': 'Waxing crescent', 'moon.firstQuarter': 'First quarter', 'moon.waxingGibbous': 'Waxing gibbous',
      'moon.full': 'Full moon', 'moon.waningGibbous': 'Waning gibbous', 'moon.lastQuarter': 'Last quarter', 'moon.waningCrescent': 'Waning crescent',
      'mostRead': 'Most read yesterday', 'inTheNews': 'In the news', 'picture': 'Picture of the day', 'countdowns': 'Countdown', 'day1': 'day', 'days': 'days',
      'todayIsTheDay': 'today', 'bins': 'Bins', 'binsTonight': 'Out tonight', 'rates': 'Exchange rates', 'ratesSource': 'ECB', 'stocks': 'Markets', 'stocksClose': 'close', 'strikes': 'Strikes',
      'curiosities': 'Did you know…', 'inEnglish': 'from Wikipedia', 'riddle': 'Riddle of the day', 'yesterdayAnswer': "Yesterday's answer", 'wordsearch': 'Word search', 'maze': 'Maze', 'nonogram': 'Nonogram', 'nonogramHint': 'The numbers tell the runs of filled cells, in order, in each row and column.', 'theme': 'Theme', 'mazeHint': 'From the entrance top left to the exit bottom right.', 'chess': 'Chess', 'mateIn1': 'White to move and mate in one.', 'mateIn2': 'White to move and mate in two.', 'chessYesterday': "Yesterday's solution",
      'notes': 'Notes', 'abstract': 'Abstract', 'figure': 'Figure', 'references': 'References',
      'tomorrow': 'Tomorrow', 'freeDay': 'Nothing scheduled.', 'birthdays': 'Birthdays', 'birthdayToday': 'Birthday today',
      'mail': 'Mail', 'unread': 'unread', 'unreadOne': 'unread', 'noMail': 'Nothing important to read.', 'mailImportant': 'important',
    },
    {
      0: 'Clear', 1: 'Mostly clear', 2: 'Partly cloudy', 3: 'Overcast', 45: 'Fog', 51: 'Drizzle', 56: 'Freezing drizzle',
      61: 'Light rain', 63: 'Rain', 65: 'Heavy rain', 66: 'Freezing rain', 71: 'Light snow', 73: 'Snow', 75: 'Heavy snow',
      77: 'Snow grains', 80: 'Showers', 85: 'Snow showers', 95: 'Thunderstorm',
    },
  );
}

/// What a masthead ear says, top line and bottom line, or null for none: the weather,
/// the issue number, the date, the reader, sunrise and sunset.
(String, String)? earLines(String kind, EditionData d, ReceiptStrings s) {
  final w = d.weather.firstOrNull, day = d.date;
  final number = day.difference(DateTime(day.year)).inDays + 1;
  return switch (kind) {
    'weather' => w == null ? null : (w.place.name.toUpperCase(), '${w.maxTemperature}° / ${w.minTemperature}°'),
    'number' => ('${s['year']} ${_roman((day.year - 2025).clamp(1, 39))}'.toUpperCase(), '${s['number']} $number'),
    'date' => (s.days[day.weekday - 1].toUpperCase(), '${day.day} ${s.months[day.month - 1]}'),
    'reader' => d.reader.isEmpty ? null : (s['ear.for'].toUpperCase(), d.reader),
    'sun' => w == null ? null : (s['ear.sun'].toUpperCase(), '${w.sunrise} · ${w.sunset}'),
    _ => null,
  };
}

String _roman(int n) {
  const values = [10, 9, 5, 4, 1], symbols = ['X', 'IX', 'V', 'IV', 'I'];
  final out = StringBuffer();
  for (var i = 0; i < values.length; i++) {
    for (; n >= values[i]; n -= values[i]) {
      out.write(symbols[i]);
    }
  }
  return out.toString();
}
