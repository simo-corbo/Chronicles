import 'package:chronicles/app.dart';
import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/paper_patterns.dart';
import 'package:chronicles/receipt/quick_prints.dart';
import 'package:chronicles/write/draft.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show offline, phone, setUpStore;

void main() {
  test('a new line splits the paragraph; empty ones go away on blur', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(writeDraftProvider.notifier);
    n.setStyle(0, ParagraphStyle.title);
    n.setText(0, 'Prima di uscire');
    final id = n.split(0, 'Prima di uscire', 'Ritirare il pacco');
    var d = c.read(writeDraftProvider);
    expect(d.paragraphs.map((p) => p.text), ['Prima di uscire', 'Ritirare il pacco']);
    expect(d.paragraphs.last.style, ParagraphStyle.text, reason: 'the new paragraph starts as body text');
    n.setText(id, '');
    n.prune(id);
    d = c.read(writeDraftProvider);
    expect(d.paragraphs, hasLength(1));
    expect(d.isEmpty, isFalse);
  });

  testWidgets('note, list and QR render at the printer width; the masthead is optional', (tester) async {
    Future<int> height(WriteDraft draft) async {
      final r = (await tester.runAsync(() => renderQuickPrint(
            draft: draft,
            title: 'T',
            profile: Profiles.generic58,
            strings: ReceiptStrings.it,
            now: DateTime(2026, 11, 29, 9),
          )))!;
      expect(r.bitmap.width, 384);
      return r.bitmap.height;
    }

    const note = WriteDraft(paragraphs: [Paragraph(0, ParagraphStyle.label, 'Da ricordare'), Paragraph(1, ParagraphStyle.text, 'Comprare il pane.')]);
    final withHead = await height(note);
    final without = await height(note.copyWith(withMasthead: false));
    expect(without, lessThan(withHead));
    expect(await height(const WriteDraft(kind: DraftKind.list, listTitle: 'Spesa', items: ['Pane', 'Latte'])), greaterThan(0));
    expect(await height(const WriteDraft(kind: DraftKind.qr, qrText: 'https://example.org')), greaterThan(150));
  });

  test('blank paper is as long as chosen once torn, whatever the printer adds', () async {
    Future<int> rows(int mm, PrinterProfile profile) async =>
        (await renderQuickPrint(draft: WriteDraft(kind: DraftKind.blank, blankMm: mm), title: 'T', profile: profile, strings: ReceiptStrings.it, now: DateTime(2026, 12, 16))).bitmap.height;
    // The PM290C adds 15 mm for the tear bar: 4 cm are 25 mm of blank image.
    expect(await rows(40, Profiles.pm290c), 25 * 8);
    // ESC/POS feeds 4 lines of 1/6 inch (about 17 mm) after the image.
    expect(await rows(40, Profiles.generic58), closeTo((40 - 4 * 25.4 / 6) * Profiles.generic58.dotsPerMm, 1));
    expect(await rows(10, Profiles.pm290c), 0, reason: 'shorter than the feed: the feed alone');
    expect(const WriteDraft(kind: DraftKind.blank).isEmpty, isFalse, reason: 'always ready to print');
  });

  test('blank paper stays between 1 and 30 cm', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(writeDraftProvider.notifier)..setBlankMm(5);
    expect(c.read(writeDraftProvider).blankMm, 10);
    n.setBlankMm(1000);
    expect(c.read(writeDraftProvider).blankMm, 300);
  });

  testWidgets('Write has blank paper: pick a size, step it by half centimetres, print', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: Locale('it'))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scrivi').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CARTA BIANCA'));
    await tester.pumpAndSettle();
    expect(find.text('4 cm'), findsWidgets, reason: '4 cm to start with');
    await tester.tap(find.text('8 cm'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('blank5')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('blank-size')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('blank-size'))).data, '8,5 cm');
    expect(find.text('Con testata'), findsNothing, reason: 'blank paper has no masthead');
    await tester.ensureVisible(find.byKey(const ValueKey('pattern-hexagons')));
    await tester.tap(find.byKey(const ValueKey('pattern-hexagons')));
    await tester.pumpAndSettle();
    expect(ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('blank-size')))).read(writeDraftProvider).blankPattern, 'hexagons');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Stampa'));
    final print = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Stampa'));
    expect(print.onPressed, isNotNull);
  });

  test('every ruling prints, inside the paper; light lines are lighter than normal ones', () async {
    Future<MonoBitmap> ruled(PaperPattern p) async =>
        (await renderQuickPrint(draft: WriteDraft(kind: DraftKind.blank, blankMm: 60, blankPattern: p.name), title: 'T', profile: Profiles.pm290c, strings: ReceiptStrings.it, now: DateTime(2026, 12, 16))).bitmap;
    int ink(MonoBitmap b) => b.data.fold(0, (n, byte) => n + byte.toRadixString(2).replaceAll('0', '').length);
    for (final p in PaperPattern.values) {
      final b = await ruled(p);
      expect(b.width, 384, reason: p.name);
      expect(ink(b) > 0, p != PaperPattern.plain, reason: '${p.name} draws something, plain draws nothing');
      expect(ink(b) < b.width * b.height / 3, isTrue, reason: '${p.name} is a ruling, not a fill');
    }
    final pen = BitmapPen(MonoBitmap(80, 4), 8);
    pen.line(const Offset(0, 0.1), const Offset(9.9, 0.1), Stroke.light);
    pen.line(const Offset(0, 0.3), const Offset(9.9, 0.3));
    expect(ink(MonoBitmap.fromBytes(80, 1, pen.bitmap.rows(1, 1))) , lessThan(ink(MonoBitmap.fromBytes(80, 1, pen.bitmap.rows(2, 1)))));
    expect(PaperPattern.byName('nope'), PaperPattern.plain);
  });
}
