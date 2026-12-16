import 'package:chronicles_sources/chronicles_sources.dart' show MailRules, StockPick;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../receipt/template.dart';

import '../storage/local_store.dart';

/// A news feed added by the user (any RSS/Atom address).
class CustomFeed {
  const CustomFeed({required this.id, required this.name, required this.url});
  final String id;
  final String name;
  final String url;
  Map<String, Object?> toJson() => {'id': id, 'name': name, 'url': url};
  factory CustomFeed.fromJson(Map<String, Object?> j) => CustomFeed(id: j['id']! as String, name: j['name']! as String, url: j['url']! as String);
}

/// "12 giorni alle vacanze".
class Countdown {
  const Countdown({required this.title, required this.date});
  final String title;
  final DateTime date;
  Map<String, Object?> toJson() => {'title': title, 'date': date.toIso8601String()};
  factory Countdown.fromJson(Map<String, Object?> j) => Countdown(title: j['title']! as String, date: DateTime.parse(j['date']! as String));
}

/// A bin collected on [weekday] (1 = Monday): the edition of the day before says to
/// put it out in the evening.
class BinRule {
  const BinRule({required this.weekday, required this.label});
  final int weekday;
  final String label;
  Map<String, Object?> toJson() => {'weekday': weekday, 'label': label};
  factory BinRule.fromJson(Map<String, Object?> j) => BinRule(weekday: j['weekday']! as int, label: j['label']! as String);
}

/// Settings of the smaller modules: extra Wikipedia parts, air and moon,
/// countdowns, bins, exchange rates, strikes, custom feeds. Saved on the phone only.
class ExtrasSettings {
  const ExtrasSettings({
    this.customFeeds = const [],
    this.headline = true,
    this.cover = 'sky',
    this.noteLines = 5,
    this.wikiMostRead = true,
    this.wikiNews = true,
    this.wikiPicture = false,
    this.airQuality = true,
    this.moon = true,
    this.countdowns = const [],
    this.bins = const [],
    this.currencyBase = 'EUR',
    this.currencies = const ['USD', 'GBP', 'CHF'],
    this.stocks = const [StockPick('FTSEMIB.MI', 'FTSE MIB'), StockPick('^GSPC', 'S&P 500')],
    this.strikeRegions = const [],
    this.strikeProvinces = const [],
    this.receiptStyle = 'newspaper',
    this.theme = 'system',
    this.game = 'rotate',
    this.sudokuLevel = 'medium',
    this.wordTheme = 'random',
    this.wordSize = 12,
    this.wordCount = 9,
    this.wordDirections = 'all',
    this.mazeSize = 'medium',
    this.chessMate = 2,
    this.rotation = const ['sudoku', 'wordsearch', 'maze', 'chess'],
    this.riddleSource = 'mixed',
    this.mailMarked = true,
    this.mailFlagged = true,
    this.mailHighPriority = true,
    this.mailSenders = const [],
    this.mailSubjects = true,
    this.weatherWind = true,
    this.weatherHumidity = true,
    this.weatherUv = true,
    this.weatherRain = true,
    this.fahrenheit = false,
    this.agendaDetails = true,
    this.hideAllDay = false,
    this.calendarMarks = const {},
    this.newsTitlesOnly = false,
    this.newsExclude = const [],
    this.newsPromote = const [],
    this.printCopies = 1,
    this.printShort = false,
    this.titleFont = 'style',
    this.bodyFont = 'style',
    this.textSize = 'normal',
    this.motto = '',
    this.earLeft = 'weather',
    this.earRight = 'number',
    this.logo = 'none',
    this.headlineOrder = const [],
    this.headlineToday = '',
    this.headlineTodayDate = '',
    this.quoteKind = 'quote',
    this.saints = true,
    this.zodiac = '',
    this.fuelRegion = '',
    this.gamesPerPaper = 1,
    this.solutionSudoku = true,
    this.solutionChess = true,
    this.solutionRiddle = true,
    this.nonogramSize = 'small',
  });

