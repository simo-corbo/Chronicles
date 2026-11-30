import 'package:chronicles/accounts/accounts.dart';
import 'package:chronicles_sources/chronicles_sources.dart' show StockPick;
import 'package:chronicles/state/accounts_state.dart';
import 'package:chronicles/state/extras_state.dart';
import 'package:chronicles/state/ics_state.dart';
import 'package:chronicles/state/sources_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final monday = DateTime(2026, 11, 30);

  test('countdowns ahead, soonest first, today included', () {
    final list = countdownsFor([
      Countdown(title: 'Vacanze', date: DateTime(2026, 12, 20)),
      Countdown(title: 'Passato', date: DateTime(2026, 11, 1)),
      Countdown(title: 'Oggi', date: DateTime(2026, 11, 30)),
    ], monday.add(const Duration(hours: 7)));
    expect(list, [('Oggi', 0), ('Vacanze', 20)]);
  });

  test('bins: the evening before the collection day', () {
    const rules = [BinRule(weekday: 2, label: 'plastica'), BinRule(weekday: 2, label: 'carta'), BinRule(weekday: 4, label: 'umido')];
    expect(binsTonight(rules, monday), ['plastica', 'carta']);
    expect(binsTonight(rules, monday.add(const Duration(days: 1))), isEmpty);
  });

  test('strike areas saved by earlier versions become lists', () {
    expect(ExtrasSettings.fromJson({'strikeRegion': 'Lombardia', 'strikeProvince': ''}).strikeRegions, ['Lombardia']);
    final both = ExtrasSettings.fromJson({'strikeRegion': 'Lombardia', 'strikeProvince': 'Bergamo'});
    expect(both.strikeRegions, isEmpty, reason: 'the province already brings its region-wide strikes');
    expect(both.strikeProvinces, ['Bergamo']);
    final now = ExtrasSettings.fromJson(const ExtrasSettings(strikeProvinces: ['Roma', 'Bergamo'], stocks: [StockPick('RACE.MI', 'Ferrari')]).toJson());
    expect(now.strikeProvinces, ['Roma', 'Bergamo']);
    expect(now.stocks.single.symbol, 'RACE.MI');
  });

  test('extras settings survive a restart', () {
    final store = MemoryStore();
    final c = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
    c.read(extrasProvider.notifier).update((s) => s.copyWith(bins: const [BinRule(weekday: 3, label: 'vetro')], wikiPicture: true));
    c.dispose();
    final again = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
    addTearDown(again.dispose);
    expect(again.read(extrasProvider).bins.single.label, 'vetro');
    expect(again.read(extrasProvider).wikiPicture, isTrue);
  });

  test('calendar links: checked, kept in the secret store, merged into the agenda', () async {
    final store = MemoryStore(), secrets = MemorySecretStore();
    final c = ProviderContainer(overrides: [
      storeProvider.overrideWithValue(store),
      secretStoreProvider.overrideWithValue(secrets),
      httpClientProvider.overrideWithValue(MockClient((req) async {
        if (req.url.host == 'bad.example') return http.Response('<html></html>', 200);
        return http.Response('BEGIN:VCALENDAR\nBEGIN:VEVENT\nDTSTART:20261130T100000\nSUMMARY:Scuola\nEND:VEVENT\nEND:VCALENDAR', 200);
      })),
    ]);
    addTearDown(c.dispose);
    await c.read(icsCalendarsProvider.notifier).add('Scuola', 'webcal://cal.example/s.ics');
    expect(c.read(icsCalendarsProvider).single.name, 'Scuola');
    expect(secrets.values.values.single, 'https://cal.example/s.ics');
    expect(store.read(StoreKeys.ics).toString(), isNot(contains('cal.example')), reason: 'the link is not in the plain preferences');
    final sources = await c.read(icsAgendasProvider.future);
    final events = await sources.single.events(DateTime(2026, 11, 30), DateTime(2026, 12, 1));
    expect(events.single.title, 'Scuola');

    await c.read(icsCalendarsProvider.notifier).remove(c.read(icsCalendarsProvider).single.id);
    expect(secrets.values, isEmpty);
  });
}
