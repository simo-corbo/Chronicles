import 'package:chronicles_games/chronicles_games.dart';
import 'package:test/test.dart';

void main() {
  test('a line is narrowed to what all its arrangements agree on', () {
    expect(solveLine([5], List.filled(5, -1)), [1, 1, 1, 1, 1]);
    expect(solveLine([3], List.filled(5, -1)), [-1, -1, 1, -1, -1], reason: 'the middle is filled however it lies');
    expect(solveLine([], List.filled(3, -1)), [0, 0, 0]);
    expect(solveLine([2, 2], List.filled(5, -1)), [1, 1, 0, 1, 1]);
    expect(solveLine([1], [1, 1, -1]), isNull, reason: 'two filled cells cannot be a run of one');
    expect(solveLine([1, 1], [-1, -1, -1, 0, -1]), [-1, -1, -1, 0, -1], reason: 'three ways to lay it: nothing is certain');
    expect(solveLine([1, 1], [-1, -1, 0, 0, -1]), [-1, -1, 0, 0, 1], reason: 'the second run can only be last');
  });

  test('runs of a line', () {
    expect(runsOf([true, true, false, true, false, false, true]), [2, 1, 1]);
    expect(runsOf([false, false]), isEmpty);
  });

  for (final size in NonogramSize.values) {
    test('a ${size.name} nonogram for every day: solvable by lines, so unique, and the same on every phone', () {
      for (var d = 1; d <= 12; d++) {
        final day = DateTime(2026, 12, d);
        final n = Nonogram.forDay(day, width: size.width, height: size.height);
        expect(n.solution, hasLength(size.width * size.height));
        expect(solveByLines(n.rows, n.columns), n.solution);
        for (var r = 0; r < n.height; r++) {
          expect(runsOf(n.solution.sublist(r * n.width, (r + 1) * n.width)), n.rows[r]);
        }
        expect(n.rows.every((r) => r.isNotEmpty) && n.columns.every((c) => c.isNotEmpty), isTrue, reason: 'no blank line');
        expect(Nonogram.forDay(day, width: size.width, height: size.height).solution, n.solution);
        expect(n.isSolvedBy(n.solution), isTrue);
      }
    });
  }

  test('the picture is not trivially full or empty', () {
    final n = Nonogram.forDay(DateTime(2026, 12, 17), width: 15, height: 15);
    final filled = n.solution.where((c) => c).length;
    expect(filled, inInclusiveRange(15 * 15 ~/ 4, 15 * 15 * 3 ~/ 4));
  });
}
