import 'dart:math' as math;

import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/settings_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/extras_state.dart';
import '../../state/games_state.dart';
import '../../state/print_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_view.dart' show MazeView, NonogramGeometry, NonogramView;
import '../print/print_theatre.dart';
import '../settings/pickers.dart' show Tag;
import 'chess_board.dart';

/// The games, all of equal rank.
const gameIds = ['sudoku', 'wordsearch', 'maze', 'chess', 'nonogram', 'riddle'];

String gameTitle(AppLocalizations l, String id) => switch (id) {
      'sudoku' => 'Sudoku',
      'wordsearch' => l.gameWordSearch,
      'maze' => l.gameMaze,
      'chess' => l.gameChess,
      'nonogram' => l.gameNonogram,
      _ => l.blockRiddle,
    };

/// Ink on paper, whatever the app's theme: games look printed.
const _ink = Color(0xFF17150F), _sheet = Color(0xFFFBFAF6), _soft = Color(0xFF5E5A51), _red = Color(0xFFC8321C), _rule = Color(0xFFD8D3C7);

/// One game, to solve on the phone as on paper; its options and its print on top.
class GamePage extends ConsumerWidget {
  const GamePage({super.key, required this.game});
  final String game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final Widget body = switch (game) {
      'sudoku' => _SudokuPlay(sudoku: ref.watch(dailySudokuProvider)),
      'wordsearch' => _WordSearchPlay(puzzle: ref.watch(dailyWordSearchProvider)),
      'maze' => _MazePlay(maze: ref.watch(dailyMazeProvider)),
      'chess' => _ChessPlayView(problem: ref.watch(dailyChessProvider)),
      'nonogram' => _NonogramPlay(nonogram: ref.watch(dailyNonogramProvider)),
      _ => const _RiddleView(),
    };
    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: 52,
            child: Row(children: [
              IconButton(onPressed: () => Navigator.of(context).pop(), tooltip: MaterialLocalizations.of(context).backButtonTooltip, icon: Icon(Icons.arrow_back_rounded, color: p.ink)),
              Expanded(child: Text(gameTitle(l, game), style: TextStyles.title(p, size: 22))),
              IconButton(
                key: const ValueKey('game-options'),
                tooltip: l.options,
                onPressed: () => showSheet<void>(context, GameOptionsSheet(game: game)),
                icon: Icon(Icons.tune_rounded, color: p.ink),
              ),
              IconButton(
                tooltip: l.print,
                onPressed: () => printWithTheatre(context, ref, renderedSingleGameProvider(game)),
                icon: Icon(Icons.print_rounded, color: p.crimson),
              ),
              const SizedBox(width: 6),
            ]),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(padding: const EdgeInsets.fromLTRB(18, 6, 18, 18), child: body),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// A status line under the game, and its commands.
class _Footer extends StatelessWidget {
  const _Footer({required this.message, this.solved = false, this.actions = const []});
  final String message;
  final bool solved;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 12),
      Text(message, textAlign: TextAlign.center, style: solved ? TextStyles.headline(p, size: 30, color: p.crimson) : TextStyles.italic(p, size: 15, color: p.inkSoft)),
      const SizedBox(height: 12),
      Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: actions),
    ]);
  }
}

// ---------------------------------------------------------------------------------
// Sudoku

class _SudokuPlay extends ConsumerStatefulWidget {
  const _SudokuPlay({required this.sudoku});
  final Sudoku sudoku;

  @override
  ConsumerState<_SudokuPlay> createState() => _SudokuPlayState();
}

class _SudokuPlayState extends ConsumerState<_SudokuPlay> {
  int? _selected;
  var _checked = false;

  List<int> get _grid {
    final saved = ref.watch(gamePlayProvider)[widget.sudoku.id];
    return saved is List && saved.length == 81 ? [for (final v in saved) (v as num).toInt()] : List.of(widget.sudoku.puzzle);
  }