  final List<CustomFeed> customFeeds;

  /// The day's headline under the masthead.
  final bool headline;

  /// The picture under the headline: `sky` (the day's weather as dots), `commons`
  /// (Wikimedia Commons picture of the day), `painting` (public-domain painting), `none`.
  final String cover;

  /// Ruled lines of the handwritten notes block.
  final int noteLines;
  final bool wikiMostRead;
  final bool wikiNews;
  final bool wikiPicture;
  final bool airQuality;
  final bool moon;
  final List<Countdown> countdowns;
  final List<BinRule> bins;
  final String currencyBase;
  final List<String> currencies;

  /// Securities and indices followed in the Borsa block.
  final List<StockPick> stocks;

  /// Strikes of these regions and provinces are printed with the national ones;
  /// both empty = national only.
  final List<String> strikeRegions;
  final List<String> strikeProvinces;

  /// `newspaper`, `paper` (scientific article), `minimal`.
  final String receiptStyle;

  /// How the app looks: `system`, `light` or `dark` (the desk lamp).
  final String theme;

  /// Game of the edition: `sudoku`, `wordsearch`, `maze`, or `rotate` (one per day).
  final String game;

  /// `easy`, `medium`, `hard`.
  final String sudokuLevel;

  /// Crucipuzzle theme, or `random` for the day's.
  final String wordTheme;

  /// Crucipuzzle grid side.
  final int wordSize;

  /// Words hidden in the crucipuzzle.
  final int wordCount;

  /// How words run: `simple`, `forward` or `all`.
  final String wordDirections;

  /// `small`, `medium` or `large`.
  final String mazeSize;

  /// Chess problem: mate in 1 or 2.
  final int chessMate;

  /// Games that take turns when [game] is `rotate`.
  final List<String> rotation;

  /// `riddles`, `quiz` (Open Trivia DB, English) or `mixed`.
  final String riddleSource;

  /// Rules for the unread mail worth printing (see MailRules); any one keeps a message.
  final bool mailMarked;
  final bool mailFlagged;
  final bool mailHighPriority;
  final List<String> mailSenders;

  /// Whether subjects are printed, or only the senders (the paper stays on the desk).
  final bool mailSubjects;

  /// Weather: the day's wind and gusts.
  final bool weatherWind;

  /// Weather: the mean humidity.
  final bool weatherHumidity;

  /// Weather: the highest UV index and what it means.
  final bool weatherUv;

  /// Weather: the hours with likely rain.
  final bool weatherRain;

  /// Temperatures in °F and wind in mph.
  final bool fahrenheit;

  /// Agenda: where, and until when.
  final bool agendaDetails;

  /// Agenda: events of the whole day left out.
  final bool hideAllDay;

  /// Agenda: a mark before the events of a calendar, by calendar name (see CalendarMark).
  final Map<String, String> calendarMarks;

  /// News: titles only, without the lead.
  final bool newsTitlesOnly;

  /// News: stories mentioning any of these words are left out.
  final List<String> newsExclude;

  /// News: stories mentioning any of these words come first.
  final List<String> newsPromote;

  /// Copies of the paper printed at once.
  final int printCopies;

  /// The short paper: every block at its most compact, half the length.
  final bool printShort;

  /// Font of the titles: `style` (the template's), `serif`, `sans`, `condensed`, `display`.
  final String titleFont;

  /// Font of the text: `style`, `serif`, `sans`.
  final String bodyFont;

  /// Text size: `small`, `normal`, `large`, `larger`.
  final String textSize;

  /// A line under the masthead; empty for none.
  final String motto;

  /// Masthead ears: `weather`, `number`, `date`, `reader`, `sun` or `none`.
  final String earLeft;

  /// See [earLeft].
  final String earRight;

  /// A small ink logo by the masthead (a MastheadLogo name), or `none`.
  final String logo;

  /// Headline topics in the reader's order (see headlineTopics); empty for the app's.
  final List<String> headlineOrder;

