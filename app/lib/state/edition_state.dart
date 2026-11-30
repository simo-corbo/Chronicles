import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';

/// The block catalogue; overridable in tests.
final catalogueProvider = Provider<BlockCatalogue>((_) => Blocks.catalogue);

/// The user's edition layout, kept on the phone. Blocks added in a later version of
/// the app join the saved layout switched off.
final editionLayoutProvider = NotifierProvider<EditionLayoutNotifier, EditionLayout>(EditionLayoutNotifier.new);

class EditionLayoutNotifier extends Notifier<EditionLayout> {
  @override
  EditionLayout build() {
    final catalogue = ref.watch(catalogueProvider);
    persist<EditionLayout>(ref, StoreKeys.layout, (l) => l.toJson(), listenSelf);
    return restore(ref, StoreKeys.layout,
        decode: (json) => EditionLayout.fromJson(json).withNewBlocks(catalogue), fallback: () => EditionLayout.defaults(catalogue));
  }

  void toggle(String blockId) => state = state.update(blockId, (s) => s.copyWith(enabled: !s.enabled));

  void setEnabled(String blockId, bool on) => state = state.update(blockId, (s) => s.copyWith(enabled: on));

  bool isEnabled(String blockId) => state.slots.any((s) => s.blockId == blockId && s.enabled);

  void move(int from, int to) => state = state.move(from, to);

  /// Longest edition allowed, in millimetres of paper.
  void setMaxLength(int mm) => state = EditionLayout(slots: state.slots, maxLengthMm: mm);
}
