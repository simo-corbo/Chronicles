import 'package:chronicles_games/chronicles_games.dart';
import 'package:test/test.dart';

bool validSolution(List<int> g) {
  bool unit(Iterable<int> cells) => (cells.map((i) => g[i]).toSet()..remove(0)).length == 9;
  for (var k = 0; k < 9; k++) {
    if (!unit([for (var c = 0; c < 9; c++) k * 9 + c])) return false;
    if (!unit([for (var r = 0; r < 9; r++) r * 9 + k])) return false;
    final br = (k ~/ 3) * 3, bc = (k % 3) * 3;
    if (!unit([for (var r = 0; r < 3; r++) for (var c = 0; c < 3; c++) (br + r) * 9 + bc + c])) return false;
  }
  return true;
}

void main() {
  final day = DateTime(2026, 11, 29);

  test('the same day gives the same puzzle', () {
    final a = Sudoku.forDay(day), b = Sudoku.forDay(day);
    expect(a.puzzle, b.puzzle);
    expect(a.id, 'sudoku/2026-11-29/shared');
  });

  test('different days and personal salts give different puzzles', () {
    final shared = Sudoku.forDay(day);
    expect(Sudoku.forDay(day.add(const Duration(days: 1))).puzzle, isNot(shared.puzzle));
    expect(Sudoku.forDay(day, salt: 'user-42').puzzle, isNot(shared.puzzle));
  });

  test('solution is valid and consistent with the givens', () {
    final s = Sudoku.forDay(day);
    expect(validSolution(s.solution), isTrue);
    for (var i = 0; i < 81; i++) {
      if (s.puzzle[i] != 0) expect(s.puzzle[i], s.solution[i]);
    }
  });

  test('respects the difficulty, never going below the requested givens', () {
    for (final level in SudokuLevel.values) {
      final s = Sudoku.forDay(day, level: level);
      expect(s.clues, greaterThanOrEqualTo(level.clues), reason: level.name);
      expect(s.clues, lessThan(level.clues + 8), reason: level.name);
    }
  });

  test('checks a grid and lists the wrong cells', () {
    final s = Sudoku.forDay(day);
    expect(s.isSolvedBy(s.solution), isTrue);
    final wrong = List<int>.of(s.solution);
    final i = s.puzzle.indexOf(0);
    wrong[i] = wrong[i] % 9 + 1;
    expect(s.isSolvedBy(wrong), isFalse);
    expect(s.mistakes(wrong), [i]);
  });

  test('seeded random: same seed, same sequence, values in range', () {
    List<int> draw(String seed) {
      final r = SeededRandom.fromString(seed);
      return [for (var i = 0; i < 20; i++) r.nextInt(10)];
    }

    expect(draw('chronicles'), draw('chronicles'));
    expect(draw('chronicles'), isNot(draw('chronicles!')));
    expect(draw('chronicles').every((v) => v >= 0 && v < 10), isTrue);
  });

  test('only the date matters, not the time of day', () {
    final s = Sudoku.forDay(day);
    expect(s.puzzle.take(9).toList(), Sudoku.forDay(DateTime(2026, 11, 29, 23, 59)).puzzle.take(9).toList());
  });
}