  /// The reader's own headline, for the day in [headlineTodayDate] only.
  final String headlineToday;

  /// `yyyy-mm-dd` of [headlineToday].
  final String headlineTodayDate;

  /// The quote block prints the quote of the day (`quote`) or the English word of the day (`word`).
  final String quoteKind;

  /// The almanac prints the saints of the day (Italian papers).
  final bool saints;

  /// The reader's sign for the horoscope (`aries`…`pisces`), or empty for none.
  final String zodiac;

  /// Region for fuel prices; empty takes the strikes' region.
  final String fuelRegion;

  /// How many games the paper carries, taken in turn from the rotation.
  final int gamesPerPaper;

  /// Yesterday's sudoku solved, next to today's.
  final bool solutionSudoku;

  /// Yesterday's chess solution.
  final bool solutionChess;

  /// Yesterday's riddle answer.
  final bool solutionRiddle;

  /// `small` (10×10), `medium` (12×12) or `large` (15×15).
  final String nonogramSize;

  /// The region of the fuel prices: the one chosen, or the strikes' one.
  String get fuelArea => fuelRegion.isNotEmpty ? fuelRegion : (strikeRegions.firstOrNull ?? '');

  /// The reader's headline if it was written for [day], else null.
  String? headlineFor(DateTime day) {
    final iso = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return headlineTodayDate == iso && headlineToday.trim().isNotEmpty ? headlineToday.trim() : null;
  }

  /// The look of the paper: the chosen template with the reader's fonts and size.
  ReceiptTemplate get paperTemplate => Templates.byId(receiptStyle).withChoices(titleFont: titleFont, bodyFont: bodyFont, textScale: ReceiptTemplate.textScales[textSize] ?? 1);

  MailRules get mailRules => MailRules(marked: mailMarked, flagged: mailFlagged, highPriority: mailHighPriority, senders: mailSenders);

