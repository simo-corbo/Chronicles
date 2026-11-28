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

  static TextStyle body(Palette p, {double size = 15, Color? color}) =>
      TextStyle(fontFamily: Fonts.text, fontSize: size, height: 1.45, color: color ?? p.ink);

  static TextStyle kicker(Palette p, {Color? color, double size = 11}) => TextStyle(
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
    textTheme: base.textTheme.apply(fontFamily: Fonts.text, bodyColor: p.ink, displayColor: p.ink),
    dividerTheme: DividerThemeData(color: p.ruleSoft, thickness: 1, space: 1),
    splashFactory: NoSplash.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.ink,
        foregroundColor: p.paper,
        minimumSize: const Size.fromHeight(48),
        shape: const RoundedRectangleBorder(), // square corners everywhere
        textStyle: const TextStyle(fontFamily: Fonts.label, fontSize: 13, letterSpacing: 2.3, fontWeight: FontWeight.w500),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        minimumSize: const Size.fromHeight(48),
        side: BorderSide(color: p.ink, width: 1.5),
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(fontFamily: Fonts.label, fontSize: 13, letterSpacing: 2.3, fontWeight: FontWeight.w500),
      ),
    ),
    extensions: [ChroniclesTheme(p)],
  );
}
