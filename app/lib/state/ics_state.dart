import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';
import 'accounts_state.dart';
import 'sources_state.dart';

/// A calendar added by link. The name is in the preferences; the link, which gives
/// read access to the calendar to whoever has it, is in the Keychain.
class IcsCalendar {
  const IcsCalendar({required this.id, required this.name});
  final String id;
  final String name;
}

final icsCalendarsProvider = NotifierProvider<IcsCalendarsNotifier, List<IcsCalendar>>(IcsCalendarsNotifier.new);

class IcsCalendarsNotifier extends Notifier<List<IcsCalendar>> {
  static String secretKey(String id) => 'ics.$id';

  @override
  List<IcsCalendar> build() {
    persist<List<IcsCalendar>>(ref, StoreKeys.ics, (l) => {'calendars': [for (final c in l) {'id': c.id, 'name': c.name}]}, listenSelf);
    return restore(
      ref,
      StoreKeys.ics,
      decode: (j) => [for (final c in (j['calendars'] as List? ?? const [])) IcsCalendar(id: (c as Map)['id']! as String, name: c['name']! as String)],
      fallback: () => const [],
    );
  }

  /// Checks the link (it must be a readable calendar), then saves it.
  Future<void> add(String name, String link) async {
    final url = IcsAgenda.normalise(link);
    if (!url.hasScheme || !url.scheme.startsWith('http')) throw const SourceException('ics', 'invalid link');
    final now = DateTime.now();
    await IcsAgenda(ref.read(httpClientProvider), url: url, name: name).events(now, now.add(const Duration(days: 1)));
    final id = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    await ref.read(secretStoreProvider).write(secretKey(id), url.toString());
    state = [...state, IcsCalendar(id: id, name: name)];
  }

  Future<void> remove(String id) async {
    await ref.read(secretStoreProvider).delete(secretKey(id));
    state = [for (final c in state) if (c.id != id) c];
  }

  Future<void> removeAll() async {
    for (final c in List.of(state)) {
      await remove(c.id);
    }
  }
}

/// The calendars added by link, as agenda sources.
final icsAgendasProvider = FutureProvider<List<AgendaSource>>((ref) async {
  final secrets = ref.watch(secretStoreProvider);
  final http = ref.watch(httpClientProvider);
  return [
    for (final c in ref.watch(icsCalendarsProvider))
      if (await secrets.read(IcsCalendarsNotifier.secretKey(c.id)) case final url?) IcsAgenda(http, url: Uri.parse(url), name: c.name),
  ];
});