  ExtrasSettings copyWith({
    List<CustomFeed>? customFeeds,
    bool? headline,
    String? cover,
    int? noteLines,
    bool? wikiMostRead,
    bool? wikiNews,
    bool? wikiPicture,
    bool? airQuality,
    bool? moon,
    List<Countdown>? countdowns,
    List<BinRule>? bins,
    String? currencyBase,
    List<String>? currencies,
    List<StockPick>? stocks,
    List<String>? strikeRegions,
    List<String>? strikeProvinces,
    String? receiptStyle,
    String? theme,
    String? game,
    String? sudokuLevel,
    String? wordTheme,
    int? wordSize,
    int? wordCount,
    String? wordDirections,
    String? mazeSize,
    int? chessMate,
    List<String>? rotation,
    String? riddleSource,
    bool? mailMarked,
    bool? mailFlagged,
    bool? mailHighPriority,
    List<String>? mailSenders,
    bool? mailSubjects,
    bool? weatherWind,
    bool? weatherHumidity,
    bool? weatherUv,
    bool? weatherRain,
    bool? fahrenheit,
    bool? agendaDetails,
    bool? hideAllDay,
    Map<String, String>? calendarMarks,
    bool? newsTitlesOnly,
    List<String>? newsExclude,
    List<String>? newsPromote,
    int? printCopies,
    bool? printShort,
    String? titleFont,
    String? bodyFont,
    String? textSize,
    String? motto,
    String? earLeft,
    String? earRight,
    String? logo,
    List<String>? headlineOrder,
    String? headlineToday,
    String? headlineTodayDate,
    String? quoteKind,
    bool? saints,
    String? zodiac,
    String? fuelRegion,
    int? gamesPerPaper,
    bool? solutionSudoku,
    bool? solutionChess,
    bool? solutionRiddle,
    String? nonogramSize,
  }) =>
      ExtrasSettings(
        customFeeds: customFeeds ?? this.customFeeds,
        headline: headline ?? this.headline,
        cover: cover ?? this.cover,
        noteLines: noteLines ?? this.noteLines,
        wikiMostRead: wikiMostRead ?? this.wikiMostRead,
        wikiNews: wikiNews ?? this.wikiNews,
        wikiPicture: wikiPicture ?? this.wikiPicture,
        airQuality: airQuality ?? this.airQuality,
        moon: moon ?? this.moon,
        countdowns: countdowns ?? this.countdowns,
        bins: bins ?? this.bins,
        currencyBase: currencyBase ?? this.currencyBase,
        currencies: currencies ?? this.currencies,
        stocks: stocks ?? this.stocks,
        strikeRegions: strikeRegions ?? this.strikeRegions,
        strikeProvinces: strikeProvinces ?? this.strikeProvinces,
        receiptStyle: receiptStyle ?? this.receiptStyle,
        theme: theme ?? this.theme,
        game: game ?? this.game,
        sudokuLevel: sudokuLevel ?? this.sudokuLevel,
        wordTheme: wordTheme ?? this.wordTheme,
        wordSize: wordSize ?? this.wordSize,
        wordCount: wordCount ?? this.wordCount,
        wordDirections: wordDirections ?? this.wordDirections,
        mazeSize: mazeSize ?? this.mazeSize,
        chessMate: chessMate ?? this.chessMate,
        rotation: rotation ?? this.rotation,
        riddleSource: riddleSource ?? this.riddleSource,
        mailMarked: mailMarked ?? this.mailMarked,
        mailFlagged: mailFlagged ?? this.mailFlagged,
        mailHighPriority: mailHighPriority ?? this.mailHighPriority,
        mailSenders: mailSenders ?? this.mailSenders,
        mailSubjects: mailSubjects ?? this.mailSubjects,
        weatherWind: weatherWind ?? this.weatherWind,
        weatherHumidity: weatherHumidity ?? this.weatherHumidity,
        weatherUv: weatherUv ?? this.weatherUv,
        weatherRain: weatherRain ?? this.weatherRain,
        fahrenheit: fahrenheit ?? this.fahrenheit,
        agendaDetails: agendaDetails ?? this.agendaDetails,
        hideAllDay: hideAllDay ?? this.hideAllDay,
        calendarMarks: calendarMarks ?? this.calendarMarks,
        newsTitlesOnly: newsTitlesOnly ?? this.newsTitlesOnly,
        newsExclude: newsExclude ?? this.newsExclude,
        newsPromote: newsPromote ?? this.newsPromote,
        printCopies: printCopies ?? this.printCopies,
        printShort: printShort ?? this.printShort,
        titleFont: titleFont ?? this.titleFont,
        bodyFont: bodyFont ?? this.bodyFont,
        textSize: textSize ?? this.textSize,
        motto: motto ?? this.motto,
        earLeft: earLeft ?? this.earLeft,
        earRight: earRight ?? this.earRight,
        logo: logo ?? this.logo,
        headlineOrder: headlineOrder ?? this.headlineOrder,
        headlineToday: headlineToday ?? this.headlineToday,
        headlineTodayDate: headlineTodayDate ?? this.headlineTodayDate,
        quoteKind: quoteKind ?? this.quoteKind,
        saints: saints ?? this.saints,
        zodiac: zodiac ?? this.zodiac,
        fuelRegion: fuelRegion ?? this.fuelRegion,
        gamesPerPaper: gamesPerPaper ?? this.gamesPerPaper,
        solutionSudoku: solutionSudoku ?? this.solutionSudoku,
        solutionChess: solutionChess ?? this.solutionChess,
        solutionRiddle: solutionRiddle ?? this.solutionRiddle,
        nonogramSize: nonogramSize ?? this.nonogramSize,
      );

