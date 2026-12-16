import 'package:chronicles/app.dart';
import 'package:chronicles/features/edition/edition_screen.dart';
import 'package:chronicles/features/shell.dart';
import 'package:chronicles/features/today/newspaper.dart';
import 'package:chronicles/state/edition_state.dart';
import 'package:chronicles/state/extras_state.dart';
import 'package:chronicles/state/games_state.dart';
import 'package:chronicles/state/settings_state.dart';
import 'package:chronicles/state/sources_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// No network in widget tests: every source answers 404 and its block stays empty.
final offline = httpClientProvider.overrideWithValue(MockClient((_) async => http.Response('', 404)));

/// A phone where the first-run setup has been done.
MemoryStore setUpStore() => MemoryStore()..write(StoreKeys.onboarding, {'done': true});

/// iPhone 18 Pro-like viewport, so the home fits as on the device.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  const it = Locale('it');

  testWidgets('shows the four sections and switches between them', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    expect(find.text('Oggi'), findsOneWidget);
    expect(find.text('Scrivi'), findsWidgets);
    expect(find.text('Giochi'), findsWidgets);

    await tester.tap(find.text('Giochi').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('game-card-sudoku')), findsOneWidget);
    expect(find.text('IN ARRIVO'), findsWidgets, reason: 'other games are coming soon, with their sticker');
  });

  testWidgets('the edition screen toggles a block in the shared state', (tester) async {
    phone(tester);
    final container = ProviderContainer(overrides: [offline, storeProvider.overrideWithValue(setUpStore())]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Impostazioni'));
    await tester.pumpAndSettle();
    // The scissors on the desk open the cuttings of the paper.
    await tester.tap(find.byKey(const ValueKey('desk-scissors')));
    await tester.pumpAndSettle();
    expect(find.byType(EditionEditor), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('toggle-weather')), 200, scrollable: find.descendant(of: find.byType(EditionEditor), matching: find.byType(Scrollable)).first);
    await tester.pumpAndSettle();

    bool weatherOn() => container.read(editionLayoutProvider).slots.firstWhere((s) => s.blockId == 'weather').enabled;
    expect(weatherOn(), isTrue);
    await tester.tap(find.byKey(const ValueKey('toggle-weather')));
    await tester.pumpAndSettle();
    expect(weatherOn(), isFalse);
  });

  testWidgets('printing takes the whole screen: the paper comes out, then done, back home unwrapped', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    // The command is enabled once the edition is rendered (real time).
    for (var i = 0; i < 100 && find.textContaining(' cm ').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Stampa il giornale'));
    // Rendering and the simulated transfer run on real time.
    for (var i = 0; i < 300 && find.text('Buona lettura.').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Buona lettura.'), findsOneWidget);
    await tester.tap(find.text('Fatto'));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Stampa il giornale'), findsOneWidget, reason: 'back to the paper and its one command');
    expect(find.byType(PlasticSleeve), findsNothing, reason: 'the sleeve stays off for the day');
  });

  testWidgets('first run walks through the setup and lands on the newspaper', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    expect(find.text('Inizia'), findsOneWidget);
    await tester.tap(find.text('Inizia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Marco');
    await tester.pump();
    expect(find.text("Marco's Chronicles"), findsOneWidget, reason: 'the masthead on the desk follows the name');
    // Back and forward again.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Inizia'), findsOneWidget);
    await tester.tap(find.text('Inizia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Un quadro'));
    await tester.tap(find.text('Un quadro'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Avanti'));
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non ora'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    // News, strikes and rates.
    Future<void> tapVisible(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }
    // Each optional part starts with a question: yes opens its setup.
    expect(find.text('Vuoi le notizie?'), findsOneWidget);
    await tapVisible('Sì');
    await tapVisible('Corriere della Sera');
    await tapVisible('Avanti');
    expect(find.text('Vuoi sapere degli scioperi?'), findsOneWidget);
    await tapVisible('Sì');
    await tapVisible('Lombardia');
    await tapVisible('Bergamo');
    await tapVisible('Avanti');
    expect(find.text('Vuoi cambi e borsa?'), findsOneWidget);
    await tapVisible('Sì');
    await tapVisible('JPY');
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    expect(container.read(extrasProvider).strikeProvinces, ['Bergamo']);
    expect(container.read(extrasProvider).currencies, contains('JPY'));
    expect(container.read(editionLayoutProvider.notifier).isEnabled('strikes'), isTrue);
    expect(container.read(editionLayoutProvider.notifier).isEnabled('rates'), isTrue);
    expect(container.read(editionSettingsProvider).newsSections.first.$2, contains('corriere'));
    await tapVisible('Avanti');
    // No game: the block goes off and the setup goes on.
    expect(find.text('Vuoi un gioco ogni mattina?'), findsOneWidget);
    await tapVisible('No, grazie');
    expect(container.read(editionLayoutProvider.notifier).isEnabled('game'), isFalse);
    // The order of the paper: yes opens the cuttings, back returns to the question.
    expect(find.text('Vuoi cambiare l’ordine del giornale?'), findsOneWidget);
    await tapVisible('Sì, lo sistemo');
    expect(find.text("L'ordine del giornale"), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Vuoi cambiare l’ordine del giornale?'), findsOneWidget);
    await tapVisible('Va bene così');
    await tester.tap(find.text('Più tardi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vai al giornale'));
    await tester.pumpAndSettle();
    expect(find.text('Stampa il giornale'), findsOneWidget);
  });

  testWidgets('games show today\'s puzzles as cards', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giochi').last);
    await tester.pumpAndSettle();
    for (final game in ['sudoku', 'wordsearch', 'maze', 'chess', 'riddle']) {
      expect(find.byKey(ValueKey('game-card-$game')), findsOneWidget, reason: game);
    }
    // Chess goes into the paper's rotation with its switch.
    final container = ProviderScope.containerOf(tester.element(find.byType(Shell)));
    await tester.scrollUntilVisible(find.byKey(const ValueKey('in-paper-chess')), 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(const ValueKey('in-paper-chess')));
    await tester.pumpAndSettle();
    final before = container.read(extrasProvider).rotation.contains('chess');
    await tester.tap(find.byKey(const ValueKey('in-paper-chess')));
    await tester.pumpAndSettle();
    expect(container.read(extrasProvider).rotation.contains('chess'), !before);

    // Sudoku is played on the phone: a digit goes into the chosen empty cell.
    await tester.ensureVisible(find.byKey(const ValueKey('open-game-sudoku')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-game-sudoku')));
    await tester.pumpAndSettle();
    final sudoku = container.read(dailySudokuProvider);
    final empty = sudoku.puzzle.indexOf(0);
    await tester.tap(find.byKey(ValueKey('sudoku-$empty')));
    await tester.tap(find.text('${sudoku.solution[empty]}').last);
    await tester.pumpAndSettle();
    expect((container.read(gamePlayProvider)[sudoku.id]! as List)[empty], sudoku.solution[empty]);
  });

  testWidgets('settings can run the setup again', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Impostazioni'));
    await tester.pumpAndSettle();
    // Every object on the desk opens its section, the back arrow returns to the desk.
    for (final item in ['paper', 'scissors', 'stamp', 'printer', 'window', 'calendar', 'phone', 'notebook', 'radio', 'ticket', 'chart']) {
      await tester.tap(find.byKey(ValueKey('desk-$item')));
      await tester.pumpAndSettle();
      expect(find.text('Tocca un oggetto sulla scrivania.'), findsNothing, reason: item);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Tocca un oggetto sulla scrivania.'), findsOneWidget, reason: item);
    }
    // The lamp is a switch: system → light → dark → system.
    final container = ProviderScope.containerOf(tester.element(find.byType(Shell)));
    for (final expected in ['light', 'dark', 'system']) {
      await tester.tap(find.byKey(const ValueKey('desk-lamp')));
      await tester.pumpAndSettle();
      expect(container.read(extrasProvider).theme, expected);
    }
    await tester.tap(find.byKey(const ValueKey('desk-coffee')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Rifai la configurazione iniziale'), 300);
    await tester.ensureVisible(find.text('Rifai la configurazione iniziale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rifai la configurazione iniziale'));
    await tester.pumpAndSettle();
    expect(find.text('Inizia'), findsOneWidget);
  });

  testWidgets('works in English too', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: Locale('en'))));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
  });
}
