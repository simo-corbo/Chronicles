import 'package:chess/chess.dart' as c;

import 'data/chess_problems.dart';
import 'seeded_random.dart';

/// A chess problem: white to move and mate in [mateIn]. Picked by the date (and an
/// optional salt) from the problems composed by tool/chess_problems.dart.
class ChessProblem {
  const ChessProblem({required this.id, required this.fen, required this.solution, required this.mateIn});

  final String id;
  final String fen;

  /// The mating move (mate in one) or the key move (mate in two), in SAN.
  final String solution;
  final int mateIn;

  factory ChessProblem.forDay(DateTime day, {int mateIn = 2, String salt = 'shared'}) {
    final date = '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final id = 'chess/$date/$salt/$mateIn';
    final list = mateIn == 1 ? mateInOne : mateInTwo;
    final (fen, solution) = list[SeededRandom.fromString('chronicles-$id').nextInt(list.length)];
    return ChessProblem(id: id, fen: fen, solution: solution, mateIn: mateIn);
  }

  /// The 64 squares from a8 to h1, row by row: a piece letter (upper case white) or ''.
  List<String> get squares => boardOf(fen);

  static List<String> boardOf(String fen) => [
        for (final row in fen.split(' ').first.split('/'))
          for (final ch in row.split('')) ...(int.tryParse(ch) == null ? [ch] : List.filled(int.parse(ch), '')),
      ];
}

/// The outcome of a move on the phone.
enum ChessAnswer { illegal, wrong, reply, solved }

/// Solving a problem move by move: the right first move gets black's reply, the mate
/// solves it. Any mating move counts, not only the composed one.
class ChessPlay {
  ChessPlay(this.problem) : _game = c.Chess.fromFEN(problem.fen);

  final ChessProblem problem;
  final c.Chess _game;
  var _stage = 0;

  /// Black's reply after a correct key move, as from and to squares.
  (String, String)? lastReply;

  String get fen => _game.fen;
  List<String> get squares => ChessProblem.boardOf(_game.fen);
  bool get solved => _solved;
  var _solved = false;

  /// Squares a piece on [from] can move to.
  List<String> targets(String from) => [
        for (final m in _game.generate_moves({'square': from})) m.toAlgebraic,
      ];

  ChessAnswer move(String from, String to) {
    if (_solved) return ChessAnswer.solved;
    final legal = _game.generate_moves({'square': from}).where((m) => m.toAlgebraic == to).toList();
    if (legal.isEmpty) return ChessAnswer.illegal;
    // Promotions become queens.
    final move = legal.firstWhere((m) => m.promotion == null || m.promotion == c.PieceType.QUEEN, orElse: () => legal.first);
    final san = _game.move_to_san(move);
    _game.move(san);
    if (_game.in_checkmate) {
      _solved = true;
      return ChessAnswer.solved;
    }
    if (problem.mateIn == 2 && _stage == 0 && _plain(san) == _plain(problem.solution)) {
      _stage = 1;
      // Black defends: the first reply after which a mate still exists (all do).
      final reply = _game.generate_moves().first;
      lastReply = (reply.fromAlgebraic, reply.toAlgebraic);
      _game.move(_game.move_to_san(reply));
      return ChessAnswer.reply;
    }
    _game.undo_move();
    return ChessAnswer.wrong;
  }

  static String _plain(String san) => san.replaceAll(RegExp(r'[+#]'), '');
}
