// Development tool, not a check: renders a full sample edition with the real fonts and
// writes it as PNG. Runs only when CHRONICLES_PREVIEW_OUT is set:
//   CHRONICLES_PREVIEW_OUT=/tmp/receipt.png flutter test test/receipt_preview_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/edition_renderer.dart';
import 'package:chronicles/receipt/picture.dart';
import 'package:chronicles/receipt/template.dart';
import 'package:chronicles/receipt/raster.dart';
import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadFont(String family, String asset) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(asset));
  await loader.load();
}

void main() {
  final out = Platform.environment['CHRONICLES_PREVIEW_OUT'];

  testWidgets('write a sample receipt preview', (tester) async {
    await tester.runAsync(() async {
      await loadFont('Playfair', 'assets/fonts/PlayfairDisplay.ttf');
      await loadFont('Oswald', 'assets/fonts/Oswald.ttf');
      await loadFont('Inter', 'assets/fonts/Inter.ttf');
      await loadFont('Fraktur', 'assets/fonts/UnifrakturMaguntia.ttf');
      await loadFont('SourceSerif', 'assets/fonts/SourceSerif4.ttf');

      final day = DateTime(2026, 11, 30, 8);
      final data = EditionData(
        date: day,
        title: "Simone's Chronicles",
        weather: const [
          DayWeather(
            place: Place('Milano', 45.46, 9.19),
            code: 61,
            minTemperature: 3,
            maxTemperature: 9,
            rainProbability: 70,
            sunrise: '07:42',
            sunset: '16:41',
            parts: [
              PartWeather(part: DayPart('Mattina', 'MAT', 7, 12), temperature: 5, rainProbability: 20, code: 3, isDay: true),
              PartWeather(part: DayPart('Pomeriggio', 'POM', 12, 18), temperature: 9, rainProbability: 70, code: 61, isDay: true),
              PartWeather(part: DayPart('Sera', 'SERA', 18, 23), temperature: 6, rainProbability: 10, code: 2, isDay: false),
            ],
            rainWindows: [(13, 17)],
          ),
        ],
        events: [
          CalendarEvent(title: 'Riunione di progetto', start: day.add(const Duration(hours: 2)), end: day.add(const Duration(hours: 3)), location: 'Sala grande'),
          CalendarEvent(title: 'Dentista', start: day.add(const Duration(hours: 9)), end: day.add(const Duration(hours: 10))),
        ],
        reminders: const [Reminder(title: 'Ritirare il pacco'), Reminder(title: 'Comprare il pane')],
        news: [
          NewsSection('Italia', [
            NewsItem(title: 'Titolo di esempio della prima notizia', lead: 'Una frase di attacco, come pubblicata.', source: 'ANSA', published: day),
            NewsItem(title: 'Seconda notizia con un titolo più lungo del previsto', lead: '', source: 'Il Post', published: day),
          ]),
          NewsSection('Tecnologia', [NewsItem(title: 'Notizia di tecnologia', lead: 'Prima frase.', source: 'Ars Technica', published: day)]),
        ],
        featured: const FeaturedArticle(title: 'Voce di esempio', description: 'Descrizione breve', extract: 'Un estratto di qualche riga dalla voce del giorno, così come pubblicato da Wikipedia.'),
        onThisDay: const [HistoricalEvent(1917, 'Un evento storico di esempio.'), HistoricalEvent(1969, 'Un secondo evento.')],
        sudoku: Platform.environment['CHRONICLES_PREVIEW_GAME'] == null ? Sudoku.forDay(day) : null,
        wordSearch: Platform.environment['CHRONICLES_PREVIEW_GAME'] == 'wordsearch' ? WordSearch.forDay(day) : null,
        maze: Platform.environment['CHRONICLES_PREVIEW_GAME'] == 'maze' ? Maze.forDay(day) : null,
        previousSudoku: Sudoku.forDay(day.subtract(const Duration(days: 3))),
        birthdays: const ['Anna Bianchi', 'Luca'],
        air: const AirQuality(europeanAqi: 32, pollen: {'grass': 60}),
        moon: true,
        mostRead: const ['Coppa Davis', 'Marc Márquez', 'Gianni De Gennaro'],
        picture: Platform.environment['CHRONICLES_PREVIEW_PHOTO'] == null ? null : await decodePicture(File(Platform.environment['CHRONICLES_PREVIEW_PHOTO']!).readAsBytesSync(), caption: 'Foto del giorno', credit: 'Wikimedia Commons'),
        countdowns: const [('Vacanze di Natale', 20), ('Compleanno di Marta', 1)],
        headline: true,
        riddle: Riddles.forDay(day, source: RiddleSource.quiz),
        previousRiddle: Riddles.forDay(day.subtract(const Duration(days: 1))),
        didYouKnow: const ['…that the gravesite of dance caller Dudley Laufman was marked by a bouquet of timothy grass?', '…that the oldest known recipe for beer is a 3,900-year-old poem?'],
        skyPicture: true,
        noteLines: 5,
        bins: const ['plastica', 'carta'],
        rates: Rates(base: 'EUR', date: DateTime(2026, 11, 27), rates: const [Rate('USD', 1.0957, 1.0931), Rate('GBP', 0.83504, 0.8361), Rate('CHF', 0.9157, 0.9157)]),
        strikes: [Strike(start: DateTime(2026, 12, 4), end: DateTime(2026, 12, 4), sector: 'Generale', relevance: 'Nazionale', region: 'Italia', mode: 'INTERA GIORNATA', category: '')],
        tomorrowWeather: const DayWeather(
          place: Place('Milano', 45.46, 9.19),
          code: 3,
          minTemperature: 2,
          maxTemperature: 8,
          rainProbability: 40,
          sunrise: '07:42',
          sunset: '16:41',
          parts: [],
          rainWindows: [],
        ),
        tomorrowEvents: [
          CalendarEvent(title: 'Dentista', start: DateTime(2026, 12, 1, 9), end: DateTime(2026, 12, 1, 10)),
          CalendarEvent(title: 'Pranzo con Marta', start: DateTime(2026, 12, 1, 13), end: DateTime(2026, 12, 1, 14)),
        ],
        sources: const ['Open-Meteo', 'ANSA', 'Il Post', 'Wikipedia'],
      );
      final edition = await renderEdition(
        data: data,
        layout: EditionLayout(slots: [for (final x in EditionLayout.defaults(Blocks.catalogue).slots) x.copyWith(enabled: true)], maxLengthMm: 2000),
        template: Templates.byId(Platform.environment['CHRONICLES_PREVIEW_STYLE'] ?? 'newspaper'),
        catalogue: Blocks.catalogue,
        profile: Profiles.generic58,
        strings: ReceiptStrings.it,
        now: day.add(const Duration(minutes: 30)),
      );
      final image = await monoToImage(edition.bitmap);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(out!).writeAsBytes(png!.buffer.asUint8List());
    });
  }, skip: out == null);
}
