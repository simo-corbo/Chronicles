import 'package:chronicles_edition/chronicles_edition.dart' show Availability;

export 'package:chronicles_edition/chronicles_edition.dart' show Availability;

/// What a module adds to the app.
enum ModuleKind { source, game, print }

/// A feature that can be switched on or marked "coming soon" without touching screens:
/// screens list modules from [Modules] and grey out the ones not available yet.
class AppModule {
  const AppModule(this.id, this.kind, {this.availability = Availability.available});
  final String id;
  final ModuleKind kind;
  final Availability availability;

  bool get isAvailable => availability == Availability.available;
}

/// The single switchboard for v1. Enabling a module = flipping its availability here,
/// once its implementation exists.
abstract final class Modules {
  // Sources
  static const weather = AppModule('weather', ModuleKind.source);
  static const deviceAgenda = AppModule('device-agenda', ModuleKind.source);
  static const news = AppModule('news', ModuleKind.source);
  static const wikipedia = AppModule('wikipedia', ModuleKind.source);
  static const discord = AppModule('discord', ModuleKind.source);
  static const google = AppModule('google', ModuleKind.source);
  static const microsoft = AppModule('microsoft', ModuleKind.source);
  static const notion = AppModule('notion', ModuleKind.source, availability: Availability.comingSoon);
  static const obsidian = AppModule('obsidian', ModuleKind.source, availability: Availability.comingSoon);

  // Games (low priority: only sudoku in the first build)
  static const sudoku = AppModule('sudoku', ModuleKind.game);
  static const crossword = AppModule('crossword', ModuleKind.game, availability: Availability.comingSoon);
  static const wordSearch = AppModule('word-search', ModuleKind.game, availability: Availability.comingSoon);
  static const maze = AppModule('maze', ModuleKind.game, availability: Availability.comingSoon);
  static const nonogram = AppModule('nonogram', ModuleKind.game, availability: Availability.comingSoon);
  static const kakuro = AppModule('kakuro', ModuleKind.game, availability: Availability.comingSoon);
  static const chess = AppModule('chess', ModuleKind.game, availability: Availability.comingSoon);
  static const photoCheck = AppModule('photo-check', ModuleKind.game, availability: Availability.comingSoon);

  // On-demand prints
  static const note = AppModule('note', ModuleKind.print);
  static const list = AppModule('list', ModuleKind.print);
  static const qr = AppModule('qr', ModuleKind.print);
  static const photo = AppModule('photo', ModuleKind.print, availability: Availability.comingSoon);
  static const label = AppModule('label', ModuleKind.print, availability: Availability.comingSoon);

  static const all = [
    weather, deviceAgenda, news, wikipedia, discord, google, microsoft, notion, obsidian,
    sudoku, crossword, wordSearch, maze, nonogram, kakuro, chess, photoCheck,
    note, list, qr, photo, label,
  ];

  static Iterable<AppModule> ofKind(ModuleKind kind) => all.where((m) => m.kind == kind);
}
