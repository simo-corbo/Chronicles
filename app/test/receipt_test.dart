import 'dart:typed_data';

import 'package:chronicles/printing/address.dart';
import 'package:chronicles/receipt/blocks.dart' show quoteChange, quotePrice;
import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/edition_renderer.dart';
import 'package:chronicles/state/print_state.dart';
import 'package:chronicles/state/printer_state.dart';
import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingTransport implements PrinterTransport {
  final bytes = BytesBuilder();
  @override
  int get maxWriteLength => 256;
  @override
  Future<void> open() async {}
  @override
  Future<void> write(Uint8List data) async => bytes.add(data);
  @override
  Future<void> close() async {}
}

EditionData sample(DateTime day) => EditionData(
      date: day,
      title: "Simone's Chronicles",
      weather: [
        const DayWeather(
          place: Place('Milano', 45.46, 9.19),
          code: 3,
          minTemperature: 3,
          maxTemperature: 9,
          rainProbability: 10,
          sunrise: '07:41',
          sunset: '16:41',
          parts: [PartWeather(part: DayPart('Mattina', 'MAT', 7, 12), temperature: 6, rainProbability: 10, code: 3, isDay: true)],
          rainWindows: [],
        ),
      ],
      news: [
        NewsSection('Italia', [for (var i = 0; i < 4; i++) NewsItem(title: 'Titolo $i', lead: 'Prima frase.', source: 'ANSA')]),
      ],
      onThisDay: const [HistoricalEvent(1917, 'Evento storico.')],
      sudoku: Sudoku.forDay(day),
      sources: const ['Open-Meteo', 'ANSA'],
    );

Future<RenderedEdition> render(EditionData data, {int maxMm = 350}) => renderEdition(
      data: data,
      layout: EditionLayout(slots: EditionLayout.defaults(Blocks.catalogue).slots, maxLengthMm: maxMm),
      catalogue: Blocks.catalogue,
      profile: Profiles.generic58,
      strings: ReceiptStrings.it,
      now: DateTime(2026, 11, 29, 8, 30),
    );

void main() {
  final day = DateTime(2026, 11, 29);

  testWidgets('renders a 1-bit receipt at the printer width', (tester) async {
    final edition = (await tester.runAsync(() => render(sample(day))))!;
    expect(edition.bitmap.width, 384);
    expect(edition.bitmap.height, greaterThan(400));
    expect(edition.fits, isTrue);
    expect(edition.reductions, isEmpty);
  });

  testWidgets('shortens blocks by priority to fit a short limit', (tester) async {
    final full = (await tester.runAsync(() => render(sample(day))))!;
    final short = (await tester.runAsync(() => render(sample(day), maxMm: (full.lengthMm * 0.7).round())))!;
    expect(short.bitmap.height, lessThan(full.bitmap.height));
    expect(short.reductions, isNotEmpty);
    expect(short.reductions.first.blockId, anyOf('game', 'wikipedia', 'news'), reason: 'low-value blocks go first');
  });

  testWidgets('markets: name, line of the month, close and change', (tester) async {
    final layout = EditionLayout.defaults(Blocks.catalogue);
    final slots = [for (final x in layout.slots) x.blockId == 'stocks' ? x.copyWith(enabled: true) : x];
    Future<RenderedEdition> withLayout(EditionData d) => renderEdition(
          data: d,
          layout: EditionLayout(slots: slots, maxLengthMm: 600),
          catalogue: Blocks.catalogue,
          profile: Profiles.generic58,
          strings: ReceiptStrings.it,
          now: DateTime(2026, 11, 29, 8, 30),
        );
    final q = Quote(pick: const StockPick('ENEL.MI', 'Enel'), currency: 'EUR', price: 9.672, previous: 9.5, closes: const [9.1, 9.3, 9.2, 9.5, 9.672], time: day);
    final base = sample(day);
    final none = (await tester.runAsync(() => withLayout(base)))!;
    final some = (await tester.runAsync(() => withLayout(EditionData(date: base.date, title: base.title, weather: base.weather, quotes: [q]))))!;
    expect(some.blocks.map((b) => b.id), contains('stocks'));
    expect(none.blocks.map((b) => b.id), isNot(contains('stocks')));
    expect(quotePrice(9.672, 'it'), '9,67');
    expect(quotePrice(43215.3, 'it'), '43.215');
    expect(quotePrice(43215.3, 'en'), '43,215');
    expect(quoteChange(q, 'it'), '▲ 1,81%');
  });

  testWidgets('blocks without data are skipped, never empty boxes', (tester) async {
    final empty = (await tester.runAsync(() => render(EditionData(date: day, title: 'T'))))!;
    final full = (await tester.runAsync(() => render(sample(day))))!;
    expect(empty.bitmap.height, lessThan(full.bitmap.height));
  });

  testWidgets('tomorrow and birthdays print when they have something, and are cut before the agenda', (tester) async {
    final base = sample(day);
    final extra = EditionData(
      date: base.date,
      title: base.title,
      weather: base.weather,
      news: base.news,
      onThisDay: base.onThisDay,
      sudoku: base.sudoku,
      sources: base.sources,
      birthdays: const ['Anna', 'Luca'],
      tomorrowWeather: base.weather.first,
      tomorrowEvents: [CalendarEvent(title: 'Dentista', start: DateTime(2026, 11, 30, 9), end: DateTime(2026, 11, 30, 10))],
    );
    final plain = (await tester.runAsync(() => render(base)))!;
    final full = (await tester.runAsync(() => render(extra, maxMm: 2000)))!;
    expect(full.bitmap.height, greaterThan(plain.bitmap.height));
    final tight = (await tester.runAsync(() => render(extra, maxMm: (plain.lengthMm * 0.8).round())))!;
    expect(tight.reductions.map((r) => r.blockId), isNot(contains('agenda')));
  });

  testWidgets('prints the rendered bitmap as ESC/POS and can be stopped', (tester) async {
    final edition = (await tester.runAsync(() => render(sample(day))))!;
    final transport = RecordingTransport();
    final container = ProviderContainer(overrides: [transportFactoryProvider.overrideWithValue((_) => transport)]);
    addTearDown(container.dispose);
    container.read(printersProvider.notifier).add(const PrinterSetup(name: 'Test', profile: Profiles.generic58, address: TcpAddress('test')));

    await tester.runAsync(() => container.read(printControllerProvider.notifier).print(edition.bitmap));
    expect(container.read(printControllerProvider), isA<PrintDone>());
    final expected = [for (final c in const EscPosProtocol().encode(PrintJob(edition.bitmap), Profiles.generic58)) ...c];
    expect(transport.bytes.toBytes(), expected);

    final controller = container.read(printControllerProvider.notifier);
    final job = tester.runAsync(() => controller.print(edition.bitmap));
    controller.stop();
    await job;
    expect(container.read(printControllerProvider), isA<PrintStopped>());
  });
}
