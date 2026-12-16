import 'package:chronicles/app.dart';
import 'package:chronicles/state/edition_data_state.dart';
import 'package:chronicles/state/settings_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show offline, phone, setUpStore;

NewsSection section(String title, int n) => NewsSection(title, [for (var i = 1; i <= n; i++) NewsItem(title: '$title $i', lead: '', source: 'x')]);

void main() {
  test('the stories are shared among the sections in turns, in order', () {
    final shared = shareNews([section('Italia', 5), section('Mondo', 5), section('Tecnologia', 5)], 5);
    expect([for (final s in shared) s.items.length], [2, 2, 1]);
    expect(shared.first.items.map((i) => i.title), ['Italia 1', 'Italia 2']);
  });

  test('a section with few stories leaves room to the others; empty ones are dropped', () {
    final shared = shareNews([section('Italia', 1), section('Mondo', 6), section('Vuota', 0)], 5);
    expect([for (final s in shared) s.title], ['Italia', 'Mondo']);
    expect([for (final s in shared) s.items.length], [1, 4]);
  });

  test('never more than there are, and a single story takes the first section', () {
    expect(shareNews([section('A', 2), section('B', 1)], 15).expand((s) => s.items), hasLength(3));
    expect([for (final s in shareNews([section('A', 3), section('B', 3)], 1)) s.title], ['A']);
  });

  test('older settings counted per section: the same total carries over', () {
    final old = EditionSettings.fromJson({
      'newsPerSection': 2,
      'news': [
        {'title': 'Italia', 'outlets': ['ansa']},
        {'title': 'Mondo', 'outlets': ['bbc']},
        {'title': 'Tecnologia', 'outlets': ['ars']},
      ],
    });
    expect(old.newsCount, 6);
    expect(EditionSettings.fromJson(const {'newsCount': 4}).newsCount, 4);
    expect(EditionSettings.fromJson(const {'newsCount': 99}).newsCount, EditionSettings.maxNews);
    expect(EditionSettings.fromJson(const {}).newsCount, 6);
    expect(EditionSettings.fromJson(const EditionSettings(newsCount: 3).toJson()).newsCount, 3);
  });

  testWidgets('the radio on the desk opens the news, where the number of stories is set', (tester) async {
    phone(tester);
    final container = ProviderContainer(overrides: [offline, storeProvider.overrideWithValue(setUpStore())]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const ChroniclesApp(locale: Locale('it'))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Impostazioni'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('desk-radio')));
    await tester.pumpAndSettle();
    expect(find.text('Quante notizie'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('news-count'))).data, '6');
    await tester.tap(find.byKey(const ValueKey('news-fewer')));
    await tester.tap(find.byKey(const ValueKey('news-fewer')));
    await tester.pumpAndSettle();
    expect(container.read(editionSettingsProvider).newsCount, 4);
    expect(tester.widget<Text>(find.byKey(const ValueKey('news-count'))).data, '4');
  });
}
