import 'package:chronicles/app.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// On a simulator: `flutter test integration_test -d <udid>`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings can run the setup again', (tester) async {
    final store = await PreferencesStore.open();
    store.write(StoreKeys.onboarding, {'done': true});
    await tester.pumpWidget(ProviderScope(overrides: [storeProvider.overrideWithValue(store)], child: const ChroniclesApp(locale: Locale('it'))));
    await tester.pump(const Duration(seconds: 2));
    if (const String.fromEnvironment('CHRONICLES_START').isEmpty) await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pump(const Duration(seconds: 1));
    final redo = find.text('Rifai la configurazione iniziale');
    await tester.scrollUntilVisible(redo, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(redo);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Inizia'), findsOneWidget);
  });
}
