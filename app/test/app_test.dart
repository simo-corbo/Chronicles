import 'package:chronicles/app.dart';
import 'package:chronicles/features/edition/edition_screen.dart';
import 'package:chronicles/state/edition_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const it = Locale('it');

  testWidgets('shows the three sections and switches between them', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChroniclesApp(locale: it)));
    await tester.pumpAndSettle();
    expect(find.text('OGGI'), findsOneWidget);
    expect(find.text('SCRIVI'), findsOneWidget);
    expect(find.text('GIOCHI'), findsOneWidget);

    await tester.tap(find.text('GIOCHI'));
    await tester.pumpAndSettle();
    expect(find.text('Sudoku'), findsOneWidget);
    expect(find.text('IN ARRIVO'), findsWidgets, reason: 'other games are coming soon');
  });

  testWidgets('the edition screen toggles a block in the shared state', (tester) async {
    final container = ProviderContainer();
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

  testWidgets('works in English too', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChroniclesApp(locale: Locale('en'))));
    await tester.pumpAndSettle();
    expect(find.text('TODAY'), findsOneWidget);
  });
}
