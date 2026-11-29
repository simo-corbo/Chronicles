import 'package:flutter/material.dart';

import 'tokens.dart';

/// Gives widgets the palette without going through Material's colour roles.
class ChroniclesTheme extends ThemeExtension<ChroniclesTheme> {
  const ChroniclesTheme(this.palette);
  final Palette palette;

  static Palette of(BuildContext context) => Theme.of(context).extension<ChroniclesTheme>()!.palette;

  @override
  ChroniclesTheme copyWith({Palette? palette}) => ChroniclesTheme(palette ?? this.palette);

  @override
  ChroniclesTheme lerp(ChroniclesTheme? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// Text styles shared by every screen.
abstract final class TextStyles {
  static TextStyle headline(Palette p, {double size = 40}) =>
      TextStyle(fontFamily: Fonts.display, fontWeight: FontWeight.w900, fontSize: size, height: 1.0, letterSpacing: -0.6, color: p.ink);

  static TextStyle title(Palette p, {double size = 22}) =>
      TextStyle(fontFamily: Fonts.display, fontWeight: FontWeight.w800, fontSize: size, height: 1.1, color: p.ink);

  /// Interface text (Inter).
  static TextStyle body(Palette p, {double size = 15, Color? color}) =>
      TextStyle(fontFamily: Fonts.ui, fontSize: size, height: 1.4, letterSpacing: -0.1, color: color ?? p.ink);

  /// Reading text: notes and long descriptions (Source Serif).
  static TextStyle serif(Palette p, {double size = 15, Color? color}) =>
      TextStyle(fontFamily: Fonts.text, fontSize: size, height: 1.5, color: color ?? p.ink);

  /// Small uppercase labels.
  static TextStyle kicker(Palette p, {Color? color, double size = 11}) => TextStyle(
      fontFamily: Fonts.ui, fontWeight: FontWeight.w600, fontSize: size, letterSpacing: size * 0.08, color: color ?? p.inkSoft);

  /// Condensed newspaper label (Oswald), kept for the masthead line and the receipt diagram.
  static TextStyle press(Palette p, {Color? color, double size = 11}) => TextStyle(
      fontFamily: Fonts.label, fontWeight: FontWeight.w500, fontSize: size, letterSpacing: size * 0.16, color: color ?? p.inkSoft);

  static TextStyle masthead(Palette p, {double size = 43}) => TextStyle(fontFamily: Fonts.masthead, fontSize: size, height: 1.05, color: p.ink);
}

ThemeData buildTheme(Palette p, Brightness brightness) {
  final base = ThemeData(brightness: brightness, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: p.paper,
    colorScheme: ColorScheme.fromSeed(seedColor: p.cobalt, brightness: brightness).copyWith(
      surface: p.paper,
      onSurface: p.ink,
      primary: p.ink,
      onPrimary: p.paper,
      secondary: p.cobalt,
      error: p.crimson,
    ),
    textTheme: base.textTheme.apply(fontFamily: Fonts.ui, bodyColor: p.ink, displayColor: p.ink),
    dividerTheme: DividerThemeData(color: p.ruleSoft, thickness: 1, space: 1),
    splashFactory: NoSplash.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.ink,
        foregroundColor: p.paper,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: Fonts.ui, fontSize: 16, letterSpacing: -0.1, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: p.ink.withValues(alpha: 0.25), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: Fonts.ui, fontSize: 16, letterSpacing: -0.1, fontWeight: FontWeight.w600),
      ),
    ),
    extensions: [ChroniclesTheme(p)],
  );
}