  void _write(int digit) {
    final i = _selected;
    if (i == null || widget.sudoku.puzzle[i] != 0) return;
    HapticFeedback.selectionClick();
    final grid = _grid..[i] = digit;
    ref.read(gamePlayProvider.notifier).save(widget.sudoku.id, grid);
    setState(() => _checked = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final grid = _grid;
    final solved = widget.sudoku.isSolvedBy(grid);
    final wrong = _checked ? widget.sudoku.mistakes(grid).toSet() : const <int>{};
    final selectedDigit = _selected == null ? 0 : grid[_selected!];
    return Column(children: [
      AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(color: _sheet, border: Border.all(color: _ink, width: 2.5)),
          child: Column(children: [
            for (var r = 0; r < 9; r++)
              Expanded(
                child: Row(children: [
                  for (var c = 0; c < 9; c++)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('sudoku-${r * 9 + c}'),
                        onTap: () => setState(() => _selected = r * 9 + c),
                        child: LayoutBuilder(builder: (context, box) {
                          final i = r * 9 + c, given = widget.sudoku.puzzle[i] != 0, v = grid[i];
                          final related = _selected != null && (_selected! ~/ 9 == r || _selected! % 9 == c || (_selected! ~/ 27 == r ~/ 3 && (_selected! % 9) ~/ 3 == c ~/ 3));
                          return Container(
                            decoration: BoxDecoration(
                              color: i == _selected
                                  ? const Color(0xFFF2D7CF)
                                  : (v != 0 && v == selectedDigit ? const Color(0xFFEDE6D6) : (related ? const Color(0xFFF5F1E8) : _sheet)),
                              border: Border(
                                right: c == 8 ? BorderSide.none : BorderSide(color: _ink, width: c % 3 == 2 ? 2 : 0.6),
                                bottom: r == 8 ? BorderSide.none : BorderSide(color: _ink, width: r % 3 == 2 ? 2 : 0.6),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: v == 0
                                ? null
                                : Text(
                                    '$v',
                                    style: TextStyle(
                                      fontFamily: Fonts.text,
                                      fontSize: box.maxHeight * 0.62,
                                      height: 1,
                                      fontWeight: given ? FontWeight.w700 : FontWeight.w400,
                                      color: wrong.contains(i) ? _red : (given ? _ink : const Color(0xFF2B4C8C)),
                                    ),
                                  ),
                          );
                        }),
                      ),
                    ),
                ]),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      // The digits, and the eraser.
      Row(children: [
        for (var d = 1; d <= 9; d++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _Key(label: '$d', onTap: solved ? null : () => _write(d)),
            ),
          ),
        Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: _Key(label: '⌫', onTap: solved ? null : () => _write(0)))),
      ]),
      _Footer(
        solved: solved,
        message: solved ? l.solved : (_checked ? (wrong.isEmpty ? l.allCorrect : l.mistakesCount(wrong.length)) : ''),
        actions: [
          if (!solved) OutlinedButton(onPressed: () => setState(() => _checked = true), child: Text(l.check)),
          TextButton(
            onPressed: () {
              ref.read(gamePlayProvider.notifier).clear(widget.sudoku.id);
              setState(() => _checked = false);
            },
            child: Text(l.restart),
          ),
        ],
      ),
    ]);
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Material(
      color: p.tint,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(height: 48, child: Center(child: Text(label, style: TextStyles.title(p, size: 21)))),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------
// Word search

class _WordSearchPlay extends ConsumerStatefulWidget {
  const _WordSearchPlay({required this.puzzle});
  final WordSearch puzzle;

  @override
  ConsumerState<_WordSearchPlay> createState() => _WordSearchPlayState();
}

class _WordSearchPlayState extends ConsumerState<_WordSearchPlay> {
  (int, int)? _from, _to;

  Set<String> get _found => {for (final w in (ref.watch(gamePlayProvider)[widget.puzzle.id] as List? ?? const [])) w as String};

  (int, int) _cell(Offset local, double side) {
    final n = widget.puzzle.size, cell = side / n;
    return ((local.dy / cell).floor().clamp(0, n - 1), (local.dx / cell).floor().clamp(0, n - 1));
  }

  /// The cells from the start to the finger, when they are on a line.
  List<(int, int)> _line() {
    final a = _from, b = _to;
    if (a == null || b == null) return const [];
    final dr = b.$1 - a.$1, dc = b.$2 - a.$2;
    if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) return [a];
    final steps = math.max(dr.abs(), dc.abs());
    return [for (var i = 0; i <= steps; i++) (a.$1 + (steps == 0 ? 0 : dr ~/ steps) * i, a.$2 + (steps == 0 ? 0 : dc ~/ steps) * i)];
  }

  void _end() {
    final cells = _line();
    final word = cells.map((c) => widget.puzzle.letters[c.$1 * widget.puzzle.size + c.$2]).join();
    final found = _found;
    for (final w in widget.puzzle.words) {
      if (!found.contains(w.word) && (w.word == word || w.word == word.split('').reversed.join())) {
        HapticFeedback.mediumImpact();
        ref.read(gamePlayProvider.notifier).save(widget.puzzle.id, [...found, w.word]);
        break;
      }
    }
    setState(() => _from = _to = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final found = _found;
    final solved = found.length == widget.puzzle.words.length;
    return Column(children: [
      Text('${l.optTheme}: ${widget.puzzle.theme}', style: TextStyles.kicker(ChroniclesTheme.of(context), size: 11)),
      const SizedBox(height: 8),
      AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(builder: (context, box) {
          final side = box.maxWidth;
          return GestureDetector(
            onPanStart: (d) => setState(() => _from = _to = _cell(d.localPosition, side)),
            onPanUpdate: (d) => setState(() => _to = _cell(d.localPosition, side)),
            onPanEnd: (_) => _end(),
            child: CustomPaint(
              size: Size.square(side),
              painter: _WordSearchPainter(widget.puzzle, [for (final w in widget.puzzle.words) if (found.contains(w.word)) w], _line()),
            ),
          );
        }),
      ),
      const SizedBox(height: 14),
      Wrap(spacing: 14, runSpacing: 6, alignment: WrapAlignment.center, children: [
        for (final w in widget.puzzle.words)
          Text(
            w.word,
            style: TextStyle(
              fontFamily: Fonts.ui,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: found.contains(w.word) ? ChroniclesTheme.of(context).inkSoft : ChroniclesTheme.of(context).ink,
              decoration: found.contains(w.word) ? TextDecoration.lineThrough : null,
              decorationColor: _red,
              decorationThickness: 2,
            ),
          ),
      ]),
      _Footer(
        solved: solved,
        message: solved ? l.solved : (found.isEmpty ? l.wordSearchPlayHint : l.wordsFound(found.length, widget.puzzle.words.length)),
        actions: [if (found.isNotEmpty) TextButton(onPressed: () => ref.read(gamePlayProvider.notifier).clear(widget.puzzle.id), child: Text(l.restart))],
      ),
    ]);
  }
}

class _WordSearchPainter extends CustomPainter {
  _WordSearchPainter(this.puzzle, this.found, this.selection);
  final WordSearch puzzle;
  final List<PlacedWord> found;
  final List<(int, int)> selection;

  @override
  void paint(Canvas canvas, Size size) {
    final n = puzzle.size, cell = size.width / n;
    canvas.drawRect(Offset.zero & size, Paint()..color = _sheet);
    Offset center(int r, int c) => Offset((c + 0.5) * cell, (r + 0.5) * cell);
    void capsule((int, int) a, (int, int) b, Color color) => canvas.drawLine(
          center(a.$1, a.$2),
          center(b.$1, b.$2),
          Paint()
            ..color = color
            ..strokeWidth = cell * 0.78
            ..strokeCap = StrokeCap.round,
        );
    for (final w in found) {
      capsule((w.row, w.col), (w.row + w.dr * (w.word.length - 1), w.col + w.dc * (w.word.length - 1)), const Color(0x33C8321C));
    }
    if (selection.isNotEmpty) capsule(selection.first, selection.last, const Color(0x552B4C8C));
    for (var i = 0; i < puzzle.letters.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: puzzle.letters[i], style: TextStyle(fontFamily: Fonts.ui, fontSize: cell * 0.56, fontWeight: FontWeight.w700, color: _ink)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center(i ~/ n, i % n) - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_WordSearchPainter old) => true;
}

// ---------------------------------------------------------------------------------
// Nonogram

/// Tap a cell: filled, then crossed, then empty again. Solved when the filled cells
/// draw the picture.
class _NonogramPlay extends ConsumerWidget {
  const _NonogramPlay({required this.nonogram});
  final Nonogram nonogram;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final n = nonogram;
    final saved = ref.watch(gamePlayProvider)[n.id];
    final marks = saved is List && saved.length == n.width * n.height ? [for (final v in saved) (v as num).toInt()] : List<int>.filled(n.width * n.height, 0);
    final solved = n.isSolvedBy([for (final m in marks) m == 1]);
    return Column(children: [
      Expanded(
        child: Center(
          child: Container(
            color: _sheet,
            padding: const EdgeInsets.all(8),
            child: AspectRatio(
              aspectRatio: NonogramGeometry.aspect(n),
              child: LayoutBuilder(builder: (context, box) {
                final g = NonogramGeometry(n, box.biggest);
                return GestureDetector(
                  key: const ValueKey('nonogram-grid'),
                  onTapUp: solved
                      ? null
                      : (d) {
                          final i = g.cellAt(d.localPosition);
                          if (i == null) return;
                          HapticFeedback.selectionClick();
                          ref.read(gamePlayProvider.notifier).save(n.id, [for (final (k, m) in marks.indexed) k == i ? (m + 1) % 3 : m]);
                        },
                  child: NonogramView(nonogram: n, marks: marks),
                );
              }),
            ),
          ),
        ),
      ),
      _Footer(
        solved: solved,
        message: solved ? l.solved : l.nonogramPlayHint,
        actions: [if (marks.any((m) => m != 0)) TextButton(onPressed: () => ref.read(gamePlayProvider.notifier).clear(n.id), child: Text(l.restart))],
      ),
    ]);
  }
}

// Maze

class _MazePlay extends ConsumerStatefulWidget {
  const _MazePlay({required this.maze});
  final Maze maze;

  @override
  ConsumerState<_MazePlay> createState() => _MazePlayState();
}

class _MazePlayState extends ConsumerState<_MazePlay> {
  List<int> get _path {
    final saved = ref.watch(gamePlayProvider)[widget.maze.id];
    return saved is List && saved.isNotEmpty ? [for (final v in saved) (v as num).toInt()] : const [0];
  }

  bool _open(int a, int b) {
    final m = widget.maze, w = m.width;
    if (b == a + 1 && a % w < w - 1) return m.right[a];
    if (b == a - 1 && a % w > 0) return m.right[b];
    if (b == a + w) return b < m.width * m.height && m.down[a];
    if (b == a - w) return b >= 0 && m.down[b];
    return false;
  }

  void _drag(Offset local, Size size) {
    final m = widget.maze;
    final cell = size.width / m.width;
    final c = (local.dx / cell).floor(), r = (local.dy / cell).floor();
    if (c < 0 || r < 0 || c >= m.width || r >= m.height) return;
    final to = r * m.width + c;
    final path = List.of(_path);
    if (to == path.last) return;
    final back = path.indexOf(to);
    if (back >= 0) {
      path.removeRange(back + 1, path.length);
    } else if (_open(path.last, to)) {
      path.add(to);
      HapticFeedback.selectionClick();
    } else {
      return;
    }
    ref.read(gamePlayProvider.notifier).save(m.id, path);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = widget.maze, path = _path;
    final solved = path.last == m.width * m.height - 1;
    return Column(children: [
      Expanded(
        child: Center(
          child: AspectRatio(
            aspectRatio: m.width / m.height,
            child: LayoutBuilder(builder: (context, box) {
              final size = Size(box.maxWidth, box.maxHeight);
              return GestureDetector(
                onPanStart: (d) => _drag(d.localPosition, size),
                onPanUpdate: (d) => _drag(d.localPosition, size),
                child: Stack(children: [
                  Positioned.fill(child: Container(color: _sheet, padding: EdgeInsets.zero, child: MazeView(maze: m))),
                  Positioned.fill(child: CustomPaint(painter: _PathPainter(m, path))),
                ]),
              );
            }),
          ),
        ),
      ),
      _Footer(
        solved: solved,
        message: solved ? l.solved : l.mazePlayHint,
        actions: [if (path.length > 1) TextButton(onPressed: () => ref.read(gamePlayProvider.notifier).clear(m.id), child: Text(l.restart))],
      ),
    ]);
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.maze, this.path);
  final Maze maze;
  final List<int> path;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / maze.width;
    Offset at(int i) => Offset((i % maze.width + 0.5) * cell, (i ~/ maze.width + 0.5) * cell);
    final line = Path()..moveTo(at(path.first).dx, at(path.first).dy);
    for (final i in path.skip(1)) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(3, cell * 0.36)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = _red,
      )
      ..drawCircle(at(path.last), math.max(4, cell * 0.3), Paint()..color = _red);
  }

  @override
  bool shouldRepaint(_PathPainter old) => true;
}

// ---------------------------------------------------------------------------------
// Chess

class _ChessPlayView extends ConsumerStatefulWidget {
  const _ChessPlayView({required this.problem});
  final ChessProblem problem;

