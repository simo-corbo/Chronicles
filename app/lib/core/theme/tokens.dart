import 'package:flutter/painting.dart';

/// Design tokens: the only place where colours live. Ink and paper are the base;
/// crimson (attention) and cobalt (interactive) are accents, never backgrounds.
class Palette {
  const Palette({
    required this.desk,
    required this.paper,
    required this.ink,
    required this.inkSoft,
    required this.rule,
    required this.ruleSoft,
    required this.tint,
    required this.thermal,
    required this.crimson,
    required this.cobalt,
  });

  /// The surface the paper lies on, seen around tilted sheets.
  final Color desk;
  final Color paper;
  final Color ink;
  final Color inkSoft;
  final Color rule;
  final Color ruleSoft;
  final Color tint;

  /// Receipt previews: always white, like thermal paper, in both themes.
  final Color thermal;
  final Color crimson;
  final Color cobalt;

  static const light = Palette(
    desk: Color(0xFFDCD5C7),
    paper: Color(0xFFF1ECE1),
    ink: Color(0xFF141311),
    inkSoft: Color(0xFF5A554C),
    rule: Color(0xFF141311),
    ruleSoft: Color(0xFFC9C0AE),
    tint: Color(0xFFE6DFD1),
    thermal: Color(0xFFFFFFFF),
    crimson: Color(0xFFB4123C),
    cobalt: Color(0xFF0047AB),
  );

  static const dark = Palette(
    desk: Color(0xFF0A0908),
    paper: Color(0xFF121110),
    ink: Color(0xFFECE6DA),
    inkSoft: Color(0xFFA39C8E),
    rule: Color(0xFFECE6DA),
    ruleSoft: Color(0xFF3A3631),
    tint: Color(0xFF221F1C),
    thermal: Color(0xFFFFFFFF),
    crimson: Color(0xFFF0506E),
    cobalt: Color(0xFF7EA6FF),
  );
}

/// Font families declared in pubspec.yaml.
abstract final class Fonts {
  static const masthead = 'Fraktur';
  static const display = 'Playfair';
  static const text = 'SourceSerif';
  static const label = 'Oswald';

  /// Running text on the receipt: a sans holds up better than a serif at 1 bit.
  static const receipt = 'Inter';

  /// Interface text: labels, buttons, captions.
  static const ui = 'Inter';
}
