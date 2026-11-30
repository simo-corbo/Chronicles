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
  /// Display serif (Source Serif, bold, tight): titles of pages and of the day.
  static TextStyle headline(Palette p, {double size = 40, Color? color}) => TextStyle(
      fontFamily: Fonts.text,
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: 1.02,
      letterSpacing: -size * 0.022,
      color: color ?? p.ink,
      fontVariations: [FontVariation('opsz', size.clamp(8, 60).toDouble()), const FontVariation('wght', 700)]);

  static TextStyle title(Palette p, {double size = 22, Color? color}) => TextStyle(
      fontFamily: Fonts.text,
      fontWeight: FontWeight.w600,
      fontSize: size,
      height: 1.15,
      letterSpacing: -size * 0.01,
      color: color ?? p.ink,
      fontVariations: [FontVariation('opsz', size.clamp(8, 60).toDouble()), const FontVariation('wght', 600)]);

  /// Italic serif for summaries and quiet notes.
  static TextStyle italic(Palette p, {double size = 17, Color? color}) =>
      TextStyle(fontFamily: Fonts.text, fontStyle: FontStyle.italic, fontSize: size, height: 1.35, color: color ?? p.ink);

  /// Interface text (Inter).
  static TextStyle body(Palette p, {double size = 15, Color? color}) =>
      TextStyle(fontFamily: Fonts.ui, fontSize: size, height: 1.4, letterSpacing: -0.1, color: color ?? p.ink);

  /// Reading text: notes and long descriptions (Source Serif).
  static TextStyle serif(Palette p, {double size = 15, Color? color}) =>
      TextStyle(fontFamily: Fonts.text, fontSize: size, height: 1.5, color: color ?? p.ink);

  /// Small uppercase labels.
  static TextStyle kicker(Palette p, {Color? color, double size = 11}) => TextStyle(
      fontFamily: Fonts.ui, fontWeight: FontWeight.w700, fontSize: size, letterSpacing: size * 0.16, color: color ?? p.ink);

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
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: Fonts.ui, fontSize: 16, letterSpacing: 0, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        minimumSize: const Size.fromHeight(54),
        side: BorderSide(color: p.ink, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: Fonts.ui, fontSize: 16, letterSpacing: -0.1, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.ink, textStyle: const TextStyle(fontFamily: Fonts.ui, fontSize: 15, fontWeight: FontWeight.w600)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.paper : p.inkSoft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.ink : p.paper),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.ink : p.inkSoft.withValues(alpha: 0.6)),
    ),
    snackBarTheme: SnackBarThemeData(backgroundColor: p.ink, contentTextStyle: TextStyle(fontFamily: Fonts.ui, color: p.paper), behavior: SnackBarBehavior.floating),
    extensions: [ChroniclesTheme(p)],
  );
}