  @override
  ConsumerState<_ChessPlayView> createState() => _ChessPlayViewState();
}

class _ChessPlayViewState extends ConsumerState<_ChessPlayView> {
  late ChessPlay _play = ChessPlay(widget.problem);
  int? _selected;
  Set<int> _targets = const {};
  Set<int> _marks = const {};
  String? _message;

  @override
  void didUpdateWidget(_ChessPlayView old) {
    super.didUpdateWidget(old);
    if (old.problem.id != widget.problem.id) _reset();
  }

  void _reset() => setState(() {
        _play = ChessPlay(widget.problem);
        _selected = null;
        _targets = const {};
        _marks = const {};
        _message = null;
        ref.read(gamePlayProvider.notifier).clear(widget.problem.id);
      });

  void _tap(int i) {
    final l = AppLocalizations.of(context);
    final square = ChessBoardView.name(i);
    final piece = _play.squares[i];
    if (_selected != null && _targets.contains(i)) {
      final answer = _play.move(ChessBoardView.name(_selected!), square);
      setState(() {
        _selected = null;
        _targets = const {};
        switch (answer) {
          case ChessAnswer.solved:
            HapticFeedback.heavyImpact();
            ref.read(gamePlayProvider.notifier).save(widget.problem.id, true);
            _message = null;
          case ChessAnswer.reply:
            final (from, to) = _play.lastReply!;
            _marks = {ChessBoardView.index(from), ChessBoardView.index(to)};
            _message = l.chessReply;
          case ChessAnswer.wrong:
            HapticFeedback.lightImpact();
            _message = l.chessWrong;
          case ChessAnswer.illegal:
            break;
        }
      });
      return;
    }
    // Select a white piece.
    if (piece.isNotEmpty && piece == piece.toUpperCase()) {
      setState(() {
        _selected = i;
        _targets = {for (final t in _play.targets(square)) ChessBoardView.index(t)};
      });
    } else {
      setState(() {
        _selected = null;
        _targets = const {};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final solved = _play.solved || ref.watch(gamePlayProvider)[widget.problem.id] == true;
    return Column(children: [
      Text(widget.problem.mateIn == 1 ? l.mateIn1 : l.mateIn2, style: TextStyles.kicker(ChroniclesTheme.of(context), size: 11)),
      const SizedBox(height: 8),
      ChessBoardView(squares: _play.squares, selected: _selected, targets: _targets, marks: _marks, coordinates: true, onTap: solved ? null : _tap),
      _Footer(
        solved: solved,
        message: solved ? l.solved : (_message ?? l.chessYourMove),
        actions: [TextButton(onPressed: _reset, child: Text(l.restart))],
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------------
// Riddle

class _RiddleView extends ConsumerStatefulWidget {
  const _RiddleView();

  @override
  ConsumerState<_RiddleView> createState() => _RiddleViewState();
}

class _RiddleViewState extends ConsumerState<_RiddleView> {
  var _revealed = false;
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final riddle = Riddles.forDay(
      ref.watch(todayProvider),
      language: ref.watch(editionSettingsProvider).receiptLanguage,
      source: RiddleSource.values.byName(const {'riddles', 'quiz', 'mixed'}.contains(extras.riddleSource) ? extras.riddleSource : 'mixed'),
    );
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        color: _ink,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.blockRiddle.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: _red)),
          const SizedBox(height: 12),
          Text(riddle.question, style: TextStyles.title(p, size: 26, color: _sheet)),
          if (riddle.choices.isNotEmpty) ...[
            const SizedBox(height: 18),
            for (final c in riddle.choices)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _sheet,
                    backgroundColor: _picked == c ? (c == riddle.answer ? const Color(0xFF2F6B4A) : _red) : null,
                    side: const BorderSide(color: Color(0x80FBFAF6)),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: _picked == null ? () => setState(() => _picked = c) : null,
                  child: Text(c),
                ),
              ),
          ],
          if (_revealed || (_picked != null)) ...[
            const SizedBox(height: 14),
            Container(height: 1, color: const Color(0x55FBFAF6)),
            const SizedBox(height: 10),
            Text(riddle.answer, style: TextStyles.italic(p, size: 19, color: _sheet)),
          ],
        ]),
      ),
      _Footer(
        message: l.riddleTomorrow,
        actions: [if (!_revealed && _picked == null) TextButton(onPressed: () => setState(() => _revealed = true), child: Text(l.riddleReveal))],
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------------
// Options

/// The options of one game; they apply to the phone and to the paper alike.
class GameOptionsSheet extends ConsumerWidget {
  const GameOptionsSheet({super.key, required this.game});
  final String game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final x = ref.watch(extrasProvider);
    void set(ExtrasSettings Function(ExtrasSettings) f) => ref.read(extrasProvider.notifier).update(f);
    Widget group(String title, List<(Object, String)> choices, Object selected, void Function(Object) pick) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: p.inkSoft)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (value, label) in choices) Tag(label: label, selected: value == selected, onTap: () => pick(value)),
            ]),
          ]),
        );
    final shared = ref.watch(sharedGameProvider);
    final language = ref.watch(editionSettingsProvider).receiptLanguage;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      children: [
        Text('${gameTitle(l, game)} · ${l.options}', style: TextStyles.headline(p, size: 28)),
        const SizedBox(height: 18),
        ...switch (game) {
          'sudoku' => [
              group(l.sudokuDifficulty, [('easy', l.levelEasy), ('medium', l.levelMedium), ('hard', l.levelHard)], x.sudokuLevel, (v) => set((e) => e.copyWith(sudokuLevel: v as String))),
            ],
          'wordsearch' => [
              group(l.optTheme, [('random', l.optRandom), for (final t in WordSearch.themes(language)) (t, t)], x.wordTheme, (v) => set((e) => e.copyWith(wordTheme: v as String))),
              group(l.optGrid, [for (final n in const [10, 12, 14]) (n, '$n × $n')], x.wordSize, (v) => set((e) => e.copyWith(wordSize: v as int))),
              group(l.optWords, [for (final n in const [6, 9, 12]) (n, '$n')], x.wordCount, (v) => set((e) => e.copyWith(wordCount: v as int))),
              group(l.optDirections, [('simple', l.dirSimple), ('forward', l.dirForward), ('all', l.dirAll)], x.wordDirections, (v) => set((e) => e.copyWith(wordDirections: v as String))),
            ],
          'maze' => [
              group(l.optSize, [('small', l.sizeSmall), ('medium', l.sizeMedium), ('large', l.sizeLarge)], x.mazeSize, (v) => set((e) => e.copyWith(mazeSize: v as String))),
            ],
          'nonogram' => [
              group(l.optSize, [('small', '10 × 10'), ('medium', '12 × 12'), ('large', '15 × 15')], x.nonogramSize, (v) => set((e) => e.copyWith(nonogramSize: v as String))),
            ],
          'chess' => [
              group(l.optProblem, [(1, l.mateIn1), (2, l.mateIn2)], x.chessMate, (v) => set((e) => e.copyWith(chessMate: v as int))),
            ],
          _ => [
              group(l.riddleSourceLabel, [('mixed', l.riddleSourceMixed), ('riddles', l.riddleSourceRiddles), ('quiz', l.riddleSourceQuiz)], x.riddleSource, (v) => set((e) => e.copyWith(riddleSource: v as String))),
            ],
        },
        if (switch (game) { 'sudoku' => (x.solutionSudoku, (bool v) => set((e) => e.copyWith(solutionSudoku: v))), 'chess' => (x.solutionChess, (bool v) => set((e) => e.copyWith(solutionChess: v))), 'riddle' => (x.solutionRiddle, (bool v) => set((e) => e.copyWith(solutionRiddle: v))), _ => null } case (final on, final change))
          group(l.yesterdaySolution, [(true, l.printIt), (false, l.hideIt)], on, (v) => change(v as bool)),
        if (game != 'riddle') ...[
          group(l.whoGetsIt, [(true, l.sameForEveryone), (false, l.onlyForMe)], shared, (v) => ref.read(sharedGameProvider.notifier).set(v as bool)),
          Text(l.sharedNote, style: TextStyles.italic(p, size: 13.5, color: p.inkSoft)),
        ],
      ],
    );
  }
}

