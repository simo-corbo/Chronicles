/// A tiny deterministic PRNG (xorshift32), independent of the SDK's `Random`, so the
/// same seed gives the same puzzle on every phone and every Dart version.
class SeededRandom {
  SeededRandom(int seed) : _state = (seed & 0xFFFFFFFF) == 0 ? 0x9E3779B9 : seed & 0xFFFFFFFF;

  /// Seeds from text with FNV-1a, e.g. `chronicles-sudoku-2026-11-29`.
  factory SeededRandom.fromString(String text) {
    var hash = 0x811C9DC5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return SeededRandom(hash);
  }

  int _state;

  int _next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    return _state = x & 0xFFFFFFFF;
  }

  /// Uniform integer in [0, max).
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max');
    return _next() % max;
  }

  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}
