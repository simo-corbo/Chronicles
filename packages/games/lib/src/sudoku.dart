import 'seeded_random.dart';

/// Difficulty as number of givens; fewer givens = harder.
enum SudokuLevel {
  easy(38),
  medium(32),
  hard(28);

  const SudokuLevel(this.clues);
  final int clues;
}

class Sudoku {
  const Sudoku({required this.id, required this.puzzle, required this.solution, required this.level});

  /// Stable id printed in the game's QR, e.g. `sudoku/2026-11-29/shared`.
  final String id;

  /// 81 cells row by row, 0 = empty.
  final List<int> puzzle;
  final List<int> solution;
  final SudokuLevel level;

  int get clues => puzzle.where((v) => v != 0).length;

  /// Same day + same salt = same puzzle on every phone. Use the user's id as salt
  /// for a personal puzzle, `shared` for the one everybody gets.
  factory Sudoku.forDay(DateTime day, {SudokuLevel level = SudokuLevel.medium, String salt = 'shared'}) {
    final date = '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final id = 'sudoku/$date/$salt';
    final rng = SeededRandom.fromString('chronicles-$id-${level.name}');
    final (_, solution) = _solve(List<int>.filled(81, 0), rng: rng, limit: 1);
    final puzzle = List<int>.of(solution!);
    final cells = List<int>.generate(81, (i) => i);
    rng.shuffle(cells);
    for (final i in cells) {
      if (puzzle.where((v) => v != 0).length <= level.clues) break;
      final keep = puzzle[i];
      puzzle[i] = 0;
      if (_solve(List<int>.of(puzzle), limit: 2).$1 != 1) puzzle[i] = keep; // removing it would allow two solutions
    }
    return Sudoku(id: id, puzzle: List.unmodifiable(puzzle), solution: List.unmodifiable(solution), level: level);
  }

  /// True if [grid] is a complete, valid solution that respects the givens.
  bool isSolvedBy(List<int> grid) {
    if (grid.length != 81) return false;
    for (var i = 0; i < 81; i++) {
      if (grid[i] != solution[i]) return false;
    }
    return true;
  }

  /// Indices of filled cells that disagree with the solution (for manual correction after a photo).
  List<int> mistakes(List<int> grid) => [
        for (var i = 0; i < 81; i++)
          if (grid[i] != 0 && grid[i] != solution[i]) i,
      ];
}

int _box(int r, int c) => (r ~/ 3) * 3 + c ~/ 3;

List<int> _candidates(List<int> grid, int i) {
  final r = i ~/ 9, c = i % 9;
  final used = List<bool>.filled(10, false);
  for (var k = 0; k < 81; k++) {
    final v = grid[k];
    if (v == 0) continue;
    final rr = k ~/ 9, cc = k % 9;
    if (rr == r || cc == c || _box(rr, cc) == _box(r, c)) used[v] = true;
  }
  return [for (var d = 1; d <= 9; d++) if (!used[d]) d];
}

/// Counts solutions up to [limit]; with [rng] fills cells in random order.
/// Picks the cell with the fewest candidates first (MRV), which keeps it fast.
(int, List<int>?) _solve(List<int> grid, {SeededRandom? rng, int limit = 2}) {
  int? best;
  List<int>? bestCandidates;
  for (var i = 0; i < 81; i++) {
    if (grid[i] != 0) continue;
    final cands = _candidates(grid, i);
    if (bestCandidates == null || cands.length < bestCandidates.length) {
      best = i;
      bestCandidates = cands;
      if (cands.length <= 1) break;
    }
  }
  if (best == null) return (1, List<int>.of(grid));
  rng?.shuffle(bestCandidates!);
  var count = 0;
  List<int>? first;
  for (final d in bestCandidates!) {
    grid[best] = d;
    final (n, sol) = _solve(grid, rng: rng, limit: limit - count);
    if (n > 0 && first == null) first = sol;
    count += n;
    if (count >= limit) break;
  }
  grid[best] = 0;
  return (count, first);
}