/// The game drawn small, as on the paper: the preview on its card.
class GamePreview extends ConsumerWidget {
  const GamePreview({super.key, required this.game});
  final String game;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (game) {
        'sudoku' => _MiniSudoku(puzzle: ref.watch(dailySudokuProvider).puzzle),
        'wordsearch' => _MiniLetters(puzzle: ref.watch(dailyWordSearchProvider)),
        'maze' => Center(child: AspectRatio(aspectRatio: ref.watch(dailyMazeProvider).width / ref.watch(dailyMazeProvider).height, child: MazeView(maze: ref.watch(dailyMazeProvider)))),
        'chess' => ChessBoardView(squares: ref.watch(dailyChessProvider).squares),
        'nonogram' => Center(child: NonogramView(nonogram: ref.watch(dailyNonogramProvider))),
        _ => const SizedBox(),
      };
}

class _MiniSudoku extends StatelessWidget {
  const _MiniSudoku({required this.puzzle});
  final List<int> puzzle;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.5)),
          child: Column(children: [
            for (var r = 0; r < 9; r++)
              Expanded(
                child: Row(children: [
                  for (var c = 0; c < 9; c++)
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            right: c == 8 ? BorderSide.none : BorderSide(color: _ink, width: c % 3 == 2 ? 1.2 : 0.3),
                            bottom: r == 8 ? BorderSide.none : BorderSide(color: _ink, width: r % 3 == 2 ? 1.2 : 0.3),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: puzzle[r * 9 + c] == 0
                            ? null
                            : FittedBox(child: Text('${puzzle[r * 9 + c]}', style: const TextStyle(fontFamily: Fonts.text, fontWeight: FontWeight.w700, color: _ink))),
                      ),
                    ),
                ]),
              ),
          ]),
        ),
      );
}

class _MiniLetters extends StatelessWidget {
  const _MiniLetters({required this.puzzle});
  final WordSearch puzzle;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(painter: _WordSearchPainter(puzzle, const [], const [])),
      );
}

/// The thin rule colour of the cards.
const gameRule = _rule;
const gameInk = _ink;
const gameSheet = _sheet;
const gameSoft = _soft;
const gameRed = _red;
