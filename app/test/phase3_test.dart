import 'package:chronicles/features/edition/edition_view.dart';
import 'package:chronicles/receipt/blocks.dart';
import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/state/extras_state.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 17);
  final full = EditionData(
    date: day,
    title: 'T',
    quote: const DailyQuote('La semplicità è la suprema sofisticazione.', 'Leonardo da Vinci'),
    saints: const ['San Lazzaro di Betania', 'San Modesto di Gerusalemme'],
    horoscope: const Horoscope('leo', 'A good day to start something.'),
    fuel: FuelPrices('Lombardia', day, const [FuelPrice('Benzina', 'SELF', 1.889), FuelPrice('Metano', 'SERVITO', 2.1)]),
  );

  testWidgets('the new blocks print when they have something, and are skipped when not', (tester) async {
    final ctx = ReceiptContext(width: 384, strings: ReceiptStrings.it, now: day);
    for (final id in ['quote', 'almanac', 'fuel']) {
      expect(blockRenderers[id]!(full, ctx), isNotEmpty, reason: id);
      expect(blockRenderers[id]!(EditionData(date: day, title: 'T'), ctx), isEmpty, reason: '$id with nothing today');
    }
    final word = EditionData(date: day, title: 'T', word: const DailyWord('serendipity', 'noun', 'A happy accident.'));
    expect(renderQuote(word, ctx), isNotEmpty);
  });

  testWidgets('the page shows them as the paper does', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: EditionPage(data: full, strings: ReceiptStrings.it, blocks: const ['quote', 'almanac', 'fuel']))));
    expect(find.textContaining('La semplicità'), findsOneWidget);
    expect(find.text('— Leonardo da Vinci'), findsOneWidget);
    expect(find.text('San Lazzaro di Betania · San Modesto di Gerusalemme'), findsOneWidget);
    expect(find.text('OROSCOPO · LEONE'), findsOneWidget);
    expect(find.text('1,889 €/l'), findsOneWidget);
    expect(find.text('2,100 €/kg'), findsOneWidget, reason: 'methane is sold by the kilo');
  });

  test('fuel follows the region of the strikes unless one is chosen', () {
    expect(const ExtrasSettings(strikeRegions: ['Lombardia']).fuelArea, 'Lombardia');
    expect(const ExtrasSettings(strikeRegions: ['Lombardia'], fuelRegion: 'Lazio').fuelArea, 'Lazio');
    expect(const ExtrasSettings().fuelArea, '');
    final back = ExtrasSettings.fromJson(const ExtrasSettings(quoteKind: 'word', saints: false, zodiac: 'leo', fuelRegion: 'Lazio').toJson());
    expect([back.quoteKind, back.saints, back.zodiac, back.fuelRegion], ['word', false, 'leo', 'Lazio']);
  });
}