  Map<String, Object?> toJson() => {
        'customFeeds': [for (final f in customFeeds) f.toJson()],
        'headline': headline,
        'cover': cover,
        'noteLines': noteLines,
        'wikiMostRead': wikiMostRead,
        'wikiNews': wikiNews,
        'wikiPicture': wikiPicture,
        'airQuality': airQuality,
        'moon': moon,
        'countdowns': [for (final c in countdowns) c.toJson()],
        'bins': [for (final b in bins) b.toJson()],
        'currencyBase': currencyBase,
        'currencies': currencies,
        'stocks': [for (final s in stocks) s.toJson()],
        'strikeRegions': strikeRegions,
        'strikeProvinces': strikeProvinces,
        'receiptStyle': receiptStyle,
        'theme': theme,
        'game': game,
        'sudokuLevel': sudokuLevel,
        'wordTheme': wordTheme,
        'wordSize': wordSize,
        'wordCount': wordCount,
        'wordDirections': wordDirections,
        'mazeSize': mazeSize,
        'chessMate': chessMate,
        'rotation': rotation,
        'riddleSource': riddleSource,
        'mailMarked': mailMarked,
        'mailFlagged': mailFlagged,
        'mailHighPriority': mailHighPriority,
        'mailSenders': mailSenders,
        'mailSubjects': mailSubjects,
        'weatherWind': weatherWind,
        'weatherHumidity': weatherHumidity,
        'weatherUv': weatherUv,
        'weatherRain': weatherRain,
        'fahrenheit': fahrenheit,
        'agendaDetails': agendaDetails,
        'hideAllDay': hideAllDay,
        'calendarMarks': calendarMarks,
        'newsTitlesOnly': newsTitlesOnly,
        'newsExclude': newsExclude,
        'newsPromote': newsPromote,
        'printCopies': printCopies,
        'printShort': printShort,
        'titleFont': titleFont,
        'bodyFont': bodyFont,
        'textSize': textSize,
        'motto': motto,
        'earLeft': earLeft,
        'earRight': earRight,
        'logo': logo,
        'headlineOrder': headlineOrder,
        'headlineToday': headlineToday,
        'headlineTodayDate': headlineTodayDate,
        'quoteKind': quoteKind,
        'saints': saints,
        'zodiac': zodiac,
        'fuelRegion': fuelRegion,
        'gamesPerPaper': gamesPerPaper,
        'solutionSudoku': solutionSudoku,
        'solutionChess': solutionChess,
        'solutionRiddle': solutionRiddle,
        'nonogramSize': nonogramSize,
      };

