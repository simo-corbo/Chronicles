import 'package:chronicles_games/chronicles_games.dart';
import 'package:test/test.dart';

void main() {
  final day = DateTime(2026, 11, 30);

  test('word search: same day, same grid; every word is really in it', () {
    final a = WordSearch.forDay(day), b = WordSearch.forDay(day);
    expect(a.letters, b.letters);
    expect(a.words.length, greaterThanOrEqualTo(7));
    for (final w in a.words) {
      final read = [for (var i = 0; i < w.word.length; i++) a.letters[(w.row + w.dr * i) * a.size + w.col + w.dc * i]].join();
      expect(read, w.word);
    }
    expect(WordSearch.forDay(day.add(const Duration(days: 1))).letters, isNot(a.letters));
  });

  test('maze: every cell reachable, the solution walks through open walls from entrance to exit', () {
    final m = Maze.forDay(day);
    expect(m.solution.first, 0);
    expect(m.solution.last, m.width * m.height - 1);
    for (var i = 1; i < m.solution.length; i++) {
      final a = m.solution[i - 1], b = m.solution[i];
      final open = switch (b - a) {
        1 => m.right[a],
        -1 => m.right[b],
        final d when d == m.width => m.down[a],
        final d when d == -m.width => m.down[b],
        _ => false,
      };
      expect(open, isTrue);
    }
    // A perfect maze has exactly cells - 1 passages.
    expect(m.right.where((x) => x).length + m.down.where((x) => x).length, m.width * m.height - 1);
  });

  test('riddle of the day: the same for everybody, none repeats within a cycle', () {
    expect(Riddles.forDay(day).question, Riddles.forDay(day).question);
    final seen = {for (var i = 0; i < 17; i++) Riddles.forDay(DateTime(2026).add(Duration(days: i)), language: 'en').question};
    expect(seen.length, 17);
  });

  test('quiz of the day: four choices, the answer is one of them, the same for everybody', () {
    final q = Riddles.forDay(day, source: RiddleSource.quiz);
    expect(q.choices.length, 4);
    expect(q.source, 'Open Trivia DB');
    final letter = q.answer[0];
    expect(q.answer, contains(q.choices['ABCD'.indexOf(letter)]));
    expect(Riddles.forDay(day, source: RiddleSource.quiz).question, q.question);
    // Mixed: riddles and quiz on alternate days.
    final kinds = {for (var i = 0; i < 4; i++) Riddles.forDay(day.add(Duration(days: i)), source: RiddleSource.mixed).choices.isEmpty};
    expect(kinds, {true, false});
  });
}
