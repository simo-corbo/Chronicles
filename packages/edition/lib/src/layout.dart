import 'catalogue.dart';

/// One row of the "Edizione" screen: a block, whether it is on, and its own settings.
class BlockSlot {
  const BlockSlot({required this.blockId, this.enabled = true, this.settings = const {}});

  final String blockId;
  final bool enabled;

  /// Block-specific settings (cities, feeds, max items...), owned by the block's module.
  final Map<String, Object?> settings;

  BlockSlot copyWith({bool? enabled, Map<String, Object?>? settings}) =>
      BlockSlot(blockId: blockId, enabled: enabled ?? this.enabled, settings: settings ?? this.settings);

  Map<String, Object?> toJson() => {'block': blockId, 'enabled': enabled, 'settings': settings};

  factory BlockSlot.fromJson(Map<String, Object?> json) => BlockSlot(
        blockId: json['block']! as String,
        enabled: json['enabled'] as bool? ?? true,
        settings: Map<String, Object?>.from(json['settings'] as Map? ?? const {}),
      );
}

/// The user's edition: which blocks, in which order, and how long it may be.
class EditionLayout {
  const EditionLayout({required this.slots, this.maxLengthMm = 350});

  /// Default layout from the catalogue. Masthead first and footer last are fixed.
  factory EditionLayout.defaults(BlockCatalogue catalogue) => EditionLayout(slots: [
        for (final d in catalogue.all) BlockSlot(blockId: d.id, enabled: d.enabledByDefault && d.isAvailable),
      ]);

  final List<BlockSlot> slots;
  final int maxLengthMm;

  /// Blocks that will actually be printed, in order. Unknown or coming-soon blocks
  /// (e.g. from a layout saved by a newer app version) are skipped, never crash.
  List<BlockSlot> printable(BlockCatalogue catalogue) =>
      [for (final s in slots) if (s.enabled && (catalogue[s.blockId]?.isAvailable ?? false)) s];

  /// Moves the slot at [from] so that it ends up at index [to].
  EditionLayout move(int from, int to) {
    final list = List<BlockSlot>.of(slots);
    list.insert(to, list.removeAt(from));
    return EditionLayout(slots: list, maxLengthMm: maxLengthMm);
  }

  EditionLayout update(String blockId, BlockSlot Function(BlockSlot) change) => EditionLayout(
        slots: [for (final s in slots) s.blockId == blockId ? change(s) : s],
        maxLengthMm: maxLengthMm,
      );

  /// Adds blocks introduced by a newer catalogue to an older saved layout.
  EditionLayout withNewBlocks(BlockCatalogue catalogue) {
    final known = {for (final s in slots) s.blockId};
    final added = [
      for (final d in catalogue.all)
        if (!known.contains(d.id)) BlockSlot(blockId: d.id, enabled: false),
    ];
    return added.isEmpty ? this : EditionLayout(slots: [...slots, ...added], maxLengthMm: maxLengthMm);
  }

  Map<String, Object?> toJson() => {'version': 1, 'maxLengthMm': maxLengthMm, 'slots': [for (final s in slots) s.toJson()]};

  factory EditionLayout.fromJson(Map<String, Object?> json) => EditionLayout(
        maxLengthMm: json['maxLengthMm'] as int? ?? 350,
        slots: [for (final s in json['slots']! as List<Object?>) BlockSlot.fromJson(Map<String, Object?>.from(s! as Map))],
      );
}