  factory ExtrasSettings.fromJson(Map<String, Object?> j) {
    const d = ExtrasSettings();
    List<Map<String, Object?>> maps(String key) => [for (final x in (j[key] as List? ?? const [])) (x as Map).cast<String, Object?>()];
    return ExtrasSettings(
      customFeeds: [for (final m in maps('customFeeds')) CustomFeed.fromJson(m)],
      headline: j['headline'] as bool? ?? d.headline,
      cover: j['cover'] as String? ?? d.cover,
      noteLines: j['noteLines'] as int? ?? d.noteLines,
      wikiMostRead: j['wikiMostRead'] as bool? ?? d.wikiMostRead,
      wikiNews: j['wikiNews'] as bool? ?? d.wikiNews,
      wikiPicture: j['wikiPicture'] as bool? ?? d.wikiPicture,
      airQuality: j['airQuality'] as bool? ?? d.airQuality,
      moon: j['moon'] as bool? ?? d.moon,
      countdowns: [for (final m in maps('countdowns')) Countdown.fromJson(m)],
      bins: [for (final m in maps('bins')) BinRule.fromJson(m)],
      currencyBase: j['currencyBase'] as String? ?? d.currencyBase,
      currencies: (j['currencies'] as List?)?.cast<String>() ?? d.currencies,
      stocks: j['stocks'] == null ? d.stocks : [for (final m in maps('stocks')) StockPick.fromJson(m)],
      // Earlier versions saved one region and one province.
      strikeRegions: (j['strikeRegions'] as List?)?.cast<String>() ??
          (j['strikeProvince'] is String && (j['strikeProvince']! as String).isNotEmpty ? const [] : [if (j['strikeRegion'] case final String r when r.isNotEmpty) r]),
      strikeProvinces: (j['strikeProvinces'] as List?)?.cast<String>() ?? [if (j['strikeProvince'] case final String p when p.isNotEmpty) p],
      receiptStyle: j['receiptStyle'] as String? ?? d.receiptStyle,
      theme: j['theme'] as String? ?? d.theme,
      game: j['game'] as String? ?? d.game,
      sudokuLevel: j['sudokuLevel'] as String? ?? d.sudokuLevel,
      wordTheme: j['wordTheme'] as String? ?? d.wordTheme,
      wordSize: j['wordSize'] as int? ?? d.wordSize,
      wordCount: j['wordCount'] as int? ?? d.wordCount,
      wordDirections: j['wordDirections'] as String? ?? d.wordDirections,
      mazeSize: j['mazeSize'] as String? ?? d.mazeSize,
      chessMate: j['chessMate'] as int? ?? d.chessMate,
      rotation: (j['rotation'] as List?)?.cast<String>() ?? d.rotation,
      riddleSource: j['riddleSource'] as String? ?? d.riddleSource,
      mailMarked: j['mailMarked'] as bool? ?? d.mailMarked,
      mailFlagged: j['mailFlagged'] as bool? ?? d.mailFlagged,
      mailHighPriority: j['mailHighPriority'] as bool? ?? d.mailHighPriority,
      mailSenders: (j['mailSenders'] as List?)?.cast<String>() ?? d.mailSenders,
      mailSubjects: j['mailSubjects'] as bool? ?? d.mailSubjects,
      weatherWind: j['weatherWind'] as bool? ?? d.weatherWind,
      weatherHumidity: j['weatherHumidity'] as bool? ?? d.weatherHumidity,
      weatherUv: j['weatherUv'] as bool? ?? d.weatherUv,
      weatherRain: j['weatherRain'] as bool? ?? d.weatherRain,
      fahrenheit: j['fahrenheit'] as bool? ?? d.fahrenheit,
      agendaDetails: j['agendaDetails'] as bool? ?? d.agendaDetails,
      hideAllDay: j['hideAllDay'] as bool? ?? d.hideAllDay,
      calendarMarks: (j['calendarMarks'] as Map?)?.cast<String, String>() ?? d.calendarMarks,
      newsTitlesOnly: j['newsTitlesOnly'] as bool? ?? d.newsTitlesOnly,
      newsExclude: (j['newsExclude'] as List?)?.cast<String>() ?? d.newsExclude,
      newsPromote: (j['newsPromote'] as List?)?.cast<String>() ?? d.newsPromote,
      printCopies: (j['printCopies'] as int? ?? d.printCopies).clamp(1, 9),
      printShort: j['printShort'] as bool? ?? d.printShort,
      titleFont: j['titleFont'] as String? ?? d.titleFont,
      bodyFont: j['bodyFont'] as String? ?? d.bodyFont,
      textSize: j['textSize'] as String? ?? d.textSize,
      motto: j['motto'] as String? ?? d.motto,
      earLeft: j['earLeft'] as String? ?? d.earLeft,
      earRight: j['earRight'] as String? ?? d.earRight,
      logo: j['logo'] as String? ?? d.logo,
      headlineOrder: (j['headlineOrder'] as List?)?.cast<String>() ?? d.headlineOrder,
      headlineToday: j['headlineToday'] as String? ?? d.headlineToday,
      headlineTodayDate: j['headlineTodayDate'] as String? ?? d.headlineTodayDate,
      quoteKind: j['quoteKind'] as String? ?? d.quoteKind,
      saints: j['saints'] as bool? ?? d.saints,
      zodiac: j['zodiac'] as String? ?? d.zodiac,
      fuelRegion: j['fuelRegion'] as String? ?? d.fuelRegion,
      gamesPerPaper: (j['gamesPerPaper'] as int? ?? d.gamesPerPaper).clamp(1, 4),
      solutionSudoku: j['solutionSudoku'] as bool? ?? d.solutionSudoku,
      solutionChess: j['solutionChess'] as bool? ?? d.solutionChess,
      solutionRiddle: j['solutionRiddle'] as bool? ?? d.solutionRiddle,
      nonogramSize: const {'small', 'medium', 'large'}.contains(j['nonogramSize']) ? j['nonogramSize']! as String : d.nonogramSize,
    );
  }
}

