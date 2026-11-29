import 'dart:async';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/stage/printer_stage.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/settings_widgets.dart';
import '../../dev/dev_start.dart' show devStart;
import '../../l10n/app_localizations.dart';
import '../../accounts/accounts.dart';
import '../../state/accounts_state.dart';
import '../../state/onboarding_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../../state/sources_state.dart';
import '../settings/account_sheet.dart';
import '../settings/printers_sheet.dart';

/// First run: one page per step, a picture or a field on top, a few words, the commands
/// at the bottom. Every step can be skipped; everything can be changed later in settings.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  // Debug: CHRONICLES_START=ob<N> opens step N (simulator screenshots).
  late var _step = kDebugMode && devStart.startsWith('ob') ? (int.tryParse(devStart.substring(2)) ?? 0) : 0;
  late final _pages = PageController(initialPage: _step);
  var _count = 6;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step == _count - 1) {
      HapticFeedback.mediumImpact();
      ref.read(onboardingDoneProvider.notifier).complete();
      return;
    }
    HapticFeedback.selectionClick();
    _pages.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    // The accounts step only when this build has Google or Microsoft set up.
    final withAccounts = AccountKind.values.any((k) => ref.watch(accountConfigProvider(k)) != null);
    final pages = <Widget>[
      _Step(
        top: PrinterStage(model: StageModel.newspaper, masthead: ref.watch(editionSettingsProvider).title),
        title: l.obWelcomeTitle,
        body: l.obWelcomeBody,
        primary: l.obStart,
        onPrimary: _next,
      ),
      _NameStep(onNext: _next),
      _AgendaStep(onNext: _next),
      if (withAccounts) _AccountsStep(onNext: _next),
      _WeatherStep(onNext: _next),
      _PrinterStep(onNext: _next),
      _Step(
        top: PrinterStage(model: StageModel.newspaper, interactive: false, masthead: ref.watch(editionSettingsProvider).title),
        title: l.obReadyTitle,
        body: l.obReadyBody,
        primary: l.obOpen,
        onPrimary: _next,
      ),
    ];
    _count = pages.length;
    return Scaffold(
      backgroundColor: p.paper,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(children: [
          // Progress: a thin line per step.
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(children: [
              for (var i = 0; i < _count; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 3,
                    margin: EdgeInsets.only(right: i < _count - 1 ? 6 : 0),
                    decoration: BoxDecoration(color: i <= _step ? p.ink : p.ruleSoft, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (i) => setState(() => _step = i),
              children: pages,
            ),
          ),
        ]),
      ),
    );
  }
}

/// The common layout of a step.
class _Step extends StatelessWidget {
  const _Step({required this.top, required this.title, required this.body, required this.primary, required this.onPrimary, this.secondary, this.onSecondary});
  final Widget top;
  final String title;
  final String body;
  final String primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: Center(child: top)),
        Text(title, style: TextStyles.headline(p, size: 32).copyWith(height: 1.08)),
        const SizedBox(height: 10),
        Text(body, style: TextStyles.body(p, size: 16, color: p.inkSoft).copyWith(height: 1.45)),
        const SizedBox(height: 24),
        FilledButton(onPressed: onPrimary, child: Text(primary)),
        SizedBox(
          height: 48,
          child: secondary == null ? null : TextButton(onPressed: onSecondary, style: TextButton.styleFrom(foregroundColor: p.inkSoft), child: Text(secondary!)),
        ),
      ]),
    );
  }
}

class _NameStep extends ConsumerStatefulWidget {
  const _NameStep({required this.onNext});
  final VoidCallback onNext;

  @override
  ConsumerState<_NameStep> createState() => _NameStepState();
}

class _NameStepState extends ConsumerState<_NameStep> {
  late final _name = TextEditingController(text: ref.read(editionSettingsProvider).reader);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty) {
      ref.read(editionSettingsProvider.notifier).update((s) => s.copyWith(reader: name, title: "$name's Chronicles"));
    }
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _name,
      builder: (context, _) {
        final name = _name.text.trim();
        return _Step(
          top: Column(mainAxisSize: MainAxisSize.min, children: [
            // The masthead as it will print.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(name.isEmpty ? 'Chronicles' : "$name's Chronicles", style: TextStyles.masthead(p, size: 44)),
            ),
            const SizedBox(height: 6),
            Container(height: 3, color: p.ink),
            const SizedBox(height: 2),
            Container(height: 1, color: p.ink),
            const SizedBox(height: 28),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textAlign: TextAlign.center,
              cursorColor: p.crimson,
              style: TextStyles.body(p, size: 20).copyWith(fontWeight: FontWeight.w500),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                hintText: l.obNameHint,
                filled: true,
                fillColor: p.tint.withValues(alpha: 0.6),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ]),
          title: l.obNameTitle,
          body: l.obNameBody,
          primary: l.obNext,
          onPrimary: _save,
        );
      },
    );
  }
}

