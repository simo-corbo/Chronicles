import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dev/sample_edition.dart';
import '../receipt/edition_data.dart';
import '../receipt/picture.dart';
import 'accounts_state.dart';
import 'extras_state.dart';
import 'edition_state.dart';
import 'games_state.dart';
import 'settings_state.dart';
import 'sources_state.dart';

/// Fetches today's data for the blocks that are on. Each source is independent: one
/// that fails leaves its block empty and the edition still prints.
final editionDataProvider = FutureProvider<EditionData>((ref) async {
  final settings = ref.watch(editionSettingsProvider);
  final enabled = {for (final s in ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider))) s.blockId};
  final day = ref.watch(todayProvider);
  final extras = ref.watch(extrasProvider);
  Outlet? outlet(String id) =>
      Outlets.byId(id) ??
      [for (final f in extras.customFeeds) if (f.id == id) Outlet(id: f.id, name: f.name, feed: Uri.parse(f.url), language: '', section: '')].firstOrNull;
  // Watched, not read: granting calendar access (or linking an account) reloads the edition.
  final agendaSources = ref.watch(agendaSourcesProvider.future);
  final reminderSources = ref.watch(reminderSourcesProvider.future);
  final birthdaySources = ref.watch(birthdaySourcesProvider.future);
  final start = DateTime(day.year, day.month, day.day);

  Future<T> safe<T>(bool wanted, Future<T> Function() fetch, T empty) async {
    // Sample mode (debug screenshots) fetches nothing: see withSample below.
    if (!wanted || sampleMode) return empty;
    try {
      return await fetch();
    } on Object {
      return empty;
    }
  }

  final weather = safe(
    enabled.contains(Blocks.weather.id),
    () async => [for (final p in settings.places) await ref.read(weatherSourceProvider).day(p, start, fahrenheit: extras.fahrenheit)],
    <DayWeather>[],
  );
  final news = safe(
    enabled.contains(Blocks.news.id),
    () => ref.read(newsSourceProvider).sections([
      for (final (title, ids) in settings.newsSections)
        // More than needed: some may be left out by the words to avoid.
        SectionRequest(title, [for (final id in ids) ?outlet(id)], count: settings.newsCount + 10),
    ]).then((sections) => shareNews(curateNews(sections, exclude: extras.newsExclude, promote: extras.newsPromote), settings.newsCount)),
    <NewsSection>[],
  );
  final wiki = ref.read(wikipediaSourceProvider);
  final wantWiki = enabled.contains(Blocks.wikipedia.id);
  final featured = safe(wantWiki, () => wiki.featured(settings.featuredLanguage, start), null);
  final onThisDay = safe(wantWiki, () => wiki.onThisDay(settings.onThisDayLanguage, start), <HistoricalEvent>[]);
  final events = safe(
    enabled.contains(Blocks.agenda.id),
    () async => [for (final e in await MergedAgenda(await agendaSources).events(start, start.add(const Duration(days: 1)))) if (!(extras.hideAllDay && e.allDay)) e],
    <CalendarEvent>[],
  );
  final reminders = safe(
    enabled.contains(Blocks.reminders.id),
    () async => [for (final (source, list) in await reminderSources) ...await source.open(list)],
    <Reminder>[],
  );

  final next = start.add(const Duration(days: 1));
  final wantTomorrow = enabled.contains(Blocks.tomorrow.id);
  final tomorrowEvents = safe(
    wantTomorrow,
    () async => [for (final e in await MergedAgenda(await agendaSources).events(next, next.add(const Duration(days: 1)))) if (!(extras.hideAllDay && e.allDay)) e],
    <CalendarEvent>[],
  );
  final tomorrowWeather = safe<DayWeather?>(
    wantTomorrow && settings.places.isNotEmpty,
    () => ref.read(weatherSourceProvider).day(settings.places.first, next, fahrenheit: extras.fahrenheit),
    null,
  );
  final birthdays = safe(
    enabled.contains(Blocks.birthdays.id),
    () async {
      final events = await MergedAgenda(await birthdaySources).events(start, next);
      return [
        for (final name in {for (final e in events) birthdayName(e.title)})
          if (name.isNotEmpty) name,
      ];
    },
    <String>[],
  );

  final firstPlace = settings.places.firstOrNull;
  final wikiExtras = safe(
    (wantWiki && (extras.wikiMostRead || extras.wikiNews || extras.wikiPicture)) || extras.cover == 'commons',
    () => wiki.extras(settings.onThisDayLanguage, start),
    const WikipediaExtras(),
  );
  final air = safe<AirQuality?>(
    enabled.contains(Blocks.weather.id) && extras.airQuality && firstPlace != null,
    () => ref.read(airSourceProvider).day(firstPlace!, start),
    null,
  );
  final rates = safe<Rates?>(
    enabled.contains(Blocks.rates.id) && extras.currencies.isNotEmpty,
    () => ref.read(ratesSourceProvider).latest(extras.currencyBase, extras.currencies),
    null,
  );
  final quotes = safe<List<Quote>>(
    enabled.contains(Blocks.stocks.id) && extras.stocks.isNotEmpty,
    () => ref.read(quotesSourceProvider).quotes(extras.stocks),
    const [],
  );
  final strikes = safe(
    enabled.contains(Blocks.strikes.id),
    () => ref.read(strikesSourceProvider).between(start, start.add(const Duration(days: 2)), regions: extras.strikeRegions, provinces: extras.strikeProvinces),
    <Strike>[],
  );

  final almanac = ref.read(almanacSourceProvider);
  final wantQuote = enabled.contains(Blocks.quote.id), wantAlmanac = enabled.contains(Blocks.almanac.id);
  final quote = safe(wantQuote && extras.quoteKind != 'word', () => almanac.quote(start, settings.receiptLanguage), null);
  final word = safe(wantQuote && extras.quoteKind == 'word', () => almanac.word(start), null);
  final saints = safe(wantAlmanac && extras.saints && settings.receiptLanguage == 'it', () => almanac.saints(start), <String>[]);
  final horoscope = safe(wantAlmanac && extras.zodiac.isNotEmpty, () => almanac.horoscope(extras.zodiac), null);
  final fuel = safe(
    enabled.contains(Blocks.fuel.id) && extras.fuelArea.isNotEmpty,
    () => ref.read(fuelSourceProvider).region(extras.fuelArea, province: extras.strikeProvinces.firstOrNull ?? ''),
    null,
  );
  final didYouKnow = safe(enabled.contains(Blocks.curiosities.id), () => wiki.didYouKnow(start), <String>[]);
  final riddleSource = RiddleSource.values.byName(const {'riddles', 'quiz', 'mixed'}.contains(extras.riddleSource) ? extras.riddleSource : 'mixed');
  final riddle = enabled.contains(Blocks.riddle.id) ? Riddles.forDay(day, language: settings.receiptLanguage, source: riddleSource) : null;

  final mail = safe(
    enabled.contains(Blocks.mail.id),
    () async => [
      for (final source in ref.watch(mailSourcesProvider))
        // One inbox failing (expired grant, offline) leaves the others.
        ?await source.unread().then<MailSummary?>((m) => extras.mailRules.apply(m), onError: (Object _) => null),
    ],
    <MailSummary>[],
  );

  final tw = await tomorrowWeather;
  final we = await wikiExtras;
  final pic = we.picture;
  Future<PrintPicture?> download(Uri url, String caption, String credit) => safe<PrintPicture?>(true, () async {
        final res = await ref.read(httpClientProvider).get(url, headers: {'User-Agent': 'Chronicles/1.0 (personal thermal printout)'});
        if (res.statusCode != 200) return null;
        return decodePicture(res.bodyBytes, caption: caption, credit: credit);
      }, null);
  String commonsCredit(PictureOfTheDay p) => [if (p.artist.isNotEmpty) p.artist, if (p.license.isNotEmpty) p.license, 'Wikimedia Commons'].join(' · ');
  // The picture of the day goes either on the cover or in the Wikipedia block, not both.
  final picture = !extras.wikiPicture || extras.cover == 'commons' || pic == null ? null : await download(pic.image, pic.description, commonsCredit(pic));
  final coverPicture = switch (extras.cover) {
    'commons' when pic != null => await download(pic.image, pic.description, commonsCredit(pic)),
    'painting' => await safe(true, () async {
        final art = await ref.read(paintingsSourceProvider).forDay(start);
        return art == null ? null : await download(art.image, [art.title, art.artist, art.date].where((x) => x.isNotEmpty).join(' · '), 'Art Institute of Chicago · CC0');
      }, null),
    _ => null,
  };
  // Today's games: the day's one and, if asked, the next ones of the rotation.
  final todays = gamesFor(extras.game, day, rotation: extras.rotation, count: extras.gamesPerPaper);
  final w = await weather, n = await news, f = await featured, o = await onThisDay;
  final data = EditionData(
    date: day,
    updatedAt: DateTime.now(),
    title: settings.title,
    weather: w,
    news: n,
    featured: f,
    onThisDay: o,
    events: await events,
    reminders: await reminders,
    sudoku: enabled.contains(Blocks.game.id) && todays.contains('sudoku') ? ref.watch(dailySudokuProvider) : null,
    previousSudoku: enabled.contains(Blocks.game.id) && todays.contains('sudoku') && extras.solutionSudoku ? ref.watch(previousSudokuProvider) : null,
    wordSearch: enabled.contains(Blocks.game.id) && todays.contains('wordsearch') ? ref.watch(dailyWordSearchProvider) : null,
    maze: enabled.contains(Blocks.game.id) && todays.contains('maze') ? ref.watch(dailyMazeProvider) : null,
    nonogram: enabled.contains(Blocks.game.id) && todays.contains('nonogram') ? ref.watch(dailyNonogramProvider) : null,
    chess: enabled.contains(Blocks.game.id) && todays.contains('chess') ? ref.watch(dailyChessProvider) : null,
    previousChess: enabled.contains(Blocks.game.id) && todays.contains('chess') && extras.solutionChess ? ref.watch(previousChessProvider) : null,
    mail: await mail,
    mailSubjects: extras.mailSubjects,
    tomorrowEvents: await tomorrowEvents,
    tomorrowWeather: tw,
    birthdays: await birthdays,
    mostRead: extras.wikiMostRead ? we.mostRead : const [],
    inTheNews: extras.wikiNews ? we.inTheNews : const [],
    picture: picture,
    air: await air,
    moon: enabled.contains(Blocks.weather.id) && extras.moon,
    countdowns: enabled.contains(Blocks.countdowns.id) ? countdownsFor(extras.countdowns, day) : const [],
    bins: enabled.contains(Blocks.bins.id) ? binsTonight(extras.bins, day) : const [],
    rates: await rates,
    quotes: await quotes,
    strikes: await strikes,
    headline: extras.headline,
    skyPicture: extras.cover == 'sky',
    coverPicture: coverPicture,
    noteLines: enabled.contains(Blocks.notes.id) ? extras.noteLines : 0,
    riddle: riddle,
    previousRiddle: enabled.contains(Blocks.riddle.id) && extras.solutionRiddle ? Riddles.forDay(day.subtract(Duration(days: day.weekday == DateTime.monday ? 3 : 1)), language: settings.receiptLanguage, source: riddleSource) : null,
    didYouKnow: await didYouKnow,
    weatherWind: extras.weatherWind,
    weatherHumidity: extras.weatherHumidity,
    weatherUv: extras.weatherUv,
    weatherRain: extras.weatherRain,
    agendaDetails: extras.agendaDetails,
    calendarMarks: extras.calendarMarks,
    newsTitlesOnly: extras.newsTitlesOnly,
    reader: settings.reader,
    motto: extras.motto,
    earLeft: extras.earLeft,
    earRight: extras.earRight,
    logo: extras.logo == 'none' ? null : extras.logo,
    headlineOrder: extras.headlineOrder,
    customHeadline: extras.headlineFor(day),
    quote: await quote,
    word: await word,
    saints: await saints,
    horoscope: await horoscope,
    fuel: await fuel,
    sources: [
      if (w.isNotEmpty || tw != null) 'Open-Meteo',
      if (coverPicture != null && extras.cover == 'painting') 'Art Institute of Chicago',
      ?riddle?.source,
      ...{for (final s in n) for (final i in s.items) i.source},
      if (f != null || o.isNotEmpty || we.mostRead.isNotEmpty || (await didYouKnow).isNotEmpty || (await saints).isNotEmpty) 'Wikipedia',
      if (await air != null) 'CAMS',
      if (await rates != null) 'BCE',
      if ((await quotes).isNotEmpty) 'Yahoo Finance',
      if ((await strikes).isNotEmpty) 'MIT',
      if (await quote != null) 'Wikiquote',
      if (await word != null) 'Wiktionary',
      if (await horoscope != null) 'freehoroscopeapi.com',
      if (await fuel != null) 'MIMIT',
    ],
  );
  return sampleMode ? withSample(data) : data;
});

