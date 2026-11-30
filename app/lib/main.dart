import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'dev/snapshot.dart';
import 'storage/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await PreferencesStore.open();
  runApp(DebugSnapshot(child: ProviderScope(overrides: [storeProvider.overrideWithValue(store)], child: const ChroniclesApp())));
}
