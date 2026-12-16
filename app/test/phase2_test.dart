import 'package:chronicles/core/theme/tokens.dart';
import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/headline.dart';
import 'package:chronicles/receipt/receipt_builder.dart';
import 'package:chronicles/receipt/template.dart';
import 'package:chronicles/state/extras_state.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 16);
  const milano = Place('Milano', 45.46, 9.19);
  const sunny = DayWeather(place: milano, code: 0, minTemperature: 4, maxTemperature: 12, rainProbability: 0, sunrise: '07:50', sunset: '16:40', parts: [], rainWindows: []);

  group('fonts and size', () {
    test('the reader\'s choices change the template, and only what was chosen', () {
      final plain = Templates.newspaper.withChoices();
      expect([plain.headlineFont, plain.bodyFont, plain.serifBody, plain.textScale], [Templates.newspaper.headlineFont, Templates.newspaper.bodyFont, false, 1]);
      final chosen = Templates.newspaper.withChoices(titleFont: 'sans', bodyFont: 'serif', textScale: 1.3);
      expect(chosen.headlineFont, Fonts.receipt);
      expect(chosen.serifBody, isTrue);
      expect(chosen.textScale, 1.3);
      expect(Templates.journal.withChoices(bodyFont: 'sans').serifBody, isFalse, reason: 'the journal reads in the serif unless the sans is chosen');
      expect(Templates.newspaper.withChoices(titleFont: 'display').displayTitles, isTrue);
      expect(const ExtrasSettings(textSize: 'larger', titleFont: 'condensed').paperTemplate.headlineFont, Fonts.label);
    });

    testWidgets('text grows with the chosen size on the printout', (tester) async {
      final normal = ReceiptBuilder(384), large = ReceiptBuilder(384, template: Templates.newspaper.withChoices(textScale: 1.3));
      expect(large.bodyStyle().fontSize! / normal.bodyStyle().fontSize!, closeTo(1.3, 0.01));
      expect(large.headlineStyle().fontSize! / normal.headlineStyle().fontSize!, closeTo(1.3, 0.01));
    });

    testWidgets('every line of a paragraph is a whole number of dots tall', (tester) async {
      final b = ReceiptBuilder(384)..gap(0.4);
      final top = b.y;
      b.text('Una frase abbastanza lunga da andare a capo più volte sulla carta stretta di una stampante termica.', b.bodyStyle(16));
      final height = b.y - top;
      expect(height, height.roundToDouble(), reason: 'lines of whole dots add up to whole dots');
      final line = (16 * 1.25).roundToDouble();
      expect(height % line, 0, reason: 'each line exactly the same height');
    });
  });

  group('masthead', () {
    test('the ears say what was chosen, or nothing', () {
      final d = EditionData(date: day, title: 'T', weather: const [sunny], reader: 'Simone');
      final s = ReceiptStrings.it;
      expect(earLines('weather', d, s), ('MILANO', '12° / 4°'));
      expect(earLines('number', d, s), ('ANNO I', 'N. 350'));
      expect(earLines('date', d, s), ('MERCOLEDÌ', '16 dicembre'));
      expect(earLines('reader', d, s), ('PER', 'Simone'));
      expect(earLines('sun', d, s), ('SOLE', '07:50 · 16:40'));
      expect(earLines('none', d, s), isNull);
      expect(earLines('reader', EditionData(date: day, title: 'T'), s), isNull, reason: 'no reader, no ear');
    });
  });

  group('headline', () {
    final data = EditionData(
      date: day,
      title: 'T',
      weather: const [sunny],
      birthdays: const ['Giulia'],
      events: [CalendarEvent(title: 'riunione', start: DateTime(2026, 12, 16, 9), end: DateTime(2026, 12, 16, 10))],
    );

    test('the topics are tried in the reader\'s order', () {
      expect(buildHeadline(data, ReceiptStrings.it).title, 'Buon compleanno, Giulia');
      final agendaFirst = EditionData(date: day, title: 'T', weather: data.weather, birthdays: data.birthdays, events: data.events, headlineOrder: const ['agenda', 'birthday']);
      expect(buildHeadline(agendaFirst, ReceiptStrings.it).title, 'Riunione alle 9');
      final weatherFirst = EditionData(date: day, title: 'T', weather: data.weather, birthdays: data.birthdays, events: data.events, headlineOrder: const ['weather']);
      expect(buildHeadline(weatherFirst, ReceiptStrings.it).title, 'Sole su Milano, 12 gradi');
      expect(completeTopics(const ['weather', 'nope']), ['weather', 'countdown', 'birthday', 'severeWeather', 'strike', 'agenda']);
    });

    test('the reader\'s own headline wins for its day only, with the usual sub-line', () {
      final own = EditionData(date: day, title: 'T', weather: data.weather, events: data.events, customHeadline: 'Oggi si trasloca');
      final h = buildHeadline(own, ReceiptStrings.it);
      expect(h.title, 'Oggi si trasloca');
      expect(h.dek, contains('impegno'));
      const e = ExtrasSettings(headlineToday: 'Oggi si trasloca', headlineTodayDate: '2026-12-16');
      expect(e.headlineFor(day), 'Oggi si trasloca');
      expect(e.headlineFor(day.add(const Duration(days: 1))), isNull, reason: 'tomorrow the automatic one is back');
    });
  });

  test('the new settings are saved and read back', () {
    const e = ExtrasSettings(
      titleFont: 'sans',
      bodyFont: 'serif',
      textSize: 'large',
      motto: 'Fondato nel 2026',
      earLeft: 'date',
      earRight: 'none',
      logo: 'star',
      headlineOrder: ['weather', 'agenda'],
      headlineToday: 'Ciao',
      headlineTodayDate: '2026-12-16',
    );
    final back = ExtrasSettings.fromJson(e.toJson());
    expect([back.titleFont, back.bodyFont, back.textSize, back.motto, back.earLeft, back.earRight, back.logo], ['sans', 'serif', 'large', 'Fondato nel 2026', 'date', 'none', 'star']);
    expect(back.headlineOrder, ['weather', 'agenda']);
    expect(back.headlineFor(day), 'Ciao');
    final old = ExtrasSettings.fromJson(const {});
    expect([old.titleFont, old.bodyFont, old.textSize, old.motto, old.earLeft, old.earRight, old.logo], ['style', 'style', 'normal', '', 'weather', 'number', 'none']);
  });
}
