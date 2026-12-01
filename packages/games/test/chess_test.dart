import 'package:chess/chess.dart' as c;
import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_games/src/data/chess_problems.dart';
import 'package:test/test.dart';

bool _mates(c.Chess g, String san) {
  g.move(san);
  final mate = g.in_checkmate;
  g.undo_move();
  return mate;
}

void main() {
  test('every mate in one has exactly one mating move', () {
    for (final (fen, solution) in mateInOne) {
      final g = c.Chess.fromFEN(fen);
      final mates = [for (final m in g.moves()) if (_mates(g, m as String)) m];
      expect(mates, [solution], reason: fen);
    }
  });

  test('every mate in two: the key leaves black no defence, and no mate in one', () {
    for (final (fen, key) in mateInTwo) {
      final g = c.Chess.fromFEN(fen);
      expect(g.moves().where((m) => _mates(g, m as String)), isEmpty, reason: fen);
      expect(g.move(key), isTrue, reason: fen);
      for (final reply in g.moves()) {
        g.move(reply);
        expect(g.moves().any((w) => _mates(g, w as String)), isTrue, reason: '$fen $key $reply');
        g.undo_move();
      }
    }
  });

  test('the same problem for everybody on a day; boards parse', () {
    final day = DateTime(2026, 12, 1);
    expect(ChessProblem.forDay(day).fen, ChessProblem.forDay(day).fen);
    expect(ChessProblem.forDay(day).squares, hasLength(64));
  });

  test('play: a wrong move is taken back, the solution solves', () {
    final problem = ChessProblem.forDay(DateTime(2026, 12, 1), mateIn: 1);
    final play = ChessPlay(problem);
    final g = c.Chess.fromFEN(problem.fen);
    final mating = g.generate_moves().firstWhere((m) => _mates(g, g.move_to_san(m)));
    final other = g.generate_moves().firstWhere((m) => !_mates(g, g.move_to_san(m)));
    expect(play.move(other.fromAlgebraic, other.toAlgebraic), ChessAnswer.wrong);
    expect(play.fen, problem.fen);
    expect(play.move(mating.fromAlgebraic, mating.toAlgebraic), ChessAnswer.solved);
  });
}
