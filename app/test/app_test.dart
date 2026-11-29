import 'package:chronicles/app.dart';
import 'package:chronicles/features/edition/edition_screen.dart';
import 'package:chronicles/features/print/print_screen.dart';
import 'package:chronicles/state/edition_state.dart';
import 'package:chronicles/state/sources_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// No network in widget tests: every source answers 404 and its block stays empty.
final offline = httpClientProvider.overrideWithValue(MockClient((_) async => http.Response('', 404)));

/// iPhone 18 Pro-like viewport, so the home fits as on the device.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  const it = Locale('it');

  testWidgets('shows the three sections and switches between them', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    expect(find.text('OGGI'), findsOneWidget);
    expect(find.text('SCRIVI'), findsOneWidget);
    expect(find.text('GIOCHI'), findsOneWidget);

    await tester.tap(find.text('GIOCHI'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sudoku n.'), findsOneWidget);
    expect(find.text('IN ARRIVO'), findsWidgets, reason: 'other games are coming soon');
  });

  testWidgets('the edition screen toggles a block in the shared state', (tester) async {
    phone(tester);
    final container = ProviderContainer(overrides: [offline]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('MODIFICA →'));
    await tester.pumpAndSettle();
    expect(find.byType(EditionScreen), findsOneWidget);

    bool weatherOn() => container.read(editionLayoutProvider).slots.firstWhere((s) => s.blockId == 'weather').enabled;
    expect(weatherOn(), isTrue);
    await tester.tap(find.byKey(const ValueKey('toggle-weather')));
    await tester.pumpAndSettle();
    expect(weatherOn(), isFalse);
  });

  testWidgets('print starts the job and ends on the done state, no preview', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline], child: const ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    await tester.tap(find.text("STAMPA L'EDIZIONE"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PrintScreen), findsOneWidget);
    // Rendering and the simulated transfer run on real time.
    for (var i = 0; i < 100 && find.text('TORNA A OGGI').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Stampata.'), findsOneWidget);
    await tester.tap(find.text('TORNA A OGGI'));
    await tester.pumpAndSettle();
    expect(find.byType(PrintScreen), findsNothing);
  });

  testWidgets('works in English too', (tester) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(overrides: [offline], child: const ChroniclesApp(locale: Locale('en'))));
    await tester.pumpAndSettle();
    expect(find.text('TODAY'), findsOneWidget);
  });
}
