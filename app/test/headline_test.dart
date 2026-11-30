import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/headline.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_test/flutter_test.dart';

DayWeather weather({int code = 3, int max = 9, int min = 3, int rain = 10}) => DayWeather(
      place: const Place('Milano', 45.46, 9.19),
      code: code,
      minTemperature: min,
      maxTemperature: max,
      rainProbability: rain,
      sunrise: '07:41',
      sunset: '16:41',
      parts: const [],
      rainWindows: const [],
    );

void main() {
  final day = DateTime(2026, 11, 30);
  CalendarEvent at(String t, int h) => CalendarEvent(title: t, start: DateTime(2026, 11, 30, h), end: DateTime(2026, 11, 30, h + 1));

  test('the agenda leads on an ordinary day; the weather goes underneath', () {
    final h = buildHeadline(EditionData(date: day, title: 'T', weather: [weather(rain: 50)], events: [at('riunione di progetto', 10), at('Dentista', 17)]), ReceiptStrings.it);
    expect(h.title, 'Riunione di progetto alle 10');
    expect(h.dek, 'In tutto due impegni. Massima 9°, minima 3°, pioggia al 50%.');
  });

  test('bad weather beats the agenda; birthdays and countdowns beat everything', () {
    final snowy = EditionData(date: day, title: 'T', weather: [weather(code: 73, max: 1, min: -4)], events: [at('Call', 9)]);
    expect(buildHeadline(snowy, ReceiptStrings.it).title, 'Neve su Milano');
    expect(buildHeadline(snowy, ReceiptStrings.it).dek, 'Un impegno, alle 9. Massima 1°, minima -4°.');
    final party = EditionData(date: day, title: 'T', weather: [weather(code: 73)], birthdays: const ['Anna', 'Luca']);
    expect(buildHeadline(party, ReceiptStrings.it).title, 'Buon compleanno, Anna e Luca');
    final big = EditionData(date: day, title: 'T', countdowns: const [('Vacanze', 0)], birthdays: const ['Anna']);
    expect(buildHeadline(big, ReceiptStrings.it).title, 'Oggi è il giorno: vacanze');
  });

  test('a national strike tomorrow, and quiet days', () {
    final strike = EditionData(date: day, title: 'T', weather: [weather()], strikes: [
      Strike(start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 1), sector: 'Generale', relevance: 'Nazionale', region: 'Italia', mode: '', category: ''),
    ]);
    expect(buildHeadline(strike, ReceiptStrings.it).title, 'Sciopero generale domani');
    expect(buildHeadline(EditionData(date: day, title: 'T', weather: [weather(code: 0, max: 14)]), ReceiptStrings.it).title, 'Sole su Milano, 14\u00A0gradi');
    expect(buildHeadline(EditionData(date: day, title: 'T'), ReceiptStrings.it).title, 'Buongiorno');
  });

  test('English', () {
    final h = buildHeadline(EditionData(date: day, title: 'T', weather: [weather(code: 61)], events: const []), ReceiptStrings.en);
    expect(h.title, 'Rain in Milano');
    expect(h.dek, 'Nothing scheduled. High 9°, low 3°.');
  });
}