class _AgendaStep extends ConsumerWidget {
  const _AgendaStep({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final access = ref.watch(deviceAccessProvider).value;
    final granted = access != null && (access.calendar || access.reminders);
    return _Step(
      top: _Glyph(icon: granted ? Icons.event_available_rounded : Icons.calendar_today_rounded, accent: granted ? p.cobalt : p.ink),
      title: l.obAgendaTitle,
      body: l.obAgendaBody,
      primary: granted ? l.obNext : l.obAllow,
      onPrimary: granted
          ? onNext
          : () async {
              await requestDeviceAccess(ref);
              onNext();
            },
      secondary: granted ? l.obAllowed : l.obSkip,
      onSecondary: granted ? null : onNext,
    );
  }
}

class _AccountsStep extends ConsumerWidget {
  const _AccountsStep({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final linked = ref.watch(accountsProvider);
    return _Step(
      top: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final kind in AccountKind.values)
          if (ref.watch(accountConfigProvider(kind)) != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: linked[kind] != null && !linked[kind]!.needsSignIn
                  ? Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.tint, borderRadius: BorderRadius.circular(14)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.check_rounded, size: 18, color: p.cobalt),
                        const SizedBox(width: 8),
                        Flexible(child: Text(l.obLinked(linked[kind]!.email), overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 15).copyWith(fontWeight: FontWeight.w500))),
                      ]),
                    )
                  : OutlinedButton(onPressed: () => linkAccount(context, ref, kind), child: Text(l.obContinueWith(kind.label))),
            ),
      ]),
      title: l.obAccountsTitle,
      body: l.obAccountsBody,
      primary: linked.isEmpty ? l.obSkip : l.obNext,
      onPrimary: onNext,
    );
  }
}

class _WeatherStep extends ConsumerStatefulWidget {
  const _WeatherStep({required this.onNext});
  final VoidCallback onNext;

  @override
  ConsumerState<_WeatherStep> createState() => _WeatherStepState();
}

class _WeatherStepState extends ConsumerState<_WeatherStep> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<PlaceMatch> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final r = await ref.read(geocodingProvider).search(text, language: Localizations.localeOf(context).languageCode);
        if (mounted) setState(() => _results = r.take(4).toList());
      } on Object {
        if (mounted) setState(() => _results = const []);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final place = ref.watch(editionSettingsProvider.select((s) => s.places.first));
    return _Step(
      top: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(place.name, textAlign: TextAlign.center, style: TextStyles.headline(p, size: 40)),
        const SizedBox(height: 20),
        TextField(
          controller: _query,
          onChanged: _search,
          cursorColor: p.crimson,
          style: TextStyles.body(p, size: 16),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, color: p.inkSoft),
            hintText: l.searchCity,
            filled: true,
            fillColor: p.tint.withValues(alpha: 0.6),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        for (final m in _results)
          SettingsRow(
            label: m.place.name,
            value: m.description,
            onTap: () {
              ref.read(editionSettingsProvider.notifier).update((s) => s.copyWith(places: [m.place]));
              _query.clear();
              FocusScope.of(context).unfocus();
              setState(() => _results = const []);
            },
          ),
      ]),
      title: l.obWeatherTitle,
      body: l.obWeatherBody,
      primary: l.obNext,
      onPrimary: widget.onNext,
    );
  }
}

class _PrinterStep extends ConsumerWidget {
  const _PrinterStep({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final real = ref.watch(printersProvider).printers.where((x) => !x.simulated).toList();
    return _Step(
      top: const PrinterStage(model: StageModel.printer, interactive: false),
      title: real.isEmpty ? l.obPrinterTitle : real.last.name,
      body: l.obPrinterBody,
      primary: real.isEmpty ? l.obSearchPrinters : l.obNext,
      onPrimary: real.isEmpty ? () => showSheet<void>(context, const PrintersSheet()) : onNext,
      secondary: real.isEmpty ? l.obLater : null,
      onSecondary: onNext,
    );
  }
}

/// A large line icon on a soft disc, for steps without a 3D object.
class _Glyph extends StatelessWidget {
  const _Glyph({required this.icon, required this.accent});
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(color: p.tint, shape: BoxShape.circle),
      child: Icon(icon, size: 64, color: accent),
    );
  }
}
