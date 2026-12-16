import 'package:chronicles/app.dart';
import 'package:chronicles/features/today/newspaper.dart';
import 'package:chronicles/features/today/newspaper_reader.dart';
import 'package:chronicles/features/today/page_flip.dart';
import 'package:chronicles/state/paper_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show offline, phone, setUpStore;

void main() {
  group('paginate', () {
    test('fills each column before the next, then the next page', () {
      final pages = paginate([40, 40, 40, 40, 40], List.filled(5, false), first: 100, rest: 100, columns: 2);
      expect(pages, [
        [
          [0, 1],
          [2, 3],
        ],
        [
          [4],
        ],
      ]);
    });

    test('a section title moves on with its first line', () {
      // Title 20 + line 50 do not fit in the 30 left after the first piece.
      final pages = paginate([70, 20, 50, 10], [false, true, false, false], first: 100, rest: 100, columns: 1);
      expect(pages, [
        [
          [0],
        ],
        [
          [1, 2, 3],
        ],
      ]);
    });

    test('the front page has less room than the others', () {
      final pages = paginate([30, 30, 30, 30, 30], List.filled(5, false), first: 70, rest: 100, columns: 1);
      expect(pages.map((p) => p.first.length), [2, 3]);
    });

    test('a piece taller than a page still gets a page of its own', () {
      final pages = paginate([500, 20], [false, false], first: 100, rest: 100, columns: 1);
      expect(pages, [
        [
          [0],
        ],
        [
          [1],
        ],
      ]);
    });

    test('a title stays with what follows even when together they exceed a page', () {
      // A maze with its title, taller than a page: the title is not left alone.
      final pages = paginate([300, 40, 450, 20], [false, true, false, false], first: 400, rest: 400, columns: 1);
      expect(pages, [
        [
          [0],
        ],
        [
          [1, 2],
        ],
        [
          [3],
        ],
      ]);
    });

    test('what does not fit under the front head but fits a page goes to the next page', () {
      expect(paginate([90, 10], [false, false], first: 60, rest: 100, columns: 1), [
        [<int>[]],
        [
          [0, 1],
        ],
      ]);
      // Taller than a whole page: it stays where it starts, drawn smaller.
      expect(paginate([150], [false], first: 60, rest: 100, columns: 1), [
        [
          [0],
        ],
      ]);
    });

    test('with no room under the front head the text starts on the second page', () {
      final pages = paginate([30], [false], first: 20, rest: 100, columns: 1);
      expect(pages, [
        [<int>[]],
        [
          [0],
        ],
      ]);
    });
  });

  test('the paper wears with the hours and with the pages turned', () {
    final at = DateTime(2026, 12, 1, 8);
    expect(const PaperDay().wearAt(at), 0, reason: 'still in its sleeve');
    final fresh = PaperDay(unwrapped: at);
    expect(fresh.wearAt(at), 0);
    expect(fresh.wearAt(at.add(const Duration(hours: 7))), closeTo(0.5, 0.01));
    expect(PaperDay(unwrapped: at, turns: 10).wearAt(at), greaterThan(0.1));
    expect(PaperDay(unwrapped: at, turns: 500).wearAt(at.add(const Duration(hours: 20))), 1);
  });

  testWidgets('a tap tears the sleeve, then the paper is leafed through on the home', (tester) async {
    phone(tester);
    final store = setUpStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [offline, storeProvider.overrideWithValue(store)],
        child: const ChroniclesApp(locale: Locale('it')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PlasticSleeve), findsOneWidget);
    expect(find.byType(NewspaperReader), findsOneWidget, reason: 'the paper lies open on the home, under its sleeve');

    await tester.tap(find.byKey(const ValueKey('today-paper')));
    await tester.pumpAndSettle();
    expect(find.byType(PlasticSleeve), findsNothing);
    expect(store.read(StoreKeys.paper)?['unwrapped'], isNotNull, reason: 'out of the sleeve for the day');

    // The edition is gathered on real time, then measured and laid out in pages.
    for (var i = 0; i < 100 && (find.byType(PageFlip).evaluate().isEmpty || tester.widget<PageFlip>(find.byType(PageFlip)).count < 2); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    final count = tester.widget<PageFlip>(find.byType(PageFlip)).count;
    expect(count, greaterThan(1), reason: 'the paper runs on over several pages on a phone');
    expect(find.textContaining('1 / $count'), findsOneWidget);

    // Dragged from the right edge to the left, the page turns over, right there.
    final box = tester.getRect(find.byType(PageFlip));
    await tester.dragFrom(box.centerRight - const Offset(20, 0), Offset(-box.width * 0.6, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 / $count'), findsOneWidget);
    expect(find.text('— 2 —'), findsOneWidget);
    expect(store.read(StoreKeys.paper)?['turns'], 1, reason: 'each page turned adds to the handling');

    // A tap near the left edge brings the first page back.
    await tester.tapAt(box.centerLeft + const Offset(20, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 / $count'), findsOneWidget);
  });
}
