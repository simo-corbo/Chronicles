import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/theme.dart';
import 'core/theme/tokens.dart';
import 'dev/dev_start.dart';
import 'features/shell.dart';
import 'l10n/app_localizations.dart';

class ChroniclesApp extends StatelessWidget {
  const ChroniclesApp({super.key, this.locale});

  /// Forces the app language; null follows the system.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Chronicles',
        locale: locale,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Palette.light, Brightness.light),
        darkTheme: buildTheme(Palette.dark, Brightness.dark),
        themeMode: ThemeMode.system,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DevStart(child: Shell()),
      );
}
