import 'seeded_random.dart';

/// A word placed in the grid: first letter at ([row], [col]), going ([dr], [dc]).
/// How the words may run in the grid.
enum WordDirections {
  /// Left to right and top to bottom.
  simple,

  /// Also diagonally, never backwards.
  forward,

  /// Every way, backwards included.
  all,
}

class PlacedWord {
  const PlacedWord(this.word, this.row, this.col, this.dr, this.dc);
  final String word;
  final int row;
  final int col;
  final int dr;
  final int dc;
}

/// Word search ("crucipuzzle"): words on a theme hidden in a square of letters, in
/// eight directions. The word list is printed under the grid, so it checks itself.
class WordSearch {
  const WordSearch({required this.id, required this.theme, required this.size, required this.letters, required this.words});

  final String id;
  final String theme;
  final int size;

  /// [size]×[size] letters, row by row.
  final List<String> letters;
  final List<PlacedWord> words;

  /// The themes offered in [language].
  static List<String> themes(String language) => (language == 'it' ? _it : _en).keys.toList();

  /// Today's grid. [theme] null picks one by the day; [directions] limits how words
  /// run (left to right and down only, also diagonally, or every way including
  /// backwards).
  factory WordSearch.forDay(DateTime day, {String language = 'it', String salt = 'shared', int size = 12, int count = 9, String? theme, WordDirections directions = WordDirections.all}) {
    final date = '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final id = 'wordsearch/$date/$salt/$language/$size/$count/${theme ?? ''}/${directions.name}';
    final rng = SeededRandom.fromString('chronicles-wordsearch/$date/$salt/$language');
    final themes = language == 'it' ? _it : _en;
    final names = themes.keys.toList();
    final picked = names[rng.nextInt(names.length)];
    theme = themes.containsKey(theme) ? theme! : picked;
    final pool = [for (final w in themes[theme]!) if (w.length <= size) w];
    rng.shuffle(pool);

    final grid = List<String?>.filled(size * size, null);
    final placed = <PlacedWord>[];
    const dirs = [(0, 1), (1, 0), (1, 1), (-1, 1), (0, -1), (-1, 0), (-1, -1), (1, -1)];
    for (final word in pool) {
      if (placed.length >= count) break;
      for (var attempt = 0; attempt < 200; attempt++) {
        // Easier directions (left to right, top to bottom) come up more often.
        final (dr, dc) = dirs[switch (directions) {
          WordDirections.simple => rng.nextInt(2),
          WordDirections.forward => rng.nextInt(4),
          WordDirections.all => attempt < 120 ? rng.nextInt(4) : rng.nextInt(8),
        }];
        final r0 = rng.nextInt(size), c0 = rng.nextInt(size);
        final r1 = r0 + dr * (word.length - 1), c1 = c0 + dc * (word.length - 1);
        if (r1 < 0 || r1 >= size || c1 < 0 || c1 >= size) continue;
        var fits = true;
        for (var i = 0; i < word.length && fits; i++) {
          final cell = grid[(r0 + dr * i) * size + c0 + dc * i];
          fits = cell == null || cell == word[i];
        }
        if (!fits) continue;
        for (var i = 0; i < word.length; i++) {
          grid[(r0 + dr * i) * size + c0 + dc * i] = word[i];
        }
        placed.add(PlacedWord(word, r0, c0, dr, dc));
        break;
      }
    }
    const alphabet = 'AAABCCDEEEFGHIIILLMNNOOOPRRSSTTUUVZ';
    return WordSearch(
      id: id,
      theme: theme,
      size: size,
      letters: [for (final c in grid) c ?? alphabet[rng.nextInt(alphabet.length)]],
      words: placed..sort((a, b) => a.word.compareTo(b.word)),
    );
  }

  static const _it = {
    'Laboratorio': ['IPOTESI', 'DATI', 'TESI', 'ARTICOLO', 'GRAFICO', 'CAMPIONE', 'MODELLO', 'ANALISI', 'METODO', 'MISURA', 'ERRORE', 'BOZZA', 'REVISORE', 'SEMINARIO', 'BANDO', 'TABELLA'],
    'Cucina': ['FORNO', 'PENTOLA', 'RISOTTO', 'BASILICO', 'LIEVITO', 'FARINA', 'ZUCCHERO', 'MESTOLO', 'TEGAME', 'SUGO', 'PANE', 'OLIO', 'AGLIO', 'PEPE'],
    'Natura': ['BOSCO', 'FIUME', 'MONTAGNA', 'QUERCIA', 'PRATO', 'LAGO', 'NUVOLA', 'FOGLIA', 'RADICE', 'CORTECCIA', 'SENTIERO', 'COLLINA', 'ROCCIA'],
    'Città': ['PIAZZA', 'TRAM', 'PORTICI', 'EDICOLA', 'SEMAFORO', 'VIALE', 'PONTE', 'MERCATO', 'TEATRO', 'STAZIONE', 'BINARIO', 'MUSEO', 'BAR'],
    'Musica': ['CHITARRA', 'PIANO', 'ACCORDO', 'RITMO', 'MELODIA', 'VIOLINO', 'CORO', 'TAMBURO', 'NOTA', 'PAUSA', 'SINFONIA', 'ARPA'],
  };

  static const _en = {
    'Lab': ['HYPOTHESIS', 'DATA', 'THESIS', 'PAPER', 'CHART', 'SAMPLE', 'MODEL', 'ANALYSIS', 'METHOD', 'ERROR', 'DRAFT', 'REVIEWER', 'SEMINAR', 'GRANT', 'TABLE'],
    'Kitchen': ['OVEN', 'POT', 'BASIL', 'YEAST', 'FLOUR', 'SUGAR', 'LADLE', 'SAUCE', 'BREAD', 'GARLIC', 'PEPPER', 'KNIFE'],
    'Nature': ['FOREST', 'RIVER', 'MOUNTAIN', 'OAK', 'MEADOW', 'LAKE', 'CLOUD', 'LEAF', 'ROOT', 'BARK', 'TRAIL', 'HILL', 'ROCK'],
    'City': ['SQUARE', 'TRAM', 'KIOSK', 'AVENUE', 'BRIDGE', 'MARKET', 'THEATRE', 'STATION', 'PLATFORM', 'MUSEUM', 'CAFE', 'PARK'],
  };
}
