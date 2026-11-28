import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The block catalogue; overridable in tests.
final catalogueProvider = Provider<BlockCatalogue>((_) => Blocks.catalogue);

/// The user's edition layout. Kept in memory for now; persistence plugs in here
/// (a repository behind this notifier) without touching the screens.
final editionLayoutProvider = NotifierProvider<EditionLayoutNotifier, EditionLayout>(EditionLayoutNotifier.new);

class EditionLayoutNotifier extends Notifier<EditionLayout> {
  @override
  EditionLayout build() => EditionLayout.defaults(ref.watch(catalogueProvider));

  void toggle(String blockId) => state = state.update(blockId, (s) => s.copyWith(enabled: !s.enabled));

  void move(int from, int to) => state = state.move(from, to);
}
