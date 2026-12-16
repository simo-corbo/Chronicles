import 'seeded_random.dart';

/// Nonogram sizes, in cells.
enum NonogramSize {
  small(10, 10),
  medium(12, 12),
  large(15, 15);

  const NonogramSize(this.width, this.height);
  final int width;
  final int height;
}

/// A picture hidden in a grid, found from the runs of filled cells counted at the
/// start of every row and column. Generated for the day and kept only when it can be
/// solved by reasoning on one line at a time, which also means it has one solution.
class Nonogram {
  const Nonogram({required this.id, required this.width, required this.height, required this.solution, required this.rows, required this.columns});

  final String id;
  final int width;
  final int height;

  /// Filled cells, row by row.
  final List<bool> solution;

  /// The runs of each row, left to right, and of each column, top to bottom; an
  /// empty line has none.
  final List<List<int>> rows;
  final List<List<int>> columns;

  factory Nonogram.forDay(DateTime day, {String salt = 'shared', int width = 10, int height = 10}) {
    final date = '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final id = 'nonogram/$date/$salt/${width}x$height';
    final rng = SeededRandom.fromString('chronicles-$id');
    // Pictures get easier to pin down as they fill up: if the day's tries keep
    // failing, the next ones are a little fuller.
    for (var attempt = 0; attempt < 400; attempt++) {
      final density = 48 + attempt ~/ 40 * 3;
      final cells = _picture(rng, width, height, density);
      final rows = [for (var r = 0; r < height; r++) runsOf([for (var c = 0; c < width; c++) cells[r * width + c]])];
      final columns = [for (var c = 0; c < width; c++) runsOf([for (var r = 0; r < height; r++) cells[r * width + c]])];
      if (rows.every((r) => r.isEmpty) || columns.any((c) => c.isEmpty) || rows.any((r) => r.isEmpty)) continue;
      final solved = solveByLines(rows, columns);
      if (solved != null && _same(solved, cells)) {
        return Nonogram(id: id, width: width, height: height, solution: cells, rows: rows, columns: columns);
      }
    }
    throw StateError('no nonogram for $id');
  }

  /// Whether [cells] (filled or not, row by row) is the picture.
  bool isSolvedBy(List<bool> cells) => _same(cells, solution);
}

bool _same(List<bool> a, List<bool> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Random cells at [density]%, smoothed twice (a cell takes the majority of its
/// neighbourhood) so the picture has shapes rather than noise.
List<bool> _picture(SeededRandom rng, int w, int h, int density) {
  var cells = [for (var i = 0; i < w * h; i++) rng.nextInt(100) < density];
  for (var round = 0; round < 2; round++) {
    final next = List<bool>.filled(w * h, false);
    for (var r = 0; r < h; r++) {
      for (var c = 0; c < w; c++) {
        var on = 0, all = 0;
        for (var dr = -1; dr <= 1; dr++) {
          for (var dc = -1; dc <= 1; dc++) {
            final rr = r + dr, cc = c + dc;
            if (rr < 0 || cc < 0 || rr >= h || cc >= w) continue;
            all++;
            if (cells[rr * w + cc]) on++;
          }
        }
        next[r * w + c] = on * 2 > all || (on * 2 == all && cells[r * w + c]);
      }
    }
    cells = next;
  }
  return cells;
}

/// The runs of filled cells in a line.
List<int> runsOf(List<bool> line) {
  final out = <int>[];
  var run = 0;
  for (final on in line) {
    if (on) {
      run++;
    } else if (run > 0) {
      out.add(run);
      run = 0;
    }
  }
  if (run > 0) out.add(run);
  return out;
}

/// Solves by lines alone: each row and column is narrowed to what all its possible
/// arrangements agree on, over and over. Returns the picture when that settles every
/// cell, null when it gets stuck (more than one solution, or needs guessing) or the
/// clues contradict themselves.
List<bool>? solveByLines(List<List<int>> rows, List<List<int>> columns) {
  final h = rows.length, w = columns.length;
  // -1 unknown, 0 empty, 1 filled.
  final grid = List<int>.filled(w * h, -1);
  var changed = true;
  while (changed) {
    changed = false;
    for (var r = 0; r < h; r++) {
      final line = [for (var c = 0; c < w; c++) grid[r * w + c]];
      final solved = solveLine(rows[r], line);
      if (solved == null) return null;
      for (var c = 0; c < w; c++) {
        if (grid[r * w + c] != solved[c]) {
          grid[r * w + c] = solved[c];
          changed = true;
        }
      }
    }
    for (var c = 0; c < w; c++) {
      final line = [for (var r = 0; r < h; r++) grid[r * w + c]];
      final solved = solveLine(columns[c], line);
      if (solved == null) return null;
      for (var r = 0; r < h; r++) {
        if (grid[r * w + c] != solved[r]) {
          grid[r * w + c] = solved[r];
          changed = true;
        }
      }
    }
  }
  if (grid.contains(-1)) return null;
  return [for (final v in grid) v == 1];
}

/// One line narrowed by its [runs]: every cell that is filled (or empty) in all the
/// arrangements that fit the known [cells] becomes known. Null when none fits.
List<int>? solveLine(List<int> runs, List<int> cells) {
  final n = cells.length;
  final canFill = List<bool>.filled(n, false), canEmpty = List<bool>.filled(n, false);
  final arrangement = List<bool>.filled(n, false);
  var any = false;

  // Whether cells [from, to) may all be empty.
  bool emptyOk(int from, int to) {
    for (var i = from; i < to; i++) {
      if (cells[i] == 1) return false;
    }
    return true;
  }

  void place(int pos, int j) {
    if (j == runs.length) {
      if (!emptyOk(pos, n)) return;
      any = true;
      for (var i = 0; i < n; i++) {
        if (i < pos ? arrangement[i] : false) {
          canFill[i] = true;
        } else {
          canEmpty[i] = true;
        }
      }
      return;
    }
    final len = runs[j];
    final rest = runs.skip(j + 1).fold(0, (a, b) => a + b + 1);
    for (var start = pos; start + len + rest <= n; start++) {
      if (!emptyOk(pos, start)) break;
      var fits = true;
      for (var i = start; i < start + len; i++) {
        if (cells[i] == 0) {
          fits = false;
          break;
        }
      }
      final end = start + len;
      if (!fits || (end < n && cells[end] == 1)) continue;
      for (var i = pos; i < start; i++) {
        arrangement[i] = false;
      }
      for (var i = start; i < end; i++) {
        arrangement[i] = true;
      }
      if (end < n) arrangement[end] = false;
      place(end < n ? end + 1 : n, j + 1);
    }
  }

  place(0, 0);
  if (!any) return null;
  return [
    for (var i = 0; i < n; i++)
      if (canFill[i] && canEmpty[i]) -1 else if (canFill[i]) 1 else 0,
  ];
}
