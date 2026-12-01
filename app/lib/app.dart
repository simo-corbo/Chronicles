import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/theme.dart';
import 'core/theme/tokens.dart';
import 'dev/dev_start.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'state/extras_state.dart';
import 'state/onboarding_state.dart';
import 'state/sources_state.dart';
import 'features/shell.dart';
import 'l10n/app_localizations.dart';

/// Debug only: `--dart-define=CHRONICLES_LOCALE=it` forces the language on a simulator
/// set to another one.
const _debugLocale = String.fromEnvironment('CHRONICLES_LOCALE');

class ChroniclesApp extends ConsumerWidget {
  const ChroniclesApp({super.key, this.locale});

  /// Forces the app language; null follows the system.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        title: 'Chronicles',
        locale: locale ?? (kDebugMode && _debugLocale.isNotEmpty ? Locale(_debugLocale) : null),
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Palette.light, Brightness.light),
        darkTheme: buildTheme(Palette.dark, Brightness.dark),
        themeMode: switch (ref.watch(extrasProvider.select((e) => e.theme))) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _Root(),
      );
}

/// First run shows the setup; afterwards the app. Coming back to the app re-reads the
/// calendar permission (it may have been changed in the system settings).
class _Root extends ConsumerStatefulWidget {
  const _Root();

  @override
  ConsumerState<_Root> createState() => _RootState();
}

class _RootState extends ConsumerState<_Root> {
  late final _lifecycle = AppLifecycleListener(onResume: () => recheckDeviceAccess(ProviderScope.containerOf(context, listen: false)));

  @override
  void initState() {
    super.initState();
    _lifecycle;
    // Debug: a setup step opened at launch is a setup in progress, so finishing it
    // always counts as a change.
    if (devStart.startsWith('ob')) Future.microtask(() => ref.read(onboardingDoneProvider.notifier).restart());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  // Debug: a CHRONICLES_START shortcut decides the first screen only; once the setup is
  // finished or started again, the saved state decides.
  bool? _devOverride = devStart.isEmpty ? null : !devStart.startsWith('ob');

  @override
  Widget build(BuildContext context) {
    ref.listen(onboardingDoneProvider, (_, _) => setState(() => _devOverride = null));
    final saved = ref.watch(onboardingDoneProvider);
    final bool done = _devOverride ?? saved;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: done ? const DevStart(child: Shell()) : const OnboardingScreen(),
    );
  }
}