/// At most [total] stories in all, taken from the sections in turns (the first of
/// each, then the second of each...), so every section gets its share and one with
/// few stories leaves room to the others. Sections left empty are dropped.
List<NewsSection> shareNews(List<NewsSection> sections, int total) {
  final taken = [for (final _ in sections) 0];
  var left = total;
  for (var round = 0; left > 0; round++) {
    var any = false;
    for (var i = 0; i < sections.length && left > 0; i++) {
      if (round < sections[i].items.length) {
        taken[i]++;
        left--;
        any = true;
      }
    }
    if (!any) break;
  }
  return [
    for (final (i, s) in sections.indexed)
      if (taken[i] > 0) NewsSection(s.title, s.items.take(taken[i]).toList()),
  ];
}

/// Stories mentioning any word of [exclude] (in the title or the lead, any case) are
/// left out; those mentioning a word of [promote] move to the top of their section.
List<NewsSection> curateNews(List<NewsSection> sections, {List<String> exclude = const [], List<String> promote = const []}) {
  final out = [for (final w in exclude) if (w.trim().isNotEmpty) w.trim().toLowerCase()];
  final up = [for (final w in promote) if (w.trim().isNotEmpty) w.trim().toLowerCase()];
  bool mentions(NewsItem i, List<String> words) {
    final text = '${i.title} ${i.lead}'.toLowerCase();
    return words.any(text.contains);
  }

  return [
    for (final s in sections)
      NewsSection(s.title, [
        for (final i in s.items) if (!mentions(i, out) && mentions(i, up)) i,
        for (final i in s.items) if (!mentions(i, out) && !mentions(i, up)) i,
      ]),
  ];
}
