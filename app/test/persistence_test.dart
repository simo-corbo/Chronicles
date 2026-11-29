import 'package:chronicles/state/edition_state.dart';
import 'package:chronicles/state/games_state.dart';
import 'package:chronicles/state/onboarding_state.dart';
import 'package:chronicles/state/settings_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProviderContainer open(LocalStore store) => ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);

  test('layout, settings and game choice survive a restart', () async {
    final store = MemoryStore();
    final first = open(store);
    first.read(editionLayoutProvider.notifier).toggle('weather');
    first.read(editionLayoutProvider.notifier).move(0, 3);
    first.read(sharedGameProvider.notifier).set(false);
    first.read(editionSettingsProvider.notifier).update((s) => s.copyWith(title: 'Cronache', places: const [Place('Roma', 41.9, 12.5)]));
    final layout = first.read(editionLayoutProvider);
    first.dispose();

    final second = open(store);
    addTearDown(second.dispose);
    expect(second.read(editionLayoutProvider).toJson(), layout.toJson());
    expect(second.read(sharedGameProvider), isFalse);
    expect(second.read(editionSettingsProvider).title, 'Cronache');
    expect(second.read(editionSettingsProvider).places.single.name, 'Roma');
  });

  test('unreadable saved data falls back to defaults', () async {
    final store = MemoryStore();
    await store.write(StoreKeys.layout, {'slots': 'broken'});
    await store.write(StoreKeys.settings, {'places': 42});
    final c = open(store);
    addTearDown(c.dispose);
    expect(c.read(editionLayoutProvider).slots, isNotEmpty);
    expect(c.read(editionSettingsProvider).places.single.name, 'Milano');
  });

  test('the setup can be run again and is remembered when done', () {
    final store = MemoryStore();
    final c = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
    addTearDown(c.dispose);
    expect(c.read(onboardingDoneProvider), isFalse);
    c.read(onboardingDoneProvider.notifier).complete();
    expect(store.read(StoreKeys.onboarding)!['done'], isTrue);
    c.read(onboardingDoneProvider.notifier).restart();
    expect(c.read(onboardingDoneProvider), isFalse);
    expect(store.read(StoreKeys.onboarding)!['done'], isFalse);
  });
}
