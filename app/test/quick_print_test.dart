import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/receipt/quick_prints.dart';
import 'package:chronicles/write/draft.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
