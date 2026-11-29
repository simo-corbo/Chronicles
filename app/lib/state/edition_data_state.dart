import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../receipt/edition_data.dart';
import 'accounts_state.dart';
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
  final start = DateTime(day.year, day.month, day.day);

  Future<T> safe<T>(bool wanted, Future<T> Function() fetch, T empty) async {
    if (!wanted) return empty;
    try {
      return await fetch();
    } on Object {
      return empty;
    }
  }

  final weather = safe(
    enabled.contains(Blocks.weather.id),
    () async => [for (final p in settings.places) await ref.read(weatherSourceProvider).day(p, start)],
    <DayWeather>[],
  );
  final news = safe(
    enabled.contains(Blocks.news.id),
    () => ref.read(newsSourceProvider).sections([
      for (final (title, ids) in settings.newsSections)
        SectionRequest(title, [for (final id in ids) ?Outlets.byId(id)], count: settings.newsPerSection),
    ]),
    <NewsSection>[],
  );
  final wiki = ref.read(wikipediaSourceProvider);
  final wantWiki = enabled.contains(Blocks.wikipedia.id);
  final featured = safe(wantWiki, () => wiki.featured(settings.featuredLanguage, start), null);
  final onThisDay = safe(wantWiki, () => wiki.onThisDay(settings.onThisDayLanguage, start), <HistoricalEvent>[]);
  final events = safe(
    enabled.contains(Blocks.agenda.id),
    () async => MergedAgenda(await ref.read(agendaSourcesProvider.future)).events(start, start.add(const Duration(days: 1))),
    <CalendarEvent>[],
  );
  final reminders = safe(
    enabled.contains(Blocks.reminders.id),
    () async => [for (final (source, list) in await ref.read(reminderSourcesProvider.future)) ...await source.open(list)],
    <Reminder>[],
  );

  final mail = safe(
    enabled.contains(Blocks.mail.id),
    () async => [
      for (final source in ref.read(mailSourcesProvider))
        // One inbox failing (expired grant, offline) leaves the others.
        ?await source.unread().then<MailSummary?>((m) => m, onError: (Object _) => null),
    ],
    <MailSummary>[],
  );

  final w = await weather, n = await news, f = await featured, o = await onThisDay;
  return EditionData(
    date: day,
    updatedAt: DateTime.now(),
    title: settings.title,
    weather: w,
    news: n,
    featured: f,
    onThisDay: o,
    events: await events,
    reminders: await reminders,
    sudoku: enabled.contains(Blocks.game.id) ? ref.watch(dailySudokuProvider) : null,
    previousSudoku: enabled.contains(Blocks.game.id) ? ref.watch(previousSudokuProvider) : null,
    mail: await mail,
    sources: [
      if (w.isNotEmpty) 'Open-Meteo',
      ...{for (final s in n) for (final i in s.items) i.source},
      if (f != null || o.isNotEmpty) 'Wikipedia',
    ],
  );
});
