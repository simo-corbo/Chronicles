import 'package:chronicles/app.dart';
import 'package:chronicles/core/stage/printer_stage.dart';
import 'package:chronicles/features/edition/edition_screen.dart';
import 'package:chronicles/state/edition_state.dart';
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
  setUp(() => PrinterStage.tiltSource = () => const Stream.empty());

  testWidgets('shows the three sections and switches between them', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    expect(find.text('Oggi'), findsOneWidget);
    expect(find.text('Scrivi'), findsWidgets);
    expect(find.text('Giochi'), findsWidgets);

    await tester.tap(find.text('Giochi').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Sudoku n.'), findsOneWidget);
    expect(find.text('IN ARRIVO'), findsWidgets, reason: 'other games are coming soon');
  });

  testWidgets('the edition screen toggles a block in the shared state', (tester) async {
    phone(tester);
    final container = ProviderContainer(overrides: [offline, storeProvider.overrideWithValue(setUpStore())]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blocchi'));
    await tester.pumpAndSettle();
    expect(find.byType(EditionScreen), findsOneWidget);

    bool weatherOn() => container.read(editionLayoutProvider).slots.firstWhere((s) => s.blockId == 'weather').enabled;
    expect(weatherOn(), isTrue);
    await tester.tap(find.byKey(const ValueKey('toggle-weather')));
    await tester.pumpAndSettle();
    expect(weatherOn(), isFalse);
  });

  testWidgets('printing happens on the home scene: the button becomes progress, then done', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is FilledButton).first);
    // Rendering and the simulated transfer run on real time.
    for (var i = 0; i < 100 && find.text('Fatto').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Stampata.'), findsOneWidget);
    await tester.tap(find.text('Fatto'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Leggi'), findsOneWidget, reason: 'back to the newspaper and its two commands');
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
    expect(find.text("Marco's Chronicles"), findsOneWidget, reason: 'the masthead follows the name');
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non ora'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Più tardi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apri il giornale'));
    await tester.pumpAndSettle();
    expect(find.text('Leggi'), findsOneWidget);
  });

  testWidgets('works in English too', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline, storeProvider.overrideWithValue(setUpStore())], child: const ChroniclesApp(locale: Locale('en'))));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
  });
}
