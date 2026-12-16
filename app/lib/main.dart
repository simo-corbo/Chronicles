import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'dev/snapshot.dart';
import 'storage/local_store.dart';
import 'update/app_update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await PreferencesStore.open();
  // A Mac that ran the sandboxed app keeps its settings.
  await bringOverSandboxedSettings(store);
  runApp(DebugSnapshot(child: ProviderScope(overrides: [storeProvider.overrideWithValue(store)], child: const ChroniclesApp())));
}
