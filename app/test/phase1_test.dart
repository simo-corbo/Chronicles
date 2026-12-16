import 'dart:typed_data';

import 'package:chronicles/app.dart';
import 'package:chronicles/features/edition/edition_view.dart';
import 'package:chronicles/printing/address.dart';
import 'package:chronicles/receipt/blocks.dart' show weatherDetailLines;
import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/paper_patterns.dart';
import 'package:chronicles/receipt/quick_prints.dart';
import 'package:chronicles/state/edition_data_state.dart';
import 'package:chronicles/state/extras_state.dart';
import 'package:chronicles/state/print_state.dart';
import 'package:chronicles/state/printer_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:chronicles/write/draft.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show offline, phone, setUpStore;

NewsItem story(String title, [String lead = '']) => NewsItem(title: title, lead: lead, source: 'x');

class CountingTransport implements PrinterTransport {
  var opened = 0;
  @override
  int get maxWriteLength => 512;
  @override
  Future<void> open() async => opened++;
  @override
  Future<void> write(Uint8List bytes) async {}
  @override
  Future<void> close() async {}
}

void main() {
  final day = DateTime(2026, 12, 16);
  const milano = Place('Milano', 45.46, 9.19);
  DayWeather weather({bool f = false}) => DayWeather(
        place: milano,
        code: 61,
        minTemperature: 5,
        maxTemperature: 11,
        rainProbability: 80,
        sunrise: '07:50',
        sunset: '16:40',
        parts: const [],
        rainWindows: const [(14, 17), (20, 22)],
        uvMax: 6.4,
        gustsMax: 38,
        windMax: 15,
        humidity: 72,
        fahrenheit: f,
      );

  group('news', () {
    test('words to avoid leave stories out, words to feature bring them first', () {
      final sections = [
        NewsSection('Italia', [story('Il derby di calcio'), story('Treni regionali'), story('Milano, nuove piste ciclabili')]),
        NewsSection('Mondo', [story('Gossip reale', 'Un matrimonio'), story('Accordo sul clima')]),
      ];
      final curated = curateNews(sections, exclude: [' Calcio ', 'gossip'], promote: ['milano']);
      expect(curated[0].items.map((i) => i.title), ['Milano, nuove piste ciclabili', 'Treni regionali']);
      expect(curated[1].items.map((i) => i.title), ['Accordo sul clima']);
      expect(curateNews(sections).expand((s) => s.items), hasLength(5), reason: 'no words, nothing changes');
    });
  });

  group('weather', () {
    test('details read as a forecast; only those asked for', () {
      final all = EditionData(date: day, title: 'T', weather: [weather()], weatherWind: true, weatherHumidity: true, weatherUv: true, weatherRain: true);
      expect(weatherDetailLines(all, ReceiptStrings.it), ['Vento 15 km/h (raffiche 38) · Umidità 72%', 'UV 6, alto · Pioggia 14–17, 20–22']);
      final f = EditionData(date: day, title: 'T', weather: [weather(f: true)], weatherWind: true);
      expect(weatherDetailLines(f, ReceiptStrings.en), ['Wind 15 mph (gusts 38)']);
      expect(weatherDetailLines(EditionData(date: day, title: 'T', weather: [weather()]), ReceiptStrings.it), isEmpty);
    });
  });

  group('agenda', () {
    testWidgets('the page shows place and end time when asked, and the calendar mark', (tester) async {
      final event = CalendarEvent(title: 'Riunione', start: DateTime(2026, 12, 16, 9, 30), end: DateTime(2026, 12, 16, 10, 30), location: 'Aula 2', calendar: 'Lavoro');
      Future<void> show(EditionData data) => tester.pumpWidget(MaterialApp(home: Scaffold(body: EditionPage(data: data, strings: ReceiptStrings.it, blocks: const ['agenda']))));

      await show(EditionData(date: day, title: 'T', events: [event], calendarMarks: const {'Lavoro': 'star'}));
      expect(find.textContaining('fino 10:30', findRichText: true), findsOneWidget);
      expect(find.textContaining('Aula 2', findRichText: true), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is MarkPainter), findsOneWidget);

      await show(EditionData(date: day, title: 'T', events: [event], agendaDetails: false));
      expect(find.textContaining('Aula 2', findRichText: true), findsNothing);
      expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is MarkPainter), findsNothing);
    });
  });

  group('printing', () {
    test('the short paper is half as long, never under 12 cm', () {
      expect(shortLengthMm(350), 175);
      expect(shortLengthMm(200), 120);
      expect(shortLengthMm(100), 100);
    });

    test('copies print the paper that many times', () async {
      final transport = CountingTransport();
      final c = ProviderContainer(overrides: [transportFactoryProvider.overrideWithValue((_) => transport)]);
      addTearDown(c.dispose);
      c.read(printersProvider.notifier).add(PrinterSetup(name: 'Test', profile: Profiles.generic58, address: const TcpAddress('test')));
      await c.read(printControllerProvider.notifier).print(MonoBitmap(384, 8), copies: 3);
      expect(transport.opened, 3);
      expect(c.read(printControllerProvider), isA<PrintDone>());
    });

    testWidgets('the home sets full or short and the copies, kept for next time', (tester) async {
      phone(tester);
      final store = setUpStore();
      final c = ProviderContainer(overrides: [offline, storeProvider.overrideWithValue(store)]);
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const ChroniclesApp(locale: Locale('it'))));
      await tester.pumpAndSettle();
      expect(find.text('1 copia'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('copies-more')));
      await tester.tap(find.text('Corto'));
      await tester.pumpAndSettle();
      expect(find.text('2 copie'), findsOneWidget);
      expect(c.read(extrasProvider).printShort, isTrue);
      expect(store.read(StoreKeys.extras)?['printCopies'], 2);
    });
  });

  group('blank paper', () {
    int ink(MonoBitmap b) => b.data.fold(0, (n, byte) => n + byte.toRadixString(2).replaceAll('0', '').length);
    Future<MonoBitmap> ruled(WriteDraft d) async => (await renderQuickPrint(draft: d, title: 'T', profile: Profiles.pm290c, strings: ReceiptStrings.it, now: day)).bitmap;

    test('a wider spacing draws fewer lines; the margin adds its line', () async {
      const base = WriteDraft(kind: DraftKind.blank, blankMm: 80, blankPattern: 'squares');
      final dense = await ruled(base.copyWith(blankStep: () => 4));
      final wide = await ruled(base.copyWith(blankStep: () => 10));
      expect(ink(wide), lessThan(ink(dense)));
      final plain = await ruled(base.copyWith(blankPattern: 'plain'));
      final margin = await ruled(base.copyWith(blankPattern: 'plain', blankMargin: true));
      expect(ink(plain), 0);
      expect(ink(margin), greaterThan(0));
    });

    test('only rulings with a spacing take one; a new ruling starts at its own', () {
      expect(PaperPattern.lines.adjustable, isTrue);
      expect(PaperPattern.millimetre.adjustable, isFalse);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(writeDraftProvider.notifier)
        ..setBlankPattern('lines')
        ..setBlankStep(9);
      expect(c.read(writeDraftProvider).blankStep, 9);
      n.setBlankPattern('dots');
      expect(c.read(writeDraftProvider).blankStep, isNull);
    });
  });

  test('the new settings are saved and read back; older ones get the defaults', () {
    const e = ExtrasSettings(
      weatherWind: false,
      fahrenheit: true,
      hideAllDay: true,
      calendarMarks: {'Lavoro': 'star'},
      newsTitlesOnly: true,
      newsExclude: ['calcio'],
      newsPromote: ['Milano'],
      printCopies: 3,
      printShort: true,
    );
    final back = ExtrasSettings.fromJson(e.toJson());
    expect(back.weatherWind, isFalse);
    expect(back.fahrenheit, isTrue);
    expect(back.hideAllDay, isTrue);
    expect(back.calendarMarks, {'Lavoro': 'star'});
    expect(back.newsTitlesOnly, isTrue);
    expect(back.newsExclude, ['calcio']);
    expect(back.newsPromote, ['Milano']);
    expect(back.printCopies, 3);
    expect(back.printShort, isTrue);
    final old = ExtrasSettings.fromJson(const {});
    expect([old.weatherWind, old.weatherHumidity, old.weatherUv, old.weatherRain, old.agendaDetails], everyElement(isTrue));
    expect([old.fahrenheit, old.hideAllDay, old.newsTitlesOnly, old.printShort], everyElement(isFalse));
    expect(old.printCopies, 1);
  });
}
