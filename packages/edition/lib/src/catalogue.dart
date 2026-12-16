/// Whether a module can be used yet. "Coming soon" modules are shown, greyed out,
/// so that turning one on later is a one-line change here.
enum Availability { available, comingSoon }

/// A kind of block that can appear in the edition.
class BlockDefinition {
  const BlockDefinition({
    required this.id,
    required this.priority,
    this.droppable = true,
    this.enabledByDefault = true,
    this.availability = Availability.available,
  });

  /// Stable id, used in saved layouts.
  final String id;

  /// Higher = shortened or dropped first when the edition is too long.
  final int priority;

  /// Whether the block may disappear entirely (otherwise it keeps its shortest form).
  final bool droppable;
  final bool enabledByDefault;
  final Availability availability;

  bool get isAvailable => availability == Availability.available;
}

/// The blocks the app knows about. Adding a block = adding a definition here plus its
/// source and its renderer; removing one = deleting them. Nothing else changes.
class BlockCatalogue {
  BlockCatalogue(Iterable<BlockDefinition> definitions) {
    for (final d in definitions) {
      if (_byId.containsKey(d.id)) throw ArgumentError('duplicate block id ${d.id}');
      _byId[d.id] = d;
    }
  }

  final _byId = <String, BlockDefinition>{};

  BlockDefinition? operator [](String id) => _byId[id];
  Iterable<BlockDefinition> get all => _byId.values;
}

/// The v1 catalogue, in default order. Priorities follow the Python edition:
/// first cut → last cut: mail, Wikipedia, notes/game, news, birthdays, reminders, agenda, weather.
abstract final class Blocks {
  static const masthead = BlockDefinition(id: 'masthead', priority: 0, droppable: false);
  static const weather = BlockDefinition(id: 'weather', priority: 1);
  static const agenda = BlockDefinition(id: 'agenda', priority: 2, droppable: false);
  static const reminders = BlockDefinition(id: 'reminders', priority: 3);
  static const birthdays = BlockDefinition(id: 'birthdays', priority: 4);
  static const tomorrow = BlockDefinition(id: 'tomorrow', priority: 5);
  static const discord = BlockDefinition(id: 'discord', priority: 6, enabledByDefault: false);
  static const news = BlockDefinition(id: 'news', priority: 7, droppable: false);
  static const wikipedia = BlockDefinition(id: 'wikipedia', priority: 8);
  static const game = BlockDefinition(id: 'game', priority: 9, droppable: false);
  static const mail = BlockDefinition(id: 'mail', priority: 10, enabledByDefault: false);
  static const countdowns = BlockDefinition(id: 'countdowns', priority: 4);

  /// Blank ruled lines, to write on with a pen.
  static const notes = BlockDefinition(id: 'notes', priority: 6);

  /// A question for everybody, answered in the next edition.
  static const riddle = BlockDefinition(id: 'riddle', priority: 8);

  /// "Did you know…" from Wikipedia.
  static const curiosities = BlockDefinition(id: 'curiosities', priority: 9);
  static const bins = BlockDefinition(id: 'bins', priority: 3);
  static const strikes = BlockDefinition(id: 'strikes', priority: 5, enabledByDefault: false);
  static const rates = BlockDefinition(id: 'rates', priority: 9, enabledByDefault: false);
  static const stocks = BlockDefinition(id: 'stocks', priority: 9, enabledByDefault: false);
  static const notion = BlockDefinition(id: 'notion', priority: 9, enabledByDefault: false, availability: Availability.comingSoon);
  static const footer = BlockDefinition(id: 'footer', priority: 0, droppable: false);

  /// The quote of the day (Wikiquote), or the word of the day (Wiktionary).
  static const quote = BlockDefinition(id: 'quote', priority: 8, enabledByDefault: false);

  /// The saints of the day (Wikipedia) and a horoscope.
  static const almanac = BlockDefinition(id: 'almanac', priority: 8, enabledByDefault: false);

  /// Average fuel prices of the region (MIMIT).
  static const fuel = BlockDefinition(id: 'fuel', priority: 9, enabledByDefault: false);

  static final catalogue = BlockCatalogue([
    masthead, weather, agenda, reminders, bins, birthdays, countdowns, tomorrow, strikes, fuel, discord, news, rates, stocks, wikipedia, curiosities, quote, almanac, game, riddle, notes, mail, notion, footer,
  ]);
}