final extrasProvider = NotifierProvider<ExtrasNotifier, ExtrasSettings>(ExtrasNotifier.new);

class ExtrasNotifier extends Notifier<ExtrasSettings> {
  @override
  ExtrasSettings build() {
    persist<ExtrasSettings>(ref, StoreKeys.extras, (s) => s.toJson(), listenSelf);
    return restore(ref, StoreKeys.extras, decode: ExtrasSettings.fromJson, fallback: () => const ExtrasSettings());
  }

  void update(ExtrasSettings Function(ExtrasSettings) change) => state = change(state);
}

/// Countdowns still ahead (or today), soonest first: (title, days left).
List<(String, int)> countdownsFor(List<Countdown> all, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final out = [
    for (final c in all)
      if (!DateTime(c.date.year, c.date.month, c.date.day).isBefore(day)) (c.title, DateTime(c.date.year, c.date.month, c.date.day).difference(day).inDays),
  ];
  return out..sort((a, b) => a.$2.compareTo(b.$2));
}

/// Bins to put out this evening: those collected tomorrow.
List<String> binsTonight(List<BinRule> rules, DateTime today) {
  final tomorrow = today.add(const Duration(days: 1)).weekday;
  return [for (final r in rules) if (r.weekday == tomorrow) r.label];
}

/// The game printed on [day]: the chosen one, or one per day in turn.
String gameFor(String choice, DateTime day, {List<String> rotation = const ['sudoku', 'wordsearch', 'maze', 'chess']}) {
  if (choice != 'rotate') return choice;
  final games = rotation.isEmpty ? const ['sudoku'] : rotation;
  return games[DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026)).inDays % games.length];
}

/// The games printed on [day]: the day's game first, then the next ones of the
/// rotation, [count] in all (as many as there are).
List<String> gamesFor(String choice, DateTime day, {List<String> rotation = const ['sudoku', 'wordsearch', 'maze', 'chess'], int count = 1}) {
  final first = gameFor(choice, day, rotation: rotation);
  final pool = rotation.isEmpty ? const ['sudoku'] : rotation;
  final start = pool.indexOf(first);
  final rest = start < 0 ? pool : [...pool.sublist(start + 1), ...pool.sublist(0, start)];
  return [first, for (final g in rest) if (g != first) g].take(count.clamp(1, 4)).toList();
}

/// One difficulty for every game: sudoku level, word search grid, maze size, chess.
ExtrasSettings withDifficulty(ExtrasSettings e, String level) => switch (level) {
      'easy' => e.copyWith(sudokuLevel: 'easy', wordSize: 10, wordCount: 6, wordDirections: 'simple', mazeSize: 'small', chessMate: 1, nonogramSize: 'small'),
      'hard' => e.copyWith(sudokuLevel: 'hard', wordSize: 14, wordCount: 12, wordDirections: 'all', mazeSize: 'large', chessMate: 2, nonogramSize: 'large'),
      _ => e.copyWith(sudokuLevel: 'medium', wordSize: 12, wordCount: 9, wordDirections: 'forward', mazeSize: 'medium', chessMate: 2, nonogramSize: 'medium'),
    };

/// The difficulty all games are at, or null when they differ.
String? sharedDifficulty(ExtrasSettings e) => const ['easy', 'medium', 'hard'].where((l) {
      final d = withDifficulty(e, l);
      return d.sudokuLevel == e.sudokuLevel && d.wordSize == e.wordSize && d.wordCount == e.wordCount && d.wordDirections == e.wordDirections && d.mazeSize == e.mazeSize && d.chessMate == e.chessMate && d.nonogramSize == e.nonogramSize;
    }).firstOrNull;
