import 'package:flutter/painting.dart';

/// Design tokens: the only place where colours live. Ink and paper are the base;
/// `crimson` is the vermilion of the print gesture (and errors); `cobalt` is kept as
/// the interactive colour and is ink in this palette.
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

  /// "Inchiostro termico": paper and ink, one vermilion for the print gesture.
  static const light = Palette(
    desk: Color(0xFFE9E5DB),
    paper: Color(0xFFF4F1EA),
    ink: Color(0xFF17150F),
    inkSoft: Color(0xFF5E5A51),
    rule: Color(0xFF17150F),
    ruleSoft: Color(0xFFD8D3C7),
    tint: Color(0xFFEAE6DC),
    thermal: Color(0xFFFBFAF6),
    crimson: Color(0xFFC8321C),
    cobalt: Color(0xFF17150F),
  );

  static const dark = Palette(
    desk: Color(0xFF0B0A08),
    paper: Color(0xFF12110E),
    ink: Color(0xFFF1EDE4),
    inkSoft: Color(0xFFA7A193),
    rule: Color(0xFFF1EDE4),
    ruleSoft: Color(0xFF34312B),
    tint: Color(0xFF1E1C18),
    thermal: Color(0xFFFBFAF6),
    crimson: Color(0xFFE5543C),
    cobalt: Color(0xFFF1EDE4),
  );

  /// Printer ready / connected.
  static const ok = Color(0xFF2F8F5B);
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
