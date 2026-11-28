/// A block ready to be laid out, with its renderings from the richest to the most compact.
/// [V] is whatever the renderer produces (a picture, a widget, a measured layout...):
/// the composer only needs its height.
class BlockVariants<V> {
  const BlockVariants({required this.id, required this.priority, required this.variants, this.droppable = true});

  final String id;
  final int priority;
  final bool droppable;
  final List<V> variants;
}

/// What the composer did to a block to make the edition fit.
class Reduction {
  const Reduction(this.blockId, this.level, {required this.removed});
  final String blockId;
  final int level;
  final bool removed;

  @override
  String toString() => removed ? '$blockId: removed' : '$blockId: variant $level';
}

class Composition<V> {
  const Composition(this.parts, this.reductions, this.height);

  /// Chosen variant per block, in edition order.
  final List<({String id, V variant})> parts;
  final List<Reduction> reductions;
  final int height;

  bool fits(int maxHeight) => height <= maxHeight;
}

/// Shortens the edition until it fits [maxHeight]: blocks with the highest priority are
/// reduced first, one variant at a time; droppable blocks may disappear. Port of the
/// Python `compose()`. If even the shortest form is too long, the result says so via [Composition.fits].
Composition<V> compose<V>(List<BlockVariants<V>> blocks, int maxHeight, int Function(V variant) heightOf) {
  final present = [for (final b in blocks) if (b.variants.isNotEmpty) b];
  final level = List<int>.filled(present.length, 0);
  final heights = [for (final b in present) [for (final v in b.variants) heightOf(v)]];

  int heightAt(int i) => level[i] < heights[i].length ? heights[i][level[i]] : 0;
  var total = 0;
  for (var i = 0; i < present.length; i++) {
    total += heightAt(i);
  }

  // Highest priority first; ties keep edition order (Dart's sort is not stable).
  final order = List<int>.generate(present.length, (i) => i)
    ..sort((a, b) {
      final byPriority = present[b].priority.compareTo(present[a].priority);
      return byPriority != 0 ? byPriority : a.compareTo(b);
    });

  final reductions = <Reduction>[];
  for (final i in order) {
    final limit = present[i].droppable ? present[i].variants.length : present[i].variants.length - 1;
    while (total > maxHeight && level[i] < limit) {
      total -= heightAt(i);
      level[i]++;
      total += heightAt(i);
      reductions.add(Reduction(present[i].id, level[i], removed: level[i] >= present[i].variants.length));
    }
  }

  return Composition(
    [
      for (var i = 0; i < present.length; i++)
        if (level[i] < present[i].variants.length) (id: present[i].id, variant: present[i].variants[level[i]]),
    ],
    reductions,
    total,
  );
}
